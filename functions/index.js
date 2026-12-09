const { onCall, HttpsError } = require('firebase-functions/v2/https');
const admin = require('firebase-admin');
const {
  generatePrizeCode,
  maskUsername,
  selectWeightedPrize,
  verifyTelegramInitData,
  resolveChannelChatId,
} = require('./spinEngine');

admin.initializeApp();
const db = admin.firestore();
const { Timestamp } = admin.firestore;

const RATE_LIMIT_MS = 2000;

function getBotTokenOrThrow() {
  const token = (process.env.TELEGRAM_BOT_TOKEN || '').trim();
  if (!token || token.includes('REPLACE_WITH_YOUR_REAL_BOT_TOKEN')) {
    throw new HttpsError(
      'failed-precondition',
      'Serverda TELEGRAM_BOT_TOKEN sozlanmagan. Cloud Functions .env faylini tekshiring.',
    );
  }
  return token;
}

async function assertAdmin(uid) {
  if (!uid) {
    throw new HttpsError('unauthenticated', 'Tizimga kirish talab etiladi.');
  }
  const adminSnap = await db.collection('admins').doc(uid).get();
  if (!adminSnap.exists) {
    throw new HttpsError('permission-denied', 'Admin huquqi topilmadi.');
  }
  const data = adminSnap.data() || {};
  if (data.active !== true || !['admin', 'superadmin'].includes(data.role)) {
    throw new HttpsError('permission-denied', 'Faol admin huquqi mavjud emas.');
  }
  return data;
}

/**
 * 1. Verifies Telegram WebApp initData HMAC-SHA256 on server,
 *    creates/updates users/{uid}, and returns a Firebase Custom Auth Token.
 */
exports.authenticateTelegram = onCall(
  { region: 'us-central1', cors: true },
  async (request) => {
    const initData = request.data?.initData;
    const botToken = getBotTokenOrThrow();

    let tgUser;
    try {
      tgUser = verifyTelegramInitData(initData, botToken);
    } catch (err) {
      throw new HttpsError(
        'unauthenticated',
        `Telegram foydalanuvchisi tasdiqlanmadi: ${err.message}`,
      );
    }

    const uid = `tg_${tgUser.telegramId}`;
    const userRef = db.collection('users').doc(uid);
    const now = Timestamp.now();

    await db.runTransaction(async (tx) => {
      const snap = await tx.get(userRef);
      if (!snap.exists) {
        tx.set(userRef, {
          uid,
          telegramId: tgUser.telegramId,
          firstName: tgUser.firstName,
          lastName: tgUser.lastName,
          username: tgUser.username,
          photoUrl: tgUser.photoUrl,
          createdAt: now,
          lastSeenAt: now,
          subscriptionStatus: false,
          spinsUsed: 0,
          isBlocked: false,
        });
      } else {
        tx.update(userRef, {
          telegramId: tgUser.telegramId,
          firstName: tgUser.firstName,
          lastName: tgUser.lastName,
          username: tgUser.username,
          photoUrl: tgUser.photoUrl,
          lastSeenAt: now,
        });
      }
    });

    const customToken = await admin.auth().createCustomToken(uid, {
      telegramId: tgUser.telegramId,
    });

    return {
      customToken,
      uid,
      telegramId: tgUser.telegramId,
      firstName: tgUser.firstName,
      lastName: tgUser.lastName,
      username: tgUser.username,
      photoUrl: tgUser.photoUrl,
    };
  },
);

/**
 * 2. Verifies Telegram channel membership via Bot API getChatMember
 *    and records Instagram manual/admin status into subscriptions/{uid} and users/{uid}.
 */
exports.verifySubscriptions = onCall(
  { region: 'us-central1', cors: true },
  async (request) => {
    if (!request.auth?.uid) {
      throw new HttpsError('unauthenticated', 'Avtorizatsiya talab etiladi.');
    }

    const uid = request.auth.uid;
    const botToken = getBotTokenOrThrow();

    const [userSnap, settingsSnap, subSnap] = await Promise.all([
      db.collection('users').doc(uid).get(),
      db.collection('settings').doc('general').get(),
      db.collection('subscriptions').doc(uid).get(),
    ]);

    const userData = userSnap.exists ? userSnap.data() : {};
    const settingsData = settingsSnap.exists ? settingsSnap.data() : {};
    const existingSub = subSnap.exists ? subSnap.data() : {};

    if (userData?.isBlocked === true) {
      throw new HttpsError(
        'permission-denied',
        'Foydalanuvchi hisobi bloklangan.',
      );
    }

    // Server-side rate limit
    const lastCheckMs = existingSub?.checkedAt?.toMillis?.() || 0;
    if (Date.now() - lastCheckMs < RATE_LIMIT_MS) {
      throw new HttpsError(
        'resource-exhausted',
        'Iltimos, qayta tekshirishdan oldin 2 soniya kuting.',
      );
    }

    const requestedTgId = String(request.data?.telegramId || '').trim();
    const telegramId = requestedTgId || String(userData?.telegramId || '').trim();

    if (!telegramId || !/^\d+$/.test(telegramId)) {
      throw new HttpsError(
        'invalid-argument',
        'Telegram ID topilmadi. Iltimos, Telegram Mini App orqali kiring yoki raqamli Telegram ID kiriting.',
      );
    }

    const channelChatId = resolveChannelChatId(settingsData);
    const tgApiUrl =
      `https://api.telegram.org/bot${botToken}/getChatMember` +
      `?chat_id=${encodeURIComponent(channelChatId)}` +
      `&user_id=${encodeURIComponent(telegramId)}`;

    let telegramSubscribed = false;
    let tgErrorDetail = '';

    try {
      const response = await fetch(tgApiUrl);
      const result = await response.json();
      if (result.ok === true && result.result) {
        const status = result.result.status;
        telegramSubscribed = ['member', 'administrator', 'creator'].includes(
          status,
        );
      } else {
        tgErrorDetail = result.description || 'Telegram API javob bermadi';
      }
    } catch (err) {
      throw new HttpsError(
        'unavailable',
        `Telegram serveri bilan bog'lanishda xatolik: ${err.message}`,
      );
    }

    // Instagram cannot be verified via public Bot API; support honest manual/admin mode.
    const igMode = String(settingsData?.instagramVerificationMode || 'manual');
    const instagramManualConfirmed = request.data?.instagramManualConfirmed === true;
    const instagramClicked = request.data?.instagramClicked === true;

    let instagramStatus = String(existingSub?.instagramStatus || 'pending');
    if (igMode === 'admin_review') {
      if (instagramClicked && instagramStatus === 'pending') {
        instagramStatus = 'pending_review';
      }
    } else {
      if (instagramManualConfirmed || instagramClicked) {
        instagramStatus = 'manual_confirmed';
      }
    }

    const instagramOk =
      igMode === 'admin_review'
        ? instagramStatus === 'verified'
        : ['manual_confirmed', 'verified'].includes(instagramStatus);

    const subscriptionStatus = telegramSubscribed && instagramOk;

    const now = Timestamp.now();
    const batch = db.batch();

    batch.set(
      db.collection('subscriptions').doc(uid),
      {
        userId: uid,
        telegramSubscribed,
        instagramStatus,
        checkedAt: now,
      },
      { merge: true },
    );

    batch.set(
      db.collection('users').doc(uid),
      {
        uid,
        telegramId,
        lastSeenAt: now,
        subscriptionStatus,
      },
      { merge: true },
    );

    await batch.commit();

    return {
      telegramSubscribed,
      instagramStatus,
      instagramVerificationMode: igMode,
      subscriptionStatus,
      checkedAt: now.toDate().toISOString(),
      detail: tgErrorDetail,
    };
  },
);

/**
 * 3. Server-only authoritative Lucky Wheel spin inside a Firestore Transaction.
 *    Enforces idempotency, rate limit, subscription status, campaign window, and stock.
 */
exports.spinWheel = onCall(
  { region: 'us-central1', cors: true },
  async (request) => {
    if (!request.auth?.uid) {
      throw new HttpsError('unauthenticated', 'Avtorizatsiya talab etiladi.');
    }

    const uid = request.auth.uid;
    const rawRequestId = String(request.data?.requestId || '').trim();
    if (!/^[A-Za-z0-9_-]{8,80}$/.test(rawRequestId)) {
      throw new HttpsError(
        'invalid-argument',
        'Noto\'g\'ri so\'rov identifikatori (requestId).',
      );
    }

    const lockDocId = `${uid}_${rawRequestId}`;
    const lockRef = db.collection('spin_requests').doc(lockDocId);
    const userRef = db.collection('users').doc(uid);
    const subRef = db.collection('subscriptions').doc(uid);
    const settingsRef = db.collection('settings').doc('general');
    const campaignsQuery = db
      .collection('campaigns')
      .where('active', '==', true)
      .limit(1);

    const result = await db.runTransaction(async (tx) => {
      const existingLock = await tx.get(lockRef);
      if (existingLock.exists) {
        return {
          ...existingLock.data(),
          duplicate: true,
        };
      }

      const [settingsSnap, userSnap, subSnap, prizesSnap, campaignsSnap] =
        await Promise.all([
          tx.get(settingsRef),
          tx.get(userRef),
          tx.get(subRef),
          tx.get(db.collection('sovrunlar')),
          tx.get(campaignsQuery),
        ]);

      const settings = settingsSnap.exists ? settingsSnap.data() : {};
      if (settings.maintenanceMode === true) {
        throw new HttpsError(
          'unavailable',
          'Tizimda texnik ishlar olib borilmoqda. Birozdan so\'ng urinib ko\'ring.',
        );
      }
      if (settings.campaignActive === false) {
        throw new HttpsError(
          'failed-precondition',
          'Aksiya vaqtincha yakunlandi.',
        );
      }

      const activeCampaign = !campaignsSnap.empty
        ? { id: campaignsSnap.docs[0].id, ...campaignsSnap.docs[0].data() }
        : null;

      const nowMs = Date.now();
      const startMs =
        activeCampaign?.startAt?.toMillis?.() ??
        settings.campaignStart?.toMillis?.();
      const endMs =
        activeCampaign?.endAt?.toMillis?.() ??
        settings.campaignEnd?.toMillis?.();
      if (startMs && nowMs < startMs) {
        throw new HttpsError('failed-precondition', 'Aksiya hali boshlanmagan.');
      }
      if (endMs && nowMs > endMs) {
        throw new HttpsError(
          'failed-precondition',
          'Aksiya vaqtincha yakunlandi.',
        );
      }

      if (!userSnap.exists) {
        throw new HttpsError(
          'failed-precondition',
          'Foydalanuvchi profili topilmadi.',
        );
      }
      const user = userSnap.data() || {};
      if (user.isBlocked === true) {
        throw new HttpsError(
          'permission-denied',
          'Sizning hisobingiz bloklangan.',
        );
      }

      // Rate limit guard against rapid parallel calls
      const lastSpinMs = user.lastSpinAttemptAt?.toMillis?.() || 0;
      if (nowMs - lastSpinMs < RATE_LIMIT_MS) {
        throw new HttpsError(
          'resource-exhausted',
          'Juda tez so\'rov yuborildi. Iltimos, biroz kuting.',
        );
      }

      const subData = subSnap.exists ? subSnap.data() : {};
      if (user.subscriptionStatus !== true || subData.telegramSubscribed !== true) {
        throw new HttpsError(
          'failed-precondition',
          'O\'yinda qatnashish uchun Telegram kanaliga obuna bo\'ling.',
        );
      }

      const maxSpins = Number(
        activeCampaign?.maxSpinsPerUser ?? settings.maxSpins ?? 1,
      );
      const spinsUsed = Number(user.spinsUsed ?? 0);
      if (spinsUsed >= maxSpins) {
        throw new HttpsError(
          'resource-exhausted',
          'Sizning aylanish imkoniyatingiz tugadi.',
        );
      }

      const availablePrizes = prizesSnap.docs
        .map((doc) => {
          const data = doc.data() || {};
          return {
            id: doc.id,
            ...data,
            name: data.name || data.nomi || data.label || 'Sovg\'a',
            probability: Number(data.probability ?? data.ehtimol ?? 0),
            remainingQuantity: Number(
              data.remainingQuantity ?? data.qolgan ?? 0,
            ),
            active: data.active !== false && data.faol !== false,
          };
        })
        .filter(
          (p) => p.active === true && Number(p.remainingQuantity ?? 0) > 0,
        );

      if (availablePrizes.length === 0) {
        throw new HttpsError(
          'resource-exhausted',
          'Aksiya vaqtincha yakunlandi.',
        );
      }

      const selectedPrize = selectWeightedPrize(availablePrizes);
      const newRemaining = Number(selectedPrize.remainingQuantity) - 1;
      const prizeCode = generatePrizeCode();
      const now = Timestamp.now();

      const spinRef = db.collection('spins').doc();
      const winnerRef = db.collection('winners').doc();
      const publicWinnerRef = db.collection('public_winners').doc(winnerRef.id);
      const campaignId = activeCampaign?.id || 'new_year_2026';

      const displayUsername =
        user.username && String(user.username).trim()
          ? `@${String(user.username).trim()}`
          : String(user.firstName || 'Ishtirokchi');

      const prizeRef = db.collection('sovrunlar').doc(selectedPrize.id);
      tx.update(prizeRef, {
        remainingQuantity: newRemaining,
        qolgan: newRemaining,
        updatedAt: now,
      });

      tx.update(userRef, {
        spinsUsed: spinsUsed + 1,
        lastSeenAt: now,
        lastSpinAttemptAt: now,
      });

      tx.set(spinRef, {
        spinId: spinRef.id,
        userId: uid,
        prizeId: selectedPrize.id,
        prizeName: selectedPrize.name,
        prizeCode,
        createdAt: now,
        status: 'new',
        campaignId,
      });

      tx.set(winnerRef, {
        winnerId: winnerRef.id,
        userId: uid,
        username: displayUsername,
        prizeId: selectedPrize.id,
        prizeName: selectedPrize.name,
        prizeCode,
        wonAt: now,
        claimed: false,
        claimedAt: null,
        status: 'new',
      });

      tx.set(publicWinnerRef, {
        winnerId: winnerRef.id,
        maskedUsername: maskUsername(user.username || user.firstName),
        prizeName: selectedPrize.name,
        wonAt: now,
      });

      const responsePayload = {
        spinId: spinRef.id,
        winnerId: winnerRef.id,
        prizeId: selectedPrize.id,
        prizeName: selectedPrize.name,
        prizeCode,
        remainingQuantity: newRemaining,
        spinsUsed: spinsUsed + 1,
        maxSpins,
        createdAt: now.toDate().toISOString(),
        status: 'new',
      };

      tx.set(lockRef, responsePayload);
      return responsePayload;
    });

    return result;
  },
);

/**
 * 4. Admin-only helper to seed default settings, campaign, and starter prizes.
 */
exports.adminSeedDefaults = onCall(
  { region: 'us-central1', cors: true },
  async (request) => {
    await assertAdmin(request.auth?.uid);

    const now = Timestamp.now();
    const settingsRef = db.collection('settings').doc('general');
    const settingsSnap = await settingsRef.get();

    if (!settingsSnap.exists) {
      await settingsRef.set({
        storeName: 'MIGALAXYSHOP',
        logoUrl: '',
        bannerUrl: '',
        decorUrl: '',
        telegramLink: 'https://t.me/migalaxyshop_uz',
        instagramLink:
          'https://www.instagram.com/migalaxyshop.uz?dmpr=Mno0bmtubnV0eThp',
        telegramChannelUsername: '@migalaxyshop_uz',
        maxSpins: 1,
        campaignActive: true,
        campaignStart: null,
        campaignEnd: null,
        maintenanceMode: false,
        instagramVerificationMode: 'manual',
        termsText: '',
      });
    }

    const campaignRef = db.collection('campaigns').doc('new_year_2026');
    const campaignSnap = await campaignRef.get();
    if (!campaignSnap.exists) {
      await campaignRef.set({
        campaignId: 'new_year_2026',
        title: 'MIGALAXYSHOP Yangi Yil Maxsus Aksiyasi',
        description: 'Obuna bo\'ling va qimmatbaho sovg\'alar yuting!',
        startAt: null,
        endAt: null,
        active: true,
        maxSpinsPerUser: 1,
      });
    }

    const existingPrizes = await db.collection('sovrunlar').limit(1).get();
    let seededCount = 0;

    if (existingPrizes.empty) {
      const starterPrizes = [
        {
          prizeId: 'prize_iphone16',
          name: 'iPhone 16 Pro Max',
          nomi: 'iPhone 16 Pro Max',
          description: '256GB Titanium — Yangi yil bosh sovg\'asi!',
          imageUrl: '',
          iconName: 'iphone',
          quantity: 1,
          miqdor: 1,
          remainingQuantity: 1,
          qolgan: 1,
          probability: 0.02,
          ehtimol: 0.02,
          active: true,
          faol: true,
          displayOrder: 0,
          colorIndex: 0,
        },
        {
          prizeId: 'prize_airpods',
          name: 'AirPods Max',
          nomi: 'AirPods Max',
          description: 'Original shovqin bosuvchi naushnik',
          imageUrl: '',
          iconName: 'headphones',
          quantity: 2,
          miqdor: 2,
          remainingQuantity: 2,
          qolgan: 2,
          probability: 0.08,
          ehtimol: 0.08,
          active: true,
          faol: true,
          displayOrder: 1,
          colorIndex: 1,
        },
        {
          prizeId: 'prize_watch',
          name: 'Galaxy Watch 6',
          nomi: 'Galaxy Watch 6',
          description: 'Aqlli soat va fitnes treker',
          imageUrl: '',
          iconName: 'watch',
          quantity: 5,
          miqdor: 5,
          remainingQuantity: 5,
          qolgan: 5,
          probability: 0.12,
          ehtimol: 0.12,
          active: true,
          faol: true,
          displayOrder: 2,
          colorIndex: 2,
        },
        {
          prizeId: 'prize_speaker',
          name: 'Mi Smart Speaker',
          nomi: 'Mi Smart Speaker',
          description: 'Yuqori sifatli ovozli karnay',
          imageUrl: '',
          iconName: 'speaker',
          quantity: 10,
          miqdor: 10,
          remainingQuantity: 10,
          qolgan: 10,
          probability: 0.18,
          ehtimol: 0.18,
          active: true,
          faol: true,
          displayOrder: 3,
          colorIndex: 3,
        },
        {
          prizeId: 'prize_voucher100',
          name: '100 000 so\'m Vaucher',
          nomi: '100 000 so\'m Vaucher',
          description: 'MIGALAXYSHOP xaridlari uchun chegirma',
          imageUrl: '',
          iconName: 'voucher',
          quantity: 50,
          miqdor: 50,
          remainingQuantity: 50,
          qolgan: 50,
          probability: 0.28,
          ehtimol: 0.28,
          active: true,
          faol: true,
          displayOrder: 4,
          colorIndex: 4,
        },
        {
          prizeId: 'prize_voucher50',
          name: '50 000 so\'m Vaucher',
          nomi: '50 000 so\'m Vaucher',
          description: 'MIGALAXYSHOP xaridlari uchun vaucher',
          imageUrl: '',
          iconName: 'voucher',
          quantity: 100,
          miqdor: 100,
          remainingQuantity: 100,
          qolgan: 100,
          probability: 0.32,
          ehtimol: 0.32,
          active: true,
          faol: true,
          displayOrder: 5,
          colorIndex: 5,
        },
      ];

      const batch = db.batch();
      for (const p of starterPrizes) {
        batch.set(db.collection('sovrunlar').doc(p.prizeId), {
          ...p,
          createdAt: now,
          updatedAt: now,
        });
      }
      await batch.commit();
      seededCount = starterPrizes.length;
    }

    return { ok: true, seededPrizes: seededCount };
  },
);
