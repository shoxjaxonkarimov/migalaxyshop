import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/prize_model.dart';
import '../utils/app_colors.dart';
import 'prize_image.dart';

class StoreWinnerEntry {
  final String id;
  final String winnerName;
  final String prizeId;
  final String prizeName;
  final String prizeCode;
  final DateTime wonAt;

  const StoreWinnerEntry({
    required this.id,
    required this.winnerName,
    required this.prizeId,
    required this.prizeName,
    required this.prizeCode,
    required this.wonAt,
  });
}

class HistorySection extends StatelessWidget {
  final List<StoreWinnerEntry> winners;
  final List<PrizeModel> allPrizes;

  const HistorySection({
    super.key,
    required this.winners,
    this.allPrizes = const [],
  });

  PrizeModel? _findPrize(String prizeId) {
    for (final p in allPrizes) {
      if (p.prizeId == prizeId) return p;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('dd.MM HH:mm');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.accentGold.withValues(alpha: 0.3),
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
                  Icons.emoji_events_rounded,
                  color: AppColors.accentGold,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'G\'oliblar',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textWhite,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.bgSurface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Text(
                  '${winners.length} ta g\'olib',
                  style: const TextStyle(
                    color: AppColors.accentGold,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (winners.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Text(
                'Birinchi g\'olib bo\'lish uchun barabanni aylantiring!',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
            )
          else
            ...winners.map((item) {
              final prize = _findPrize(item.prizeId);
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.bgSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.accentGold.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: AppColors.bgDark,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.accentGold.withValues(alpha: 0.4),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: PrizeImage(
                          prize: prize,
                          size: 22,
                          fallbackColor: AppColors.accentGold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${item.winnerName} — ${item.prizeName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textWhite,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.prizeCode.isNotEmpty
                                ? '${item.prizeCode} • ${df.format(item.wonAt)}'
                                : df.format(item.wonAt),
                            style: const TextStyle(
                              color: AppColors.accentGold,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (item.prizeCode.isNotEmpty)
                      IconButton(
                        tooltip: 'Kodni nusxalash',
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: item.prizeCode),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Yutuq kodi nusxalandi!'),
                              backgroundColor: AppColors.primaryOrange,
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.copy_rounded,
                          size: 18,
                          color: AppColors.textMuted,
                        ),
                      ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
