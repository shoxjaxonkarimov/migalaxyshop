import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/prize_model.dart';
import '../services/firebase_service.dart';
import '../utils/app_colors.dart';
import 'gradient_glow_button.dart';
import 'prize_image.dart';

class WinnerDialog extends StatefulWidget {
  final ServerSpinResult result;
  final PrizeModel? prize;
  final bool animationsEnabled;
  final String telegramChannelUrl;

  const WinnerDialog({
    super.key,
    required this.result,
    this.prize,
    this.animationsEnabled = true,
    this.telegramChannelUrl = 'https://t.me/migalaxyshop_uz',
  });

  @override
  State<WinnerDialog> createState() => _WinnerDialogState();
}

class _WinnerDialogState extends State<WinnerDialog> {
  late final ConfettiController _confettiController;
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 4),
    );
    if (widget.animationsEnabled) {
      _confettiController.play();
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _copyCode() async {
    await Clipboard.setData(ClipboardData(text: widget.result.prizeCode));
    if (!mounted) return;
    setState(() => _copied = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Yutuq kodi nusxalandi!'),
        backgroundColor: AppColors.primaryOrange,
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _shareOnTelegram() async {
    final text = Uri.encodeComponent(
      'Men MIGALAXYSHOP Yangi Yil Barabanida "${widget.result.prizeName}" yutib oldim! 🎁✨',
    );
    final url = Uri.encodeComponent(widget.telegramChannelUrl);
    final shareUri = Uri.parse('https://t.me/share/url?url=$url&text=$text');
    if (await canLaunchUrl(shareUri)) {
      await launchUrl(shareUri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wonDate = DateFormat('dd.MM.yyyy HH:mm').format(DateTime.now());

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 18),
          child: SingleChildScrollView(
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: AppColors.cardGradient,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.accentGold, width: 1.8),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryOrange.withValues(alpha: 0.45),
                    blurRadius: 32,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 94,
                    height: 94,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: AppColors.buttonGradient,
                      shape: BoxShape.circle,
                      boxShadow: AppColors.primaryGlow(opacity: 0.55),
                    ),
                    child: ClipOval(
                      child: PrizeImage(
                        prize: widget.prize,
                        size: 46,
                        fallbackColor: AppColors.bgDark,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'TABRIKLAYMIZ!',
                    style: TextStyle(
                      color: AppColors.accentGold,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'SIZ MIGALAXYSHOP\'DAN SOVG\'A YUTDINGIZ!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.result.prizeName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textWhite,
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Yutuq sanasi: $wonDate',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bgDark,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.accentGold.withValues(alpha: 0.65),
                        width: 1.3,
                      ),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'SIZNING YUTUQ KODINGIZ',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: SelectableText(
                                widget.result.prizeCode,
                                style: const TextStyle(
                                  color: AppColors.accentGold,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: _copyCode,
                              tooltip: 'Nusxalash',
                              icon: Icon(
                                _copied
                                    ? Icons.check_rounded
                                    : Icons.copy_rounded,
                                color: _copied
                                    ? AppColors.successGreen
                                    : AppColors.primaryOrange,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Sovg\'ani olish uchun ushbu kodni MIGALAXYSHOP menejeriga yoki do\'konimizga ko\'rsating.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 18),
                  GradientGlowButton(
                    label: 'Yutuqni Telegram orqali ulashish',
                    icon: Icons.send_rounded,
                    onPressed: _shareOnTelegram,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.accentGold,
                            side: BorderSide(
                              color: AppColors.accentGold.withValues(alpha: 0.5),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () => Navigator.of(context).pop('my_wins'),
                          child: const Text(
                            'Yutuqlarim',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textWhite,
                            side: const BorderSide(color: AppColors.borderSubtle),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () => Navigator.of(context).pop('home'),
                          child: const Text(
                            'Bosh sahifaga',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        if (widget.animationsEnabled)
          Positioned(
            top: 20,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: pi / 2,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              numberOfParticles: 24,
              emissionFrequency: 0.06,
              gravity: 0.25,
              colors: const [
                AppColors.primaryOrange,
                AppColors.primaryOrangeGradient,
                AppColors.accentGold,
                AppColors.textWhite,
              ],
            ),
          ),
      ],
    );
  }
}
