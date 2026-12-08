import 'package:flutter/material.dart';
import '../models/settings_model.dart';
import '../models/subscription_model.dart';
import '../models/user_model.dart';
import '../services/subscription_service.dart';
import '../utils/app_colors.dart';
import 'gradient_glow_button.dart';
import 'svg_icons.dart';

class SubscriptionCard extends StatefulWidget {
  final SettingsModel settings;
  final UserModel? user;
  final SubscriptionModel? subscription;
  final SubscriptionService subscriptionService;
  final bool authAvailable;
  final VoidCallback onVerified;

  const SubscriptionCard({
    super.key,
    required this.settings,
    required this.user,
    required this.subscription,
    required this.subscriptionService,
    this.authAvailable = true,
    required this.onVerified,
  });

  @override
  State<SubscriptionCard> createState() => _SubscriptionCardState();
}

class _SubscriptionCardState extends State<SubscriptionCard> {
  final TextEditingController _tgIdController = TextEditingController();
  bool _isChecking = false;
  String? _statusMessage;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    if ((widget.user?.telegramId ?? '').isNotEmpty) {
      _tgIdController.text = widget.user!.telegramId;
    }
  }

  @override
  void didUpdateWidget(covariant SubscriptionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newTgId = widget.user?.telegramId ?? '';
    if (newTgId.isNotEmpty && _tgIdController.text.isEmpty) {
      _tgIdController.text = newTgId;
    }
  }

  @override
  void dispose() {
    _tgIdController.dispose();
    super.dispose();
  }

  Future<void> _openTelegram() async {
    await widget.subscriptionService.launchSocialUrl(
      widget.settings.telegramLink,
      isTelegram: true,
    );
    if (mounted) setState(() {});
  }

  Future<void> _openInstagram() async {
    await widget.subscriptionService.launchSocialUrl(
      widget.settings.instagramLink,
      isTelegram: false,
    );
    if (mounted) setState(() {});
  }

  Future<void> _verifyNow() async {
    if (_isChecking) return;
    if (!widget.authAvailable) {
      setState(() {
        _isError = true;
        _statusMessage =
            'Avtorizatsiya faol emas. Avval Firebase Console -> Authentication -> Anonymous kirish usulini yoqing.';
      });
      return;
    }

    setState(() {
      _isChecking = true;
      _statusMessage = null;
      _isError = false;
    });

    try {
      final result = await widget.subscriptionService.verifyOnServer(
        telegramId: _tgIdController.text.trim(),
      );

      if (!mounted) return;
      if (result.subscriptionStatus) {
        setState(() {
          _isError = false;
          _statusMessage =
              'Obuna tasdiqlandi! Endi barabanni aylantirishingiz mumkin.';
        });
        widget.onVerified();
      } else {
        final missingParts = <String>[];
        if (!result.telegramSubscribed) {
          missingParts.add(
              'O\'yinda qatnashish uchun Telegram kanaliga obuna bo\'ling');
        }
        if (result.instagramVerificationMode == 'admin_review' &&
            result.instagramStatus != 'verified') {
          missingParts.add(
              'Instagram obunangiz admin tekshiruvini kutmoqda');
        } else if (result.instagramStatus == 'pending') {
          missingParts.add(
              'Instagram sahifani oching va kuzatganingizni belgilang');
        }
        setState(() {
          _isError = true;
          _statusMessage = missingParts.join(' • ');
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isError = true;
        _statusMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _isChecking = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tgDone = widget.subscription?.telegramSubscribed == true;
    final igStatus = widget.subscription?.instagramStatus ?? 'pending';
    final igDone = igStatus == 'verified' || igStatus == 'manual_confirmed';
    final needsTgIdInput = (widget.user?.telegramId ?? '').isEmpty;
    final isAdminReviewMode =
        widget.settings.instagramVerificationMode == 'admin_review';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.accentGold.withValues(alpha: 0.35),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryOrange.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.verified_user_rounded,
                  color: AppColors.accentGold,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Obuna shartlari',
                      style: TextStyle(
                        color: AppColors.textWhite,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Telegram serverda tekshiriladi; Instagram alohida tasdiqlanadi',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          _SocialStepTile(
            title: 'Telegramga obuna bo\'lish',
            subtitle:
                '${widget.settings.telegramChannelUsername} (Bot API orqali tekshiriladi)',
            icon: SvgIcons.getIconByName('telegram', size: 20, color: Colors.white),
            iconBg: const Color(0xFF0088CC),
            isDone: tgDone,
            actionLabel: tgDone ? 'Obuna bor' : 'Obuna bo\'lish',
            onTap: _openTelegram,
          ),
          const SizedBox(height: 10),
          _SocialStepTile(
            title: 'Instagramni kuzatish',
            subtitle: isAdminReviewMode
                ? '@migalaxyshop.uz (Admin tomonidan tekshiriladi)'
                : '@migalaxyshop.uz (Sahifaga o\'tib kuzating)',
            icon: SvgIcons.getIconByName('instagram', size: 20, color: Colors.white),
            iconBg: const Color(0xFFE1306C),
            isDone: igDone,
            actionLabel: igDone ? 'Tasdiqlandi' : 'Kuzatish',
            onTap: _openInstagram,
          ),

          if (!isAdminReviewMode && !igDone) ...[
            const SizedBox(height: 8),
            CheckboxListTile(
              value: widget.subscriptionService.instagramManualConfirmed,
              onChanged: (val) {
                setState(() {
                  widget.subscriptionService.instagramManualConfirmed =
                      val ?? false;
                });
              },
              dense: true,
              contentPadding: EdgeInsets.zero,
              activeColor: AppColors.primaryOrange,
              checkColor: AppColors.bgDark,
              title: const Text(
                'Instagram sahifasiga obuna bo\'ldim (qo\'lda tasdiqlash)',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ],

          if (needsTgIdInput) ...[
            const SizedBox(height: 10),
            TextField(
              controller: _tgIdController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: AppColors.textWhite, fontSize: 14),
              decoration: InputDecoration(
                labelText: 'Telegram ID (veb rejim uchun)',
                hintText: 'Masalan: 123456789',
                labelStyle:
                    const TextStyle(color: AppColors.textMuted, fontSize: 12),
                hintStyle: TextStyle(
                  color: AppColors.textMuted.withValues(alpha: 0.5),
                ),
                filled: true,
                fillColor: AppColors.bgSurface,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.borderSubtle),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.borderSubtle),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primaryOrange),
                ),
              ),
            ),
          ],

          if (_statusMessage != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: (_isError ? AppColors.errorRed : AppColors.successGreen)
                    .withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: (_isError ? AppColors.errorRed : AppColors.successGreen)
                      .withValues(alpha: 0.5),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _isError
                        ? Icons.error_outline_rounded
                        : Icons.check_circle_rounded,
                    size: 18,
                    color: _isError ? AppColors.errorRed : AppColors.successGreen,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _statusMessage!,
                      style: TextStyle(
                        color:
                            _isError ? AppColors.errorRed : AppColors.successGreen,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 14),
          GradientGlowButton(
            label: 'Obunani tekshirish',
            icon: Icons.verified_rounded,
            isLoading: _isChecking,
            onPressed: _verifyNow,
          ),
        ],
      ),
    );
  }
}

class _SocialStepTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget icon;
  final Color iconBg;
  final bool isDone;
  final String actionLabel;
  final VoidCallback onTap;

  const _SocialStepTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconBg,
    required this.isDone,
    required this.actionLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDone
              ? AppColors.successGreen.withValues(alpha: 0.55)
              : AppColors.borderSubtle,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: icon,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textWhite,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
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
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  isDone ? AppColors.successGreen : AppColors.primaryOrange,
              foregroundColor:
                  isDone ? AppColors.bgDark : AppColors.textWhite,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              minimumSize: const Size(0, 34),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            child: Text(
              actionLabel,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
