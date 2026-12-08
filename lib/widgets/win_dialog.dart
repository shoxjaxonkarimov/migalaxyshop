import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/spin_model.dart';
import '../models/prize_model.dart';
import '../utils/app_colors.dart';
import 'svg_icons.dart';

class WinDialog extends StatefulWidget {
  final PrizeModel prize;
  final SpinModel spin;

  const WinDialog({
    super.key,
    required this.prize,
    required this.spin,
  });

  @override
  State<WinDialog> createState() => _WinDialogState();
}

class _WinDialogState extends State<WinDialog> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 4),
    );
    _confettiController.play();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _shareOnTelegram() async {
    final message = Uri.encodeComponent(
      '🔥 Men MIGALAXYSHOP Yangi Yil Barabanida ${widget.prize.name} yutib oldim!\n'
      'Vaucher/Sovg\'a kodi: ${widget.spin.prizeCode}\n'
      'Siz ham imkoniyatingizni sinab ko\'ring: https://t.me/migalaxyshop_uz',
    );
    final url = 'https://t.me/share/url?url=$message';
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        ConfettiWidget(
          confettiController: _confettiController,
          blastDirectionality: BlastDirectionality.explosive,
          shouldLoop: false,
          colors: const [
            AppColors.primaryOrange,
            AppColors.accentGold,
            Colors.red,
            Colors.amber,
            Colors.white,
          ],
        ),

        Dialog(
          backgroundColor: AppColors.bgCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: const BorderSide(
              color: AppColors.accentGold,
              width: 1.8,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: AppColors.goldGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accentGold.withValues(alpha: 0.5),
                        blurRadius: 20,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: SvgIcons.getIconByName(
                    widget.prize.iconName,
                    size: 48,
                    color: AppColors.bgDark,
                  ),
                ),

                const SizedBox(height: 18),

                const Text(
                  'TABRIKLAYMIZ! SIZ YUTDINGIZ! 🎉',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.accentGold,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  widget.prize.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textWhite,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  widget.prize.description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.bgSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.primaryOrange.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'SOVRUN VA YUTUQ KODI:',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      SelectableText(
                        widget.spin.prizeCode,
                        style: const TextStyle(
                          color: AppColors.primaryOrange,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _shareOnTelegram,
                        icon: SvgIcons.getIconByName(
                          'telegram',
                          size: 18,
                          color: Colors.white,
                        ),
                        label: const Text('ULASHISH'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0088CC),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryOrange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text('Rahmat!'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
