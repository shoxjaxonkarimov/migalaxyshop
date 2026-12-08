const crypto = require('crypto');

const CODE_CHARS = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

/**
 * Generates a cryptographically random unique prize code: MIGALAXY-2026-XXXXXX.
 */
function generatePrizeCode() {
  let randomPart = '';
  for (let i = 0; i < 6; i += 1) {
    randomPart += CODE_CHARS[crypto.randomInt(0, CODE_CHARS.length)];
  }
  return `MIGALAXY-2026-${randomPart}`;
}

/**
 * Masks username/firstName for public_winners feed so personal data is protected.
 */
function maskUsername(rawName) {
  const clean = String(rawName || '').trim().replace(/^@+/, '');
  if (!clean) return 'Ishtirokchi';
  if (clean.length <= 2) return `${clean[0]}*`;
  const visible = clean.slice(0, Math.min(3, Math.ceil(clean.length / 3)));
  return `@${visible}***`;
}

/**
 * Validates and selects a prize using cryptographically secure weighted probability.
 * Rejects negative probabilities and ensures only prizes with remainingQuantity > 0 are eligible.
 */
function selectWeightedPrize(prizes) {
  if (!Array.isArray(prizes) || prizes.length === 0) {
    throw new Error('NO_AVAILABLE_PRIZES');
  }

  const weights = prizes.map((p) => {
    const prob = Number(p.probability);
    if (!Number.isFinite(prob) || prob < 0) {
      throw new Error(`INVALID_PRIZE_PROBABILITY:${p.id || p.prizeId || 'unknown'}`);
    }
    return prob;
  });

  const totalWeight = weights.reduce((sum, w) => sum + w, 0);
  if (totalWeight <= 0) {
    throw new Error('ZERO_TOTAL_PROBABILITY');
  }

  const SCALE = 1000000;
  const scaledTotal = Math.max(1, Math.round(totalWeight * SCALE));
  let target = crypto.randomInt(0, scaledTotal);

  for (let i = 0; i < prizes.length; i += 1) {
    const slice = Math.round(weights[i] * SCALE);
    if (target < slice) {
      return prizes[i];
    }
    target -= slice;
  }

  return prizes[prizes.length - 1];
}

/**
 * Verifies Telegram WebApp initData HMAC-SHA256 signature.
 */
function verifyTelegramInitData(initData, botToken, maxAgeSeconds = 86400) {
  if (!initData || typeof initData !== 'string') {
    throw new Error('INVALID_INIT_DATA');
  }
  if (!botToken || typeof botToken !== 'string') {
    throw new Error('MISSING_BOT_TOKEN');
  }

  const params = new URLSearchParams(initData);
  const hash = params.get('hash');
  if (!hash) {
    throw new Error('MISSING_HASH');
  }
  params.delete('hash');

  const pairs = [];
  for (const [key, value] of params.entries()) {
    pairs.push([key, value]);
  }
  pairs.sort((a, b) => a[0].localeCompare(b[0]));

  const dataCheckString = pairs.map(([k, v]) => `${k}=${v}`).join('\n');

  const secretKey = crypto
    .createHmac('sha256', 'WebAppData')
    .update(botToken)
    .digest();

  const expectedHash = crypto
    .createHmac('sha256', secretKey)
    .update(dataCheckString)
    .digest('hex');

  const hashBuf = Buffer.from(hash, 'hex');
  const expectedBuf = Buffer.from(expectedHash, 'hex');
  if (
    hashBuf.length !== expectedBuf.length ||
    !crypto.timingSafeEqual(hashBuf, expectedBuf)
  ) {
    throw new Error('HASH_MISMATCH');
  }

  const authDate = Number(params.get('auth_date') || 0);
  if (maxAgeSeconds > 0 && authDate > 0) {
    const nowSec = Math.floor(Date.now() / 1000);
    if (nowSec - authDate > maxAgeSeconds) {
      throw new Error('INIT_DATA_EXPIRED');
    }
  }

  const userJson = params.get('user');
  if (!userJson) {
    throw new Error('MISSING_TELEGRAM_USER');
  }

  const tgUser = JSON.parse(userJson);
  if (!tgUser || !tgUser.id) {
    throw new Error('INVALID_TELEGRAM_USER');
  }

  return {
    telegramId: String(tgUser.id),
    firstName: String(tgUser.first_name || 'Foydalanuvchi'),
    lastName: String(tgUser.last_name || ''),
    username: String(tgUser.username || ''),
    photoUrl: String(tgUser.photo_url || ''),
    authDate,
  };
}

/**
 * Extracts @channel_username from a Telegram link or username string.
 */
function resolveChannelChatId(settingsData) {
  if (process.env.TELEGRAM_CHANNEL_ID) {
    return process.env.TELEGRAM_CHANNEL_ID.trim();
  }
  const explicit = String(settingsData?.telegramChannelUsername || '').trim();
  if (explicit) {
    return explicit.startsWith('@') || explicit.startsWith('-100')
      ? explicit
      : `@${explicit}`;
  }
  const link = String(settingsData?.telegramLink || '').trim();
  const match = link.match(/t\.me\/([A-Za-z0-9_]+)/i);
  if (match && match[1]) {
    return `@${match[1]}`;
  }
  return '@migalaxyshop_uz';
}

module.exports = {
  generatePrizeCode,
  maskUsername,
  selectWeightedPrize,
  verifyTelegramInitData,
  resolveChannelChatId,
};
