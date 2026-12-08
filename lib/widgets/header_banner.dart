import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../utils/app_colors.dart';
import 'svg_icons.dart';

class HeaderBanner extends StatelessWidget {
  final String storeName;
  final String logoUrl;
  final String telegramUrl;
  final String instagramUrl;
  final bool animationsEnabled;
  final VoidCallback onToggleAnimations;
  final VoidCallback onOpenAdmin;

  const HeaderBanner({
    super.key,
    this.storeName = 'MIGALAXYSHOP',
    this.logoUrl = '',
    this.telegramUrl = 'https://t.me/migalaxyshop_uz',
    this.instagramUrl =
        'https://www.instagram.com/migalaxyshop.uz?dmpr=Mno0bmtubnV0eThp',
    required this.animationsEnabled,
    required this.onToggleAnimations,
    required this.onOpenAdmin,
  });

  Future<void> _openUrl(String url) async {
    final uri = Uri.tryParse(url.trim());
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.accentGold.withValues(alpha: 0.35),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryOrange.withValues(alpha: 0.18),
            blurRadius: 18,
            spreadRadius: 1,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Brand Logo & Title
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: AppColors.buttonGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryOrange.withValues(alpha: 0.45),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: logoUrl.trim().isNotEmpty
                        ? Image.network(
                            logoUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Padding(
                              padding: const EdgeInsets.all(9),
                              child: SvgIcons.getIconByName(
                                'gift',
                                size: 22,
                                color: AppColors.bgDark,
                              ),
                            ),
                          )
                        : Padding(
                            padding: const EdgeInsets.all(9),
                            child: SvgIcons.getIconByName(
                              'gift',
                              size: 22,
                              color: AppColors.bgDark,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        storeName.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textWhite,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: AppColors.accentGold,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Flexible(
                            child: Text(
                              'Yangi Yil Sovg\'ali Barabani',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.accentGold,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Actions: Animation Toggle, Telegram, Instagram, Admin
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ActionIconPill(
                tooltip: animationsEnabled
                    ? 'Harakatlarni o\'chirish'
                    : 'Harakatlarni yoqish',
                onTap: onToggleAnimations,
                bgColor: animationsEnabled
                    ? AppColors.accentGold.withValues(alpha: 0.18)
                    : AppColors.bgSurface,
                borderColor: animationsEnabled
                    ? AppColors.accentGold.withValues(alpha: 0.6)
                    : AppColors.borderSubtle,
                icon: Icon(
                  animationsEnabled
                      ? Icons.auto_awesome_rounded
                      : Icons.motion_photos_off_rounded,
                  size: 18,
                  color: animationsEnabled
                      ? AppColors.accentGold
                      : AppColors.textMuted,
                ),
              ),
              const SizedBox(width: 6),
              _ActionIconPill(
                tooltip: 'Telegram kanal',
                onTap: () => _openUrl(telegramUrl),
                bgColor: const Color(0xFF0088CC),
                icon: SvgIcons.getIconByName(
                  'telegram',
                  size: 16,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 6),
              _ActionIconPill(
                tooltip: 'Instagram sahifa',
                onTap: () => _openUrl(instagramUrl),
                bgColor: const Color(0xFFE1306C),
                icon: SvgIcons.getIconByName(
                  'instagram',
                  size: 16,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 6),
              _ActionIconPill(
                tooltip: 'Admin panel',
                onTap: onOpenAdmin,
                bgColor: AppColors.bgSurface,
                borderColor: AppColors.primaryOrange.withValues(alpha: 0.45),
                icon: const Icon(
                  Icons.admin_panel_settings_rounded,
                  size: 18,
                  color: AppColors.primaryOrange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionIconPill extends StatelessWidget {
  final String tooltip;
  final VoidCallback onTap;
  final Widget icon;
  final Color bgColor;
  final Color? borderColor;

  const _ActionIconPill({
    required this.tooltip,
    required this.onTap,
    required this.icon,
    required this.bgColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
              border: borderColor != null
                  ? Border.all(color: borderColor!, width: 1)
                  : null,
            ),
            child: icon,
          ),
        ),
      ),
    );
  }
}
