# MIGALAXYSHOP — Yangi Yil Sovg'ali Barabani

MIGALAXYSHOP do'koni uchun **Flutter (Telegram Mini App + Responsive Web + Mobile)** va **Firebase (Auth, Firestore, Storage, Cloud Functions, Hosting)** asosida qurilgan tijoriy Yangi Yil sovg'ali baraban platformasi.

## Asosiy imkoniyatlar

- **Premium qora, to'q sariq va oltin UI**: `#101010` fon, `#191919` kartochkalar, `#FF7900` / `#FF9D00` gradient va `#FFD166` oltin aksentlar.
- **Kirish ekrani (Welcome Screen)**, **Sovg'alar vitrinasi**, **O'yin qoidalari** sahifasi, **Mening yutuqlarim** va shaxsiy ma'lumotlarsiz **Oxirgi g'oliblar** lentasi.
- **3D Baraban + Ovoz va Animatsiyalar**: harakatlanuvchi qor, yulduzlar, salyut, konfetti, Web Audio tovush effekti va harakatlarni yoqish/o'chirish tugmasi.
- **Server tomonidagi xavfsiz yutuq aniqlash**: `functions/index.js` (`spinWheel`) Firestore tranzaksiyasi ichida ehtimollik bo'yicha yutuq tanlaydi, zaxirani kamaytiradi, idempotency va rate-limiting bilan himoyalaydi.
- **Telegram va Instagram shartlari**: Telegram obunasi serverda Telegram Bot API `getChatMember` orqali tekshiriladi; Instagram uchun alohida qo'lda/admin tasdiqlash rejimi mavjud (soxta avtomatik API tekshiruvi yo'q).

---

## `[firebase_auth/configuration-not-found]` xatoligini tuzatish

Agar brauzerda `[firebase_auth/configuration-not-found]` chiqsa, bu Firebase loyihasida (`baraban-b501c`) **Authentication** bo'limi hali yoqilmaganini bildiradi:

1. [Firebase Console](https://console.firebase.google.com/) da `baraban-b501c` loyihasini oching.
2. Chap menyudan **Build -> Authentication** ga kiring va **Get started** tugmasini bosing.
3. **Sign-in method** bo'limida:
   - **Anonymous** ni tanlab **Enable** -> **Save** bosing.
   - **Email/Password** ni tanlab **Enable** -> **Save** bosing (Admin panel uchun).
4. Sahifani yangilang (`F5`).

---

## Firebase API konfiguratsiyasi va server maxfiy kalitlari o'rtasidagi farq

- **Public Firebase Client Config** (`lib/firebase_options.dart`, `android/app/google-services.json`): `apiKey`, `projectId`, `appId` — bular ilovani Firebase loyihasiga ulaydigan ommaviy identifikatorlardir (Security Rules himoya qiladi).
- **Server Maxfiy Kalitlari** (`functions/.env` ichidagi `TELEGRAM_BOT_TOKEN` va Firebase Admin SDK): bu kalitlar **hech qachon** Flutter/frontend kodiga qo'shilmaydi, faqat Cloud Functions serverida saqlanadi.

---

## Noldan o'rnatish va Deploy qilish (18 qadam)

1. **Firebase Console'da loyiha yaratish**: [console.firebase.google.com](https://console.firebase.google.com/) da loyiha yarating va Blaze tarifiga o'tkazing.
2. **Web App qo'shish**: Project Overview -> Web (`</>`) ilovasini qo'shing.
3. **Firebase konfiguratsiyasini olish**: `flutterfire configure` buyrug'i `lib/firebase_options.dart` va `android/app/google-services.json` ni yangilaydi.
4. **`.env` faylini yaratish**:
   ```bash
   cp functions/.env.example functions/.env
   ```
5. **Firestore Database ochish**: Firestore Database -> Create database -> Production mode.
6. **Authentication sozlash**: Authentication -> Get started -> **Anonymous** va **Email/Password** ni yoqing.
7. **Storage sozlash**: Storage -> Get started -> Production mode (`branding/logo/`, `prizes/`, `banners/`, `decorations/`).
8. **Cloud Functions tayyorlash**:
   ```bash
   cd functions
   npm install
   cd ..
   ```
9. **Firebase CLI o'rnatish**:
   ```bash
   npm install -g firebase-tools
   ```
10. **Firebase login qilish**:
    ```bash
    firebase login
    ```
11. **Firestore va Storage Security Rules joylashtirish**:
    ```bash
    firebase deploy --only firestore:rules,firestore:indexes,storage
    ```
12. **Cloud Functions deploy qilish**:
    ```bash
    firebase deploy --only functions
    ```
13. **Flutter Web build va Hosting deploy qilish**:
    ```bash
    flutter pub get
    flutter build web --release
    firebase deploy --only hosting
    ```
14. **Telegram BotFather orqali bot yaratish**: [@BotFather](https://t.me/BotFather) da `/newbot` orqali bot yarating va tokenni oling.
15. **Botni kanalga administrator qilish**: `@migalaxyshop_uz` kanaliga botni Administrator sifatida qo'shing (`getChatMember` ishlashi uchun majburiy).
16. **Bot tokenini serverda saqlash**: `functions/.env` ichida:
    ```env
    TELEGRAM_BOT_TOKEN=1234567890:HAQIQIY_BOT_TOKEN
    TELEGRAM_CHANNEL_ID=@migalaxyshop_uz
    ```
    So'ng `firebase deploy --only functions` ni qayta bajaring.
17. **Telegram Mini App URL sozlash**: `@BotFather` da `/setmenubutton` orqali `https://<project-id>.web.app` manzilini kiriting.
18. **Birinchi adminni qo'shish va sinash**: Authentication -> Users da admin email/parol yarating, UID ni olib Firestore'da `admins/{UID}` hujjatini yarating:
    ```json
    {
      "uid": "<ADMIN_UID>",
      "role": "superadmin",
      "active": true,
      "createdAt": "<Server Timestamp>"
    }
    ```

## Ishga tushirish va Test buyruqlari

```bash
flutter pub get
flutter analyze
flutter test
flutter build web --release
```
