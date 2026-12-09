import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import '../models/admin_model.dart';
import '../models/campaign_model.dart';
import '../models/prize_model.dart';
import '../models/settings_model.dart';
import '../models/spin_model.dart';
import '../models/subscription_model.dart';
import '../models/user_model.dart';
import '../models/winner_model.dart';
import 'storage_service.dart';
import 'telegram_webapp_bridge.dart';

class SpinServerException implements Exception {
  final String code;
  final String message;

  SpinServerException({required this.code, required this.message});

  @override
  String toString() => message;
}

class AuthBootstrapResult {
  final User? user;
  final bool authConfigMissing;
  final String? warningMessage;

  const AuthBootstrapResult({
    this.user,
    this.authConfigMissing = false,
    this.warningMessage,
  });
}

class PublicWinnerItem {
  final String winnerId;
  final String maskedUsername;
  final String prizeName;
  final DateTime wonAt;

  PublicWinnerItem({
    required this.winnerId,
    required this.maskedUsername,
    required this.prizeName,
    required this.wonAt,
  });

  factory PublicWinnerItem.fromMap(Map<String, dynamic> map, String docId) {
    final wonRaw = map['wonAt'];
    DateTime wonAt = DateTime.now();
    if (wonRaw is Timestamp) {
      wonAt = wonRaw.toDate();
    }
    return PublicWinnerItem(
      winnerId: (map['winnerId'] ?? docId).toString(),
      maskedUsername: (map['maskedUsername'] ?? 'Ishtirokchi').toString(),
      prizeName: (map['prizeName'] ?? '').toString(),
      wonAt: wonAt,
    );
  }
}

class ServerSpinResult {
  final String spinId;
  final String winnerId;
  final String prizeId;
  final String prizeName;
  final String prizeCode;
  final int remainingQuantity;
  final int spinsUsed;
  final int maxSpins;

  ServerSpinResult({
    required this.spinId,
    required this.winnerId,
    required this.prizeId,
    required this.prizeName,
    required this.prizeCode,
    required this.remainingQuantity,
    required this.spinsUsed,
    required this.maxSpins,
  });

  factory ServerSpinResult.fromMap(Map<String, dynamic> map) {
    return ServerSpinResult(
      spinId: (map['spinId'] ?? '').toString(),
      winnerId: (map['winnerId'] ?? '').toString(),
      prizeId: (map['prizeId'] ?? '').toString(),
      prizeName: (map['prizeName'] ?? '').toString(),
      prizeCode: (map['prizeCode'] ?? '').toString(),
      remainingQuantity: (map['remainingQuantity'] as num?)?.toInt() ?? 0,
      spinsUsed: (map['spinsUsed'] as num?)?.toInt() ?? 1,
      maxSpins: (map['maxSpins'] as num?)?.toInt() ?? 1,
    );
  }
}

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFunctions _functions =
      FirebaseFunctions.instanceFor(region: 'us-central1');
  final StorageService _storageService = StorageService();

  FirebaseAuth get auth => _auth;
  FirebaseFunctions get functions => _functions;

  /// Starter display prizes with bundled PNG artwork (used for wheel/showcase display
  /// before Firestore `prizes` is populated; real spins still run strictly on server).
  static final List<PrizeModel> starterPreviewPrizes = [
    PrizeModel(
      prizeId: 'prize_iphone16',
      name: 'iPhone 16 Pro Max',
      description: '256GB Titanium — Yangi yil bosh sovg\'asi!',
      iconName: 'iphone',
      assetPath: 'assets/prizes/iphone16.png',
      quantity: 1,
      remainingQuantity: 1,
      probability: 0.02,
      displayOrder: 0,
      colorIndex: 0,
    ),
    PrizeModel(
      prizeId: 'prize_airpods',
      name: 'AirPods Max',
      description: 'Original shovqin bosuvchi naushnik',
      iconName: 'headphones',
      assetPath: 'assets/prizes/airpods_max.png',
      quantity: 2,
      remainingQuantity: 2,
      probability: 0.08,
      displayOrder: 1,
      colorIndex: 1,
    ),
    PrizeModel(
      prizeId: 'prize_watch',
      name: 'Galaxy Watch 6',
      description: 'Aqlli soat va fitnes treker',
      iconName: 'watch',
      assetPath: 'assets/prizes/galaxy_watch.png',
      quantity: 5,
      remainingQuantity: 5,
      probability: 0.12,
      displayOrder: 2,
      colorIndex: 2,
    ),
    PrizeModel(
      prizeId: 'prize_speaker',
      name: 'Mi Smart Speaker',
      description: 'Yuqori sifatli ovozli karnay',
      iconName: 'speaker',
      assetPath: 'assets/prizes/smart_speaker.png',
      quantity: 10,
      remainingQuantity: 10,
      probability: 0.18,
      displayOrder: 3,
      colorIndex: 3,
    ),
    PrizeModel(
      prizeId: 'prize_voucher100',
      name: '100 000 so\'m Vaucher',
      description: 'MIGALAXYSHOP xaridlari uchun chegirma',
      iconName: 'voucher',
      assetPath: 'assets/prizes/voucher_100k.png',
      quantity: 50,
      remainingQuantity: 50,
      probability: 0.28,
      displayOrder: 4,
      colorIndex: 4,
    ),
    PrizeModel(
      prizeId: 'prize_giftbox',
      name: 'Yangi Yil Sovg\'a Qutisi',
      description: 'MIGALAXYSHOP maxsus bayram to\'plami',
      iconName: 'gift',
      assetPath: 'assets/prizes/gift_box.png',
      quantity: 100,
      remainingQuantity: 100,
      probability: 0.32,
      displayOrder: 5,
      colorIndex: 5,
    ),
  ];

  String generateRequestId() {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final rand = Random.secure();
    final suffix =
        List.generate(12, (_) => chars[rand.nextInt(chars.length)]).join();
    return 'req_${DateTime.now().millisecondsSinceEpoch}_$suffix';
  }

  /// Authenticates via Telegram Mini App initData when inside Telegram,
  /// otherwise ensures a Firebase Auth session exists without crashing the UI
  /// if Firebase Authentication Anonymous sign-in is not yet enabled in Console.
  Future<AuthBootstrapResult> ensureAuthenticatedUser() async {
    TelegramWebAppBridge.ready();
    final tgContext = TelegramWebAppBridge.getContext();

    if (tgContext.isInsideTelegram) {
      try {
        final callable = _functions.httpsCallable('authenticateTelegram');
        final response = await callable.call<Map<String, dynamic>>({
          'initData': tgContext.initData,
        });
        final customToken = response.data['customToken'] as String?;
        if (customToken != null && customToken.isNotEmpty) {
          final cred = await _auth.signInWithCustomToken(customToken);
          return AuthBootstrapResult(user: cred.user);
        }
      } catch (_) {
        // Fallback to existing user or anonymous auth if Telegram function is not deployed yet
      }
    }

    if (_auth.currentUser != null) {
      return AuthBootstrapResult(user: _auth.currentUser);
    }

    try {
      final userCredential = await _auth.signInAnonymously();
      return AuthBootstrapResult(user: userCredential.user);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'configuration-not-found' ||
          e.code == 'operation-not-allowed' ||
          e.code == 'admin-restricted-operation') {
        return const AuthBootstrapResult(
          user: null,
          authConfigMissing: true,
          warningMessage:
              'Firebase Console -> Authentication -> Sign-in method bo\'limida "Anonymous" kirish usuli yoqilmagan. '
              'Hozir faqat ommaviy ma\'lumotlar ko\'rsatilmoqda.',
        );
      }
      return AuthBootstrapResult(
        user: null,
        warningMessage:
            'Avtorizatsiya xatoligi (${e.code}): ${e.message ?? "Qayta urinib ko'ring"}',
      );
    } catch (e) {
      return AuthBootstrapResult(
        user: null,
        warningMessage:
            'Internet aloqasi yoki Firebase sozlamasida xatolik: $e',
      );
    }
  }

  /// Ensures user profile exists in `users/{uid}` without touching protected fields.
  Future<UserModel?> ensureUserProfile(String uid) async {
    try {
      final tgContext = TelegramWebAppBridge.getContext();
      final docRef = _firestore.collection('users').doc(uid);
      final doc = await docRef.get();

      if (doc.exists && doc.data() != null) {
        await docRef.update({'lastSeenAt': Timestamp.now()}).catchError((_) {});
        return UserModel.fromMap(doc.data()!, uid);
      }

      final now = DateTime.now();
      final initialUser = UserModel(
        uid: uid,
        telegramId: tgContext.telegramId,
        firstName:
            tgContext.firstName.isNotEmpty ? tgContext.firstName : 'Mehmon',
        lastName: tgContext.lastName,
        username: tgContext.username,
        photoUrl: tgContext.photoUrl,
        createdAt: now,
        lastSeenAt: now,
        subscriptionStatus: false,
        spinsUsed: 0,
        isBlocked: false,
      );

      await docRef.set(initialUser.toMap());
      return initialUser;
    } catch (_) {
      return null;
    }
  }

  Stream<UserModel?> streamUserProfile(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return UserModel.fromMap(doc.data()!, doc.id);
    });
  }

  Stream<SubscriptionModel?> streamSubscription(String uid) {
    return _firestore
        .collection('subscriptions')
        .doc(uid)
        .snapshots()
        .map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return SubscriptionModel.fromMap(doc.data()!, doc.id);
    });
  }

  /// Streams active prizes with remaining stock > 0 for the wheel sectors.
  /// Displays starter preview prizes only when Firestore `sovrunlar` has no documents yet.
  Stream<List<PrizeModel>> streamActivePrizes() {
    return _firestore.collection('sovrunlar').snapshots().map((snapshot) {
      if (snapshot.docs.isEmpty) {
        return starterPreviewPrizes;
      }
      final list = snapshot.docs
          .map((doc) => PrizeModel.fromMap(doc.data(), doc.id))
          .where((p) => p.active && p.remainingQuantity > 0)
          .toList();
      list.sort((a, b) {
        final orderCmp = a.displayOrder.compareTo(b.displayOrder);
        return orderCmp != 0 ? orderCmp : a.colorIndex.compareTo(b.colorIndex);
      });
      return list;
    }).handleError((_) => starterPreviewPrizes);
  }

  /// Streams all active prizes for the Prizes Showcase.
  Stream<List<PrizeModel>> streamShowcasePrizes() {
    return _firestore.collection('sovrunlar').snapshots().map((snapshot) {
      if (snapshot.docs.isEmpty) {
        return starterPreviewPrizes;
      }
      final list = snapshot.docs
          .map((doc) => PrizeModel.fromMap(doc.data(), doc.id))
          .where((p) => p.active)
          .toList();
      list.sort((a, b) {
        final orderCmp = a.displayOrder.compareTo(b.displayOrder);
        return orderCmp != 0 ? orderCmp : a.colorIndex.compareTo(b.colorIndex);
      });
      return list;
    }).handleError((_) => starterPreviewPrizes);
  }

  /// One-shot safe fetches for HomeScreen (avoids Firestore JS 11.9.1 WatchStream ca9/b815 bug).
  Future<SettingsModel> fetchSettingsOnce() async {
    try {
      final doc = await _firestore.collection('settings').doc('general').get();
      if (doc.exists && doc.data() != null) {
        return SettingsModel.fromMap(doc.data()!);
      }
    } catch (_) {}
    return SettingsModel();
  }

  Future<CampaignModel?> fetchActiveCampaignOnce() async {
    try {
      final snap = await _firestore
          .collection('campaigns')
          .where('active', isEqualTo: true)
          .limit(1)
          .get();
      if (snap.docs.isNotEmpty) {
        final doc = snap.docs.first;
        return CampaignModel.fromMap(doc.data(), doc.id);
      }
    } catch (_) {}
    return null;
  }

  /// Returns ONLY real Firestore `sovrunlar` documents (empty list if Firestore is empty).
  Future<List<PrizeModel>> fetchShowcasePrizesOnce({bool rethrowOnError = false}) async {
    try {
      final snap = await _firestore.collection('sovrunlar').get();
      final list = snap.docs
          .map((doc) => PrizeModel.fromMap(doc.data(), doc.id))
          .where((p) => p.active)
          .toList();
      list.sort((a, b) {
        final orderCmp = a.displayOrder.compareTo(b.displayOrder);
        return orderCmp != 0 ? orderCmp : a.colorIndex.compareTo(b.colorIndex);
      });
      return list;
    } catch (e) {
      if (rethrowOnError) rethrow;
      return [];
    }
  }

  /// Executes a direct Firestore transaction when Cloud Functions aren't deployed yet
  /// (works when Firestore rules permit the current store admin / test session).
  Future<ServerSpinResult> performDirectFirestoreSpinTransaction({
    required String winnerDisplayName,
    required int maxSpins,
  }) async {
    return _firestore.runTransaction<ServerSpinResult>((tx) async {
      final prizesSnap = await _firestore.collection('sovrunlar').get();

      final available = <({PrizeModel model, DocumentReference<Map<String, dynamic>> ref})>[];
      for (final doc in prizesSnap.docs) {
        final freshSnap = await tx.get(doc.reference);
        if (!freshSnap.exists || freshSnap.data() == null) continue;
        final model = PrizeModel.fromMap(freshSnap.data()!, freshSnap.id);
        if (model.active && model.remainingQuantity > 0) {
          available.add((model: model, ref: doc.reference));
        }
      }

      if (available.isEmpty) {
        throw SpinServerException(
          code: 'resource-exhausted',
          message: 'Afsuski, barcha sovg\'alar zaxirasi tugagan.',
        );
      }

      final totalProb = available.fold<double>(
        0.0,
        (acc, p) => acc + (p.model.probability > 0 ? p.model.probability : 0.0),
      );
      var chosen = available.last;
      if (totalProb <= 0) {
        chosen = available[Random.secure().nextInt(available.length)];
      } else {
        double r = Random.secure().nextDouble() * totalProb;
        for (final p in available) {
          final w = p.model.probability > 0 ? p.model.probability : 0.0;
          if (r <= w) {
            chosen = p;
            break;
          }
          r -= w;
        }
      }

      final newRem = chosen.model.remainingQuantity - 1;
      final now = Timestamp.now();
      const codeChars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
      final rand = Random.secure();
      final suffix = List.generate(
        6,
        (_) => codeChars[rand.nextInt(codeChars.length)],
      ).join();
      final prizeCode = 'MIGALAXY-2026-$suffix';

      tx.update(chosen.ref, {
        'remainingQuantity': newRem,
        'qolgan': newRem,
        'updatedAt': now,
      });

      final winnerRef = _firestore.collection('public_winners').doc();
      tx.set(winnerRef, {
        'winnerId': winnerRef.id,
        'maskedUsername': winnerDisplayName,
        'prizeName': chosen.model.name,
        'wonAt': now,
      });

      return ServerSpinResult(
        spinId: winnerRef.id,
        winnerId: winnerRef.id,
        prizeId: chosen.model.prizeId,
        prizeName: chosen.model.name,
        prizeCode: prizeCode,
        remainingQuantity: newRem,
        spinsUsed: 1,
        maxSpins: maxSpins,
      );
    });
  }

  Future<List<PublicWinnerItem>> fetchPublicWinnersOnce() async {
    try {
      final snap = await _firestore
          .collection('public_winners')
          .orderBy('wonAt', descending: true)
          .limit(20)
          .get();
      return snap.docs
          .map((doc) => PublicWinnerItem.fromMap(doc.data(), doc.id))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<SpinModel>> fetchUserSpinsOnce(String uid) async {
    if (uid.isEmpty) return [];
    try {
      final snap = await _firestore
          .collection('spins')
          .where('userId', isEqualTo: uid)
          .orderBy('createdAt', descending: true)
          .limit(20)
          .get();
      return snap.docs
          .map((doc) => SpinModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Streams all prizes for the Admin Panel from Firestore `sovrunlar`.
  /// No server-side orderBy — console-created docs may lack `createdAt`.
  Stream<List<PrizeModel>> streamAllPrizes() {
    return _firestore.collection('sovrunlar').snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => PrizeModel.fromMap(doc.data(), doc.id))
          .toList();
      list.sort((a, b) {
        final orderCmp = a.displayOrder.compareTo(b.displayOrder);
        if (orderCmp != 0) return orderCmp;
        return a.createdAt.compareTo(b.createdAt);
      });
      return list;
    }).handleError((_) => <PrizeModel>[]);
  }

  Stream<SettingsModel> streamSettings() {
    return _firestore
        .collection('settings')
        .doc('general')
        .snapshots()
        .map((doc) {
      if (doc.exists && doc.data() != null) {
        return SettingsModel.fromMap(doc.data()!);
      }
      return SettingsModel();
    }).handleError((_) => SettingsModel());
  }

  Stream<CampaignModel?> streamActiveCampaign() {
    return _firestore
        .collection('campaigns')
        .where('active', isEqualTo: true)
        .limit(1)
        .snapshots()
        .map((snap) {
      if (snap.docs.isEmpty) return null;
      final doc = snap.docs.first;
      return CampaignModel.fromMap(doc.data(), doc.id);
    }).handleError((_) => null);
  }

  Stream<List<SpinModel>> streamUserSpins(String uid) {
    return _firestore
        .collection('spins')
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .limit(20)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => SpinModel.fromMap(doc.data(), doc.id))
            .toList())
        .handleError((_) => <SpinModel>[]);
  }

  Stream<List<PublicWinnerItem>> streamPublicWinners() {
    return _firestore
        .collection('public_winners')
        .orderBy('wonAt', descending: true)
        .limit(20)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => PublicWinnerItem.fromMap(doc.data(), doc.id))
            .toList())
        .handleError((_) => <PublicWinnerItem>[]);
  }

  Stream<List<WinnerModel>> streamAdminWinners() {
    return _firestore
        .collection('winners')
        .orderBy('wonAt', descending: true)
        .limit(100)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => WinnerModel.fromMap(doc.data(), doc.id))
            .toList())
        .handleError((_) => <WinnerModel>[]);
  }

  /// Authoritative server-side spin call. Never fakes a win on error.
  Future<ServerSpinResult> requestServerSpin({required String requestId}) async {
    try {
      final callable = _functions.httpsCallable(
        'spinWheel',
        options: HttpsCallableOptions(timeout: const Duration(seconds: 20)),
      );
      final response = await callable.call<Map<String, dynamic>>({
        'requestId': requestId,
      });
      final data = Map<String, dynamic>.from(response.data);
      if ((data['prizeId'] ?? '').toString().isEmpty ||
          (data['prizeCode'] ?? '').toString().isEmpty) {
        throw SpinServerException(
          code: 'invalid-response',
          message: 'Natijani olishda xatolik yuz berdi. Qayta urinib ko\'ring.',
        );
      }
      return ServerSpinResult.fromMap(data);
    } on FirebaseFunctionsException catch (e) {
      throw SpinServerException(
        code: e.code,
        message: _mapFunctionsErrorMessage(e),
      );
    } catch (e) {
      if (e is SpinServerException) rethrow;
      throw SpinServerException(
        code: 'network-error',
        message:
            'Internet aloqasi mavjud emas yoki server javob bermadi. Qayta urinib ko\'ring.',
      );
    }
  }

  String _mapFunctionsErrorMessage(FirebaseFunctionsException e) {
    final serverMsg = (e.message ?? '').trim();
    switch (e.code) {
      case 'unavailable':
        return serverMsg.isNotEmpty
            ? serverMsg
            : 'Natijani olishda xatolik yuz berdi. Qayta urinib ko\'ring.';
      case 'unauthenticated':
        return 'Avtorizatsiya talab etiladi. Firebase Authentication sozlamalarini tekshiring.';
      case 'permission-denied':
        return serverMsg.isNotEmpty ? serverMsg : 'Ruxsat rad etildi.';
      case 'failed-precondition':
      case 'resource-exhausted':
      case 'invalid-argument':
        return serverMsg.isNotEmpty
            ? serverMsg
            : 'Aylanish shartlari bajarilmagan.';
      default:
        return serverMsg.isNotEmpty
            ? serverMsg
            : 'Natijani olishda xatolik yuz berdi (${e.code}).';
    }
  }

  // --- Admin Auth & Management ---

  Future<AdminModel?> checkAdminStatus(String uid) async {
    try {
      final snap = await _firestore.collection('admins').doc(uid).get();
      if (!snap.exists || snap.data() == null) return null;
      final admin = AdminModel.fromMap(snap.data()!, snap.id);
      return admin.isValidAdmin ? admin : null;
    } catch (_) {
      return null;
    }
  }

  Future<AdminModel?> signInAdmin(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user;
    if (user == null) return null;
    final admin = await checkAdminStatus(user.uid);
    if (admin == null) {
      throw SpinServerException(
        code: 'not-admin',
        message:
            'Bu hisob Firestore `admins/${user.uid}` kolleksiyasida faol admin sifatida ro\'yxatdan o\'tmagan.',
      );
    }
    return admin;
  }

  Future<void> savePrize(PrizeModel prize, {bool isNew = false}) async {
    final docRef = prize.prizeId.isNotEmpty
        ? _firestore.collection('sovrunlar').doc(prize.prizeId)
        : _firestore.collection('sovrunlar').doc();

    final now = DateTime.now();
    final toSave = prize.copyWith(
      prizeId: docRef.id,
      createdAt: isNew ? now : prize.createdAt,
      updatedAt: now,
    );
    await docRef.set(toSave.toMap(), SetOptions(merge: true));
  }

  Future<void> deletePrize(PrizeModel prize) async {
    if (prize.imageUrl.trim().isNotEmpty) {
      await _storageService.deleteImageByUrl(prize.imageUrl);
    }
    await _firestore.collection('sovrunlar').doc(prize.prizeId).delete();
  }

  Future<void> updateSettings(SettingsModel settings) async {
    await _firestore
        .collection('settings')
        .doc('general')
        .set(settings.toMap(), SetOptions(merge: true));
  }

  Future<void> markWinnerClaimed(String winnerId, bool claimed) async {
    await _firestore.collection('winners').doc(winnerId).update({
      'claimed': claimed,
      'status': claimed ? 'claimed' : 'confirmed',
      'claimedAt': claimed ? Timestamp.now() : null,
    });
  }

  Future<int> seedDefaultsViaCloudFunction() async {
    final callable = _functions.httpsCallable('adminSeedDefaults');
    final res = await callable.call<Map<String, dynamic>>();
    return (res.data['seededPrizes'] as num?)?.toInt() ?? 0;
  }

  /// Uploads bundled PNG images to Firebase Storage (`prizes/{prizeId}/...`)
  /// and creates the 6 starter prizes + `settings/general` + `campaigns/new_year_2026`
  /// directly in Firestore so every item can be edited or deleted from Admin Panel.
  Future<int> seedStarterPrizesWithStorageImages() async {
    final now = DateTime.now();

    final settingsRef = _firestore.collection('settings').doc('general');
    final settingsSnap = await settingsRef.get();
    if (!settingsSnap.exists) {
      await settingsRef.set(SettingsModel().toMap());
    }

    final campaignRef = _firestore.collection('campaigns').doc('new_year_2026');
    final campaignSnap = await campaignRef.get();
    if (!campaignSnap.exists) {
      await campaignRef.set(CampaignModel(campaignId: 'new_year_2026').toMap());
    }

    int created = 0;
    for (final template in starterPreviewPrizes) {
      String uploadedUrl = '';
      if (template.assetPath.isNotEmpty) {
        final byteData = await rootBundle.load(template.assetPath);
        final bytes = byteData.buffer.asUint8List();
        final fileName = template.assetPath.split('/').last;
        uploadedUrl = await _storageService.uploadBytes(
          category: StorageAssetCategory.prize,
          bytes: bytes,
          fileName: fileName,
          itemId: template.prizeId,
        );
      }

      final prize = template.copyWith(
        imageUrl: uploadedUrl,
        createdAt: now,
        updatedAt: now,
      );
      await _firestore
          .collection('sovrunlar')
          .doc(prize.prizeId)
          .set(prize.toMap(), SetOptions(merge: true));
      created += 1;
    }

    return created;
  }
}
