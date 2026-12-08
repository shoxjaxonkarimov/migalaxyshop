import 'package:flutter/material.dart';
import '../services/subscription_service.dart';
import '../utils/app_colors.dart';
import 'svg_icons.dart';

class SubscriptionModal extends StatefulWidget {
  final SubscriptionService subscriptionService;
  final Function(bool verified) onVerificationComplete;

  const SubscriptionModal({
    super.key,
    required this.subscriptionService,
    required this.onVerificationComplete,
  });

  @override
  State<SubscriptionModal> createState() => _SubscriptionModalState();
}

class _SubscriptionModalState extends State<SubscriptionModal> {
  bool _telegramClicked = false;
  bool _instagramClicked = false;
  bool _isChecking = false;
  String? _errorMessage;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.bgCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: AppColors.accentGold.withValues(alpha: 0.4),
          width: 1.2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryOrange.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primaryOrange, width: 1.5),
              ),
              child: const Icon(
                Icons.mark_email_read_rounded,
                color: AppColors.primaryOrange,
                size: 36,
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              'OBUNA BO\'LISH SHARTLARI',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textWhite,
                fontSize: 18,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.1,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Barabanni aylantirish uchun quyidagi ijtimoiy tarmoqlarimizga obuna bo\'ling:',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 20),

            _SubscriptionTaskTile(
              title: 'Telegram kanalimizga a\'zo bo\'ling',
              subtitle: '@migalaxyshop_uz',
              icon: SvgIcons.getIconByName('telegram', size: 22, color: Colors.white),
              bgColor: const Color(0xFF0088CC),
              isCompleted: _telegramClicked,
              onTap: () async {
                await widget.subscriptionService.launchSocialUrl(
                  'https://t.me/migalaxyshop_uz',
                  isTelegram: true,
                );
                setState(() {
                  _telegramClicked = true;
                  _errorMessage = null;
                });
              },
            ),

            const SizedBox(height: 12),

            _SubscriptionTaskTile(
              title: 'Instagram sahifamizga obuna bo\'ling',
              subtitle: '@migalaxyshop.uz',
              icon: SvgIcons.getIconByName('instagram', size: 22, color: Colors.white),
              bgColor: const Color(0xFFE1306C),
              isCompleted: _instagramClicked,
              onTap: () async {
                await widget.subscriptionService.launchSocialUrl(
                  'https://www.instagram.com/migalaxyshop.uz?dmpr=Mno0bmtubnV0eThp',
                  isTelegram: false,
                );
                setState(() {
                  _instagramClicked = true;
                  _errorMessage = null;
                });
              },
            ),

            if (_errorMessage != null) ...[
              const SizedBox(height: 14),
              Text(
                _errorMessage!,
                style: const TextStyle(
                  color: AppColors.errorRed,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isChecking
                    ? null
                    : () async {
                        setState(() {
                          _isChecking = true;
                        });

                        await Future.delayed(const Duration(milliseconds: 600));

                        if (_telegramClicked && _instagramClicked) {
                          widget.onVerificationComplete(true);
                          if (context.mounted) Navigator.of(context).pop();
                        } else {
                          setState(() {
                            _isChecking = false;
                            _errorMessage =
                                'Iltimos, ikkala havola orqali ham kanal va sahifamizga o\'ting!';
                          });
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryOrange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 6,
                ),
                child: _isChecking
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'OBUNANI TEKSHIRISH',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.1,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubscriptionTaskTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget icon;
  final Color bgColor;
  final bool isCompleted;
  final VoidCallback onTap;

  const _SubscriptionTaskTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.bgColor,
    required this.isCompleted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCompleted ? AppColors.successGreen : AppColors.borderSubtle,
          width: 1.2,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: bgColor,
                    shape: BoxShape.circle,
                  ),
                  child: icon,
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
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  isCompleted ? Icons.check_circle_rounded : Icons.open_in_new_rounded,
                  color: isCompleted ? AppColors.successGreen : AppColors.accentGold,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
