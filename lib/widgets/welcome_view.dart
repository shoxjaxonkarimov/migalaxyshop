import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/settings_model.dart';
import '../utils/app_colors.dart';
import 'gradient_glow_button.dart';
import 'svg_icons.dart';

class WelcomeView extends StatelessWidget {
  final SettingsModel settings;
  final AppStrings strings;
  final VoidCallback onEnter;

  const WelcomeView({
    super.key,
    required this.settings,
    required this.strings,
    required this.onEnter,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: AppColors.cardGradient,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: AppColors.accentGold.withValues(alpha: 0.5),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryOrange.withValues(alpha: 0.28),
                  blurRadius: 34,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // MIGALAXYSHOP Emblem
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    gradient: AppColors.buttonGradient,
                    shape: BoxShape.circle,
                    boxShadow: AppColors.primaryGlow(opacity: 0.55),
                  ),
                  padding: const EdgeInsets.all(4),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.bgDark,
                      shape: BoxShape.circle,
                    ),
                    child: ClipOval(
                      child: settings.logoUrl.trim().isNotEmpty
                          ? Image.network(
                              settings.logoUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Padding(
                                padding: const EdgeInsets.all(20),
                                child: SvgIcons.getIconByName(
                                  'gift',
                                  size: 46,
                                  color: AppColors.accentGold,
                                ),
                              ),
                            )
                          : Padding(
                              padding: const EdgeInsets.all(20),
                              child: SvgIcons.getIconByName(
                                'gift',
                                size: 46,
                                color: AppColors.accentGold,
                              ),
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                Text(
                  settings.storeName.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textWhite,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2.0,
                  ),
                ),
                const SizedBox(height: 10),

                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryOrange.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.accentGold.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Text(
                    strings.welcomeCampaignBadge,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.accentGold,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                Text(
                  strings.welcomeSubtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 15,
                    height: 1.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 28),

                GradientGlowButton(
                  label: strings.tryLuckButton,
                  icon: Icons.auto_awesome_rounded,
                  height: 56,
                  onPressed: onEnter,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
