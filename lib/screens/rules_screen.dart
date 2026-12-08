import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/settings_model.dart';
import '../utils/app_colors.dart';

class RulesScreen extends StatelessWidget {
  final SettingsModel settings;

  const RulesScreen({super.key, required this.settings});

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('dd.MM.yyyy HH:mm');
    final startText = settings.campaignStart != null
        ? df.format(settings.campaignStart!)
        : 'Aksiya faol holatda';
    final endText = settings.campaignEnd != null
        ? df.format(settings.campaignEnd!)
        : 'Sovg\'alar tugaguniga qadar';

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: AppColors.bgCard,
        foregroundColor: AppColors.textWhite,
        title: const Text(
          'O\'yin qoidalari',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (settings.termsText.trim().isNotEmpty)
                _RuleCard(
                  icon: Icons.campaign_rounded,
                  title: 'Do\'kon shartlari',
                  body: settings.termsText.trim(),
                ),
              _RuleCard(
                icon: Icons.people_alt_rounded,
                title: '1. Kimlar qatnasha oladi?',
                body:
                    '${settings.storeName} Yangi Yil aksiyasida Telegram Mini App yoki rasmiy veb-sahifa orqali kirgan barcha mijozlar ishtirok etishi mumkin.',
              ),
              _RuleCard(
                icon: Icons.verified_rounded,
                title: '2. Obuna talablari',
                body:
                    'O\'yinda qatnashish uchun rasmiy Telegram kanaliga (${settings.telegramChannelUsername}) obuna bo\'lish va Instagram sahifani kuzatish talab etiladi. Telegram obunasi serverda Telegram Bot API orqali tekshiriladi.',
              ),
              _RuleCard(
                icon: Icons.casino_rounded,
                title: '3. Aylanish limiti',
                body:
                    'Har bir foydalanuvchi uchun ruxsat etilgan maksimal aylanish soni: ${settings.maxSpins} ta. Limit va aksiya holati server tomonidan nazorat qilinadi.',
              ),
              const _RuleCard(
                icon: Icons.card_giftcard_rounded,
                title: '4. Sovg\'alar va zaxira',
                body:
                    'Barabandagi barcha sovg\'alar real zaxiraga ega. Sovg\'a zaxirasi tugaganda u avtomatik ravishda faol sektorlardan chiqariladi. Natija faqat serverda aniqlanadi.',
              ),
              const _RuleCard(
                icon: Icons.qr_code_2_rounded,
                title: '5. Yutuq kodi va olish tartibi',
                body:
                    'G\'olib bo\'lganingizda sizga unikal MIGALAXY-2026-XXXXXX kodi beriladi. Kodni "Mening yutuqlarim" bo\'limida saqlab qo\'ying va MIGALAXYSHOP menejeriga yoki do\'konga taqdim eting.',
              ),
              const _RuleCard(
                icon: Icons.schedule_rounded,
                title: '6. Yutuq kodidan foydalanish muddati',
                body:
                    'Yutuq kodlari aksiya yakunlangandan so\'ng 14 kun davomida amal qiladi. Soxtalashtirilgan yoki bekor qilingan kodlar qabul qilinmaydi.',
              ),
              _RuleCard(
                icon: Icons.date_range_rounded,
                title: '7. Aksiya muddati',
                body: 'Boshlanishi: $startText\nTugashi: $endText',
              ),
              const _RuleCard(
                icon: Icons.local_shipping_rounded,
                title: '8. Sovg\'alarni topshirish tartibi',
                body:
                    'Sovg\'alar MIGALAXYSHOP do\'konidan olib ketish yoki kelishuv asosida yetkazib berish orqali topshiriladi. Admin yutuqni tasdiqlagach holati "Sovg\'a topshirilgan"ga o\'zgaradi.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RuleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _RuleCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: AppColors.primaryOrange.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.accentGold, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textWhite,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  body,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
