import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../l10n/app_strings.dart';
import '../models/campaign_model.dart';
import '../models/prize_model.dart';
import '../models/settings_model.dart';
import '../services/firebase_service.dart';
import '../services/sound_service.dart';
import '../utils/app_colors.dart';
import '../widgets/festive_background.dart';
import '../widgets/gradient_glow_button.dart';
import '../widgets/header_banner.dart';
import '../widgets/history_section.dart';
import '../widgets/lucky_wheel_3d.dart';
import '../widgets/prizes_showcase.dart';
import '../widgets/svg_icons.dart';
import '../widgets/welcome_view.dart';
import '../widgets/winner_dialog.dart';
import 'admin_screen.dart';
import 'rules_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  final FestiveBackgroundController _bgController =
      FestiveBackgroundController();
  final GlobalKey<LuckyWheel3DState> _wheelKey =
      GlobalKey<LuckyWheel3DState>();
  final GlobalKey _historyKey = GlobalKey();
  final TextEditingController _playerNameController = TextEditingController();
  final AppStrings _strings = const AppStrings(AppLanguage.uz);

  User? _authUser;
  bool _initializing = true;
  bool _showWelcome = true;
  bool _animationsEnabled = true;
  bool _isRequestingSpin = false;

  SettingsModel _settings = SettingsModel();
  CampaignModel? _campaign;
  List<PrizeModel> _prizes = [];
  String? _firestoreError;
  final List<StoreWinnerEntry> _sessionWinners = [];
  List<StoreWinnerEntry> _remoteWinners = [];

  @override
  void initState() {
    super.initState();
    _bootstrapStore();
  }

  @override
  void dispose() {
    _bgController.dispose();
    _playerNameController.dispose();
    super.dispose();
  }

  Future<void> _bootstrapStore() async {
    final authFuture = _firebaseService.ensureAuthenticatedUser();
    final settingsFuture = _firebaseService.fetchSettingsOnce();
    final campaignFuture = _firebaseService.fetchActiveCampaignOnce();

    String? loadErr;
    List<PrizeModel> prizes = [];
    try {
      prizes = await _firebaseService.fetchShowcasePrizesOnce(
        rethrowOnError: true,
      );
    } catch (e) {
      loadErr = 'Firestore\'dan sovg\'alarni olishda xatolik: $e';
    }

    final winnersFuture = _firebaseService.fetchPublicWinnersOnce();
    final authResult = await authFuture;
    if (authResult.user != null) {
      await _firebaseService.ensureUserProfile(authResult.user!.uid);
    }

    final settings = await settingsFuture;
    final campaign = await campaignFuture;
    final publicWinners = await winnersFuture;

    final remoteList = publicWinners
        .map(
          (pw) => StoreWinnerEntry(
            id: pw.winnerId,
            winnerName: pw.maskedUsername,
            prizeId: '',
            prizeName: pw.prizeName,
            prizeCode: '',
            wonAt: pw.wonAt,
          ),
        )
        .toList();

    if (!mounted) return;
    setState(() {
      _authUser = authResult.user;
      _settings = settings;
      _campaign = campaign;
      _prizes = prizes;
      _firestoreError = loadErr;
      _remoteWinners = remoteList;
      _initializing = false;
    });
  }

  Future<void> _refreshStoreData() async {
    final settings = await _firebaseService.fetchSettingsOnce();
    final campaign = await _firebaseService.fetchActiveCampaignOnce();

    String? loadErr;
    List<PrizeModel> prizes = _prizes;
    try {
      prizes = await _firebaseService.fetchShowcasePrizesOnce(
        rethrowOnError: true,
      );
    } catch (e) {
      loadErr = 'Firestore\'dan sovg\'alarni olishda xatolik: $e';
    }

    final publicWinners = await _firebaseService.fetchPublicWinnersOnce();

    if (!mounted) return;
    setState(() {
      _settings = settings;
      _campaign = campaign;
      _prizes = prizes;
      _firestoreError = loadErr;
      _remoteWinners = publicWinners
          .map(
            (pw) => StoreWinnerEntry(
              id: pw.winnerId,
              winnerName: pw.maskedUsername,
              prizeId: '',
              prizeName: pw.prizeName,
              prizeCode: '',
              wonAt: pw.wonAt,
            ),
          )
          .toList();
    });
  }

  Future<void> _handleSpinPressed(List<PrizeModel> activeWheelPrizes) async {
    if (_isRequestingSpin) return;

    SoundService.unlock(enabled: _animationsEnabled);

    if (!_settings.isWithinCampaignWindow() ||
        (_campaign != null && !_campaign!.active)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aksiya vaqtincha yakunlandi.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    if (activeWheelPrizes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Firebase\'da faol sovg\'alar mavjud emas!'),
          backgroundColor: AppColors.warningAmber,
        ),
      );
      return;
    }

    setState(() => _isRequestingSpin = true);

    try {
      ServerSpinResult? result;

      // 1. Authoritative Cloud Function spin when deployed & user authenticated
      if (_authUser != null) {
        try {
          final requestId = _firebaseService.generateRequestId();
          result = await _firebaseService.requestServerSpin(
            requestId: requestId,
          );
        } on SpinServerException catch (e) {
          if (e.code != 'unauthenticated' &&
              e.code != 'not-found' &&
              e.code != 'failed-precondition' &&
              e.code != 'unavailable') {
            rethrow;
          }
        }
      }

      // 2. Real Firestore transaction fallback (decrements remainingQuantity directly in Firestore)
      final playerName = _playerNameController.text.trim().isNotEmpty
          ? _playerNameController.text.trim()
          : 'Do\'kon mijozi';

      result ??= await _firebaseService.performDirectFirestoreSpinTransaction(
        winnerDisplayName: playerName,
        maxSpins: _settings.maxSpins,
      );

      if (!mounted) return;

      // Spin 3D wheel to the winning prize sector
      await _wheelKey.currentState?.spinToPrize(result.prizeId);
      if (!mounted) return;

      // Refresh real Firestore quantities & winners after wheel lands
      await _refreshStoreData();
      if (!mounted) return;

      _bgController.triggerFireworkBurst(waves: 6);

      setState(() {
        _sessionWinners.insert(
          0,
          StoreWinnerEntry(
            id: result!.winnerId,
            winnerName: playerName,
            prizeId: result.prizeId,
            prizeName: result.prizeName,
            prizeCode: result.prizeCode,
            wonAt: DateTime.now(),
          ),
        );
      });

      final matchedPrize = activeWheelPrizes.cast<PrizeModel?>().firstWhere(
            (p) => p?.prizeId == result!.prizeId,
            orElse: () => null,
          );

      final action = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (_) => WinnerDialog(
          result: result!,
          prize: matchedPrize,
          animationsEnabled: _animationsEnabled,
          telegramChannelUrl: _settings.telegramLink,
        ),
      );

      if (action == 'my_wins' && _historyKey.currentContext != null) {
        await Scrollable.ensureVisible(
          _historyKey.currentContext!,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Firebase/Server xatoligi: $e'),
          backgroundColor: AppColors.errorRed,
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isRequestingSpin = false);
      }
    }
  }

  Future<void> _openAdmin() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AdminScreen(firebaseService: _firebaseService),
      ),
    );
    await _refreshStoreData();
  }

  void _openRules() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RulesScreen(settings: _settings),
      ),
    );
  }

  Future<void> _openExternalUrl(String url) async {
    final uri = Uri.tryParse(url.trim());
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isWideStoreLayout = size.width >= 840;
    final wheelSize = isWideStoreLayout
        ? min(size.width * 0.42, size.height * 0.62).clamp(360.0, 580.0)
        : (size.width - 44).clamp(260.0, 420.0);

    final activeWheelPrizes =
        _prizes.where((p) => p.active && p.remainingQuantity > 0).toList();

    final combinedWinners = <StoreWinnerEntry>[
      ..._sessionWinners,
      ..._remoteWinners.where(
        (rw) => !_sessionWinners.any((sw) => sw.id == rw.id),
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: FestiveBackground(
        animationsEnabled: _animationsEnabled,
        controller: _bgController,
        child: SafeArea(
          child: _initializing
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: AppColors.primaryOrange),
                      SizedBox(height: 14),
                      Text(
                        'MIGALAXYSHOP yuklanmoqda...',
                        style: TextStyle(
                          color: AppColors.accentGold,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                )
              : _showWelcome
                  ? WelcomeView(
                      settings: _settings,
                      strings: _strings,
                      onEnter: () {
                        SoundService.unlock(enabled: _animationsEnabled);
                        setState(() => _showWelcome = false);
                      },
                    )
                  : Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: isWideStoreLayout ? 1200 : 540,
                        ),
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              HeaderBanner(
                                storeName: _settings.storeName,
                                logoUrl: _settings.logoUrl,
                                telegramUrl: _settings.telegramLink,
                                instagramUrl: _settings.instagramLink,
                                animationsEnabled: _animationsEnabled,
                                onToggleAnimations: () {
                                  setState(() =>
                                      _animationsEnabled = !_animationsEnabled);
                                },
                                onOpenAdmin: _openAdmin,
                              ),
                              const SizedBox(height: 14),
                              if (isWideStoreLayout)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 6,
                                      child: _buildWheelStage(
                                        activeWheelPrizes: activeWheelPrizes,
                                        wheelSize: wheelSize,
                                      ),
                                    ),
                                    const SizedBox(width: 20),
                                    Expanded(
                                      flex: 5,
                                      child: _buildRightStoreColumn(
                                        combinedWinners: combinedWinners,
                                      ),
                                    ),
                                  ],
                                )
                              else ...[
                                _CampaignBannerCard(
                                  settings: _settings,
                                  campaign: _campaign,
                                ),
                                const SizedBox(height: 14),
                                _buildWheelStage(
                                  activeWheelPrizes: activeWheelPrizes,
                                  wheelSize: wheelSize,
                                ),
                                const SizedBox(height: 16),
                                _buildRightStoreColumn(
                                  combinedWinners: combinedWinners,
                                  includeBanner: false,
                                ),
                              ],
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
                    ),
        ),
      ),
    );
  }

  Widget _buildWheelStage({
    required List<PrizeModel> activeWheelPrizes,
    required double wheelSize,
  }) {
    if (_settings.maintenanceMode) {
      return _buildBannerNotice(
        icon: Icons.build_rounded,
        color: AppColors.warningAmber,
        text: 'Texnik ishlar olib borilmoqda. Tez orada qaytamiz!',
      );
    }
    if (!_settings.isWithinCampaignWindow() ||
        (_campaign != null && !_campaign!.active)) {
      return _buildBannerNotice(
        icon: Icons.event_busy_rounded,
        color: AppColors.warningAmber,
        text: 'Aksiya vaqtincha yakunlandi.',
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.accentGold.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          Center(
            child: LuckyWheel3D(
              key: _wheelKey,
              prizes: activeWheelPrizes,
              storeName: _settings.storeName,
              logoUrl: _settings.logoUrl,
              animationsEnabled: _animationsEnabled,
              isSpinning: _isRequestingSpin,
              wheelSize: wheelSize,
              onCenterTap: activeWheelPrizes.isEmpty
                  ? null
                  : () => _handleSpinPressed(activeWheelPrizes),
            ),
          ),
          if (_firestoreError != null) ...[
            const SizedBox(height: 12),
            _buildBannerNotice(
              icon: Icons.lock_outline_rounded,
              color: AppColors.warningAmber,
              text: _firestoreError!,
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _playerNameController,
            style: const TextStyle(color: AppColors.textWhite, fontSize: 14),
            decoration: InputDecoration(
              prefixIcon: const Icon(
                Icons.person_outline_rounded,
                color: AppColors.accentGold,
                size: 20,
              ),
              hintText: 'Ishtirokchi ismi (ixtiyoriy)',
              hintStyle: TextStyle(
                color: AppColors.textMuted.withValues(alpha: 0.7),
                fontSize: 13.5,
              ),
              filled: true,
              fillColor: AppColors.bgSurface,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.borderSubtle),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.borderSubtle),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.primaryOrange),
              ),
            ),
          ),
          const SizedBox(height: 12),
          GradientGlowButton(
            label: activeWheelPrizes.isEmpty
                ? 'Sovg\'alar mavjud emas'
                : _strings.spinWheelButton,
            icon: activeWheelPrizes.isEmpty
                ? Icons.inventory_2_outlined
                : Icons.casino_rounded,
            isLoading: _isRequestingSpin,
            height: 56,
            onPressed: activeWheelPrizes.isEmpty
                ? null
                : () => _handleSpinPressed(activeWheelPrizes),
          ),
        ],
      ),
    );
  }

  Widget _buildRightStoreColumn({
    required List<StoreWinnerEntry> combinedWinners,
    bool includeBanner = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (includeBanner) ...[
          _CampaignBannerCard(settings: _settings, campaign: _campaign),
          const SizedBox(height: 14),
        ],
        PrizesShowcase(
          prizes: _prizes,
          title: 'O\'yindagi sovg\'alar',
        ),
        const SizedBox(height: 14),
        Container(
          key: _historyKey,
          child: HistorySection(
            winners: combinedWinners,
            allPrizes: _prizes,
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: _openRules,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.accentGold,
            side: BorderSide(
              color: AppColors.accentGold.withValues(alpha: 0.45),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          icon: const Icon(Icons.menu_book_rounded),
          label: Text(
            _strings.rulesTitle,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _FooterSocialButton(
                label: 'Telegram',
                bgColor: const Color(0xFF0088CC),
                icon: SvgIcons.getIconByName(
                  'telegram',
                  size: 18,
                  color: Colors.white,
                ),
                onTap: () => _openExternalUrl(_settings.telegramLink),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _FooterSocialButton(
                label: 'Instagram',
                bgColor: const Color(0xFFE1306C),
                icon: SvgIcons.getIconByName(
                  'instagram',
                  size: 18,
                  color: Colors.white,
                ),
                onTap: () => _openExternalUrl(_settings.instagramLink),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBannerNotice({
    required IconData icon,
    required Color color,
    required String text,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CampaignBannerCard extends StatelessWidget {
  final SettingsModel settings;
  final CampaignModel? campaign;

  const _CampaignBannerCard({
    required this.settings,
    required this.campaign,
  });

  @override
  Widget build(BuildContext context) {
    if (settings.bannerUrl.trim().isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Image.network(
          settings.bannerUrl,
          height: 132,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2B1707), Color(0xFF191919)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.accentGold.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: AppColors.buttonGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.celebration_rounded,
              color: AppColors.bgDark,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  campaign?.title ?? 'YANGI YIL MAXSUS AKSIYASI',
                  style: const TextStyle(
                    color: AppColors.accentGold,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  campaign?.description.isNotEmpty == true
                      ? campaign!.description
                      : 'Barabanni aylantiring va MIGALAXYSHOP sovg\'alaridan birini yutib oling!',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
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

class _FooterSocialButton extends StatelessWidget {
  final String label;
  final Color bgColor;
  final Widget icon;
  final VoidCallback onTap;

  const _FooterSocialButton({
    required this.label,
    required this.bgColor,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: bgColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 13),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        elevation: 0,
      ),
      icon: icon,
      label: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
    );
  }
}
