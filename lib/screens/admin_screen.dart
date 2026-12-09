import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/admin_model.dart';
import '../models/prize_model.dart';
import '../models/settings_model.dart';
import '../models/winner_model.dart';
import '../services/firebase_service.dart';
import '../services/storage_service.dart';
import '../utils/app_colors.dart';
import '../widgets/gradient_glow_button.dart';

class AdminScreen extends StatefulWidget {
  final FirebaseService firebaseService;

  const AdminScreen({super.key, required this.firebaseService});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen>
    with SingleTickerProviderStateMixin {
  final StorageService _storageService = StorageService();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  late final TabController _tabController;
  AdminModel? _admin;
  bool _checkingAuth = true;
  bool _signingIn = false;
  String? _authError;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _checkCurrentAdmin();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _checkCurrentAdmin() async {
    setState(() => _checkingAuth = true);
    final user = widget.firebaseService.auth.currentUser;
    if (user != null) {
      final admin = await widget.firebaseService.checkAdminStatus(user.uid);
      if (mounted) {
        setState(() {
          _admin = admin;
          _checkingAuth = false;
        });
      }
    } else {
      if (mounted) setState(() => _checkingAuth = false);
    }
  }

  Future<void> _handleSignIn() async {
    if (_signingIn) return;
    setState(() {
      _signingIn = true;
      _authError = null;
    });
    try {
      final admin = await widget.firebaseService.signInAdmin(
        _emailController.text,
        _passwordController.text,
      );
      if (mounted) {
        setState(() {
          _admin = admin;
          _signingIn = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _authError = e.toString();
          _signingIn = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUid = widget.firebaseService.auth.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: AppColors.bgCard,
        foregroundColor: AppColors.textWhite,
        title: const Text(
          'MIGALAXYSHOP Admin',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          if (_admin != null)
            IconButton(
              tooltip: 'Chiqish',
              onPressed: () async {
                await widget.firebaseService.auth.signOut();
                if (mounted) setState(() => _admin = null);
              },
              icon: const Icon(Icons.logout_rounded, color: AppColors.accentGold),
            ),
        ],
        bottom: _admin != null
            ? TabBar(
                controller: _tabController,
                indicatorColor: AppColors.primaryOrange,
                labelColor: AppColors.accentGold,
                unselectedLabelColor: AppColors.textMuted,
                tabs: const [
                  Tab(
                    icon: Icon(Icons.card_giftcard_rounded),
                    text: 'Baraban / Sovrunlar',
                  ),
                  Tab(icon: Icon(Icons.tune_rounded), text: 'Sozlamalar'),
                  Tab(icon: Icon(Icons.emoji_events_rounded), text: 'G\'oliblar'),
                ],
              )
            : null,
      ),
      body: _checkingAuth
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primaryOrange),
            )
          : _admin == null
              ? _buildLoginView(currentUid)
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _PrizesTab(
                      firebaseService: widget.firebaseService,
                      storageService: _storageService,
                    ),
                    _SettingsTab(
                      firebaseService: widget.firebaseService,
                      storageService: _storageService,
                    ),
                    _WinnersTab(firebaseService: widget.firebaseService),
                  ],
                ),
    );
  }

  Widget _buildLoginView(String currentUid) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.accentGold.withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.admin_panel_settings_rounded,
                  size: 48,
                  color: AppColors.primaryOrange,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Admin panelga kirish',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textWhite,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Faqat Firestore `admins/{uid}` kolleksiyasida tasdiqlangan adminlar kira oladi.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
                if (currentUid.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  SelectableText(
                    'Joriy UID: $currentUid',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.accentGold,
                      fontSize: 11,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: AppColors.textWhite),
                  decoration: _inputDeco('Admin Email'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  style: const TextStyle(color: AppColors.textWhite),
                  decoration: _inputDeco('Parol'),
                ),
                if (_authError != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _authError!,
                    style: const TextStyle(
                      color: AppColors.errorRed,
                      fontSize: 12.5,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                GradientGlowButton(
                  label: 'Kirish',
                  icon: Icons.login_rounded,
                  isLoading: _signingIn,
                  onPressed: _handleSignIn,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

InputDecoration _inputDeco(String label) {
  return InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: AppColors.textMuted),
    filled: true,
    fillColor: AppColors.bgSurface,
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
  );
}

class _PrizesTab extends StatefulWidget {
  final FirebaseService firebaseService;
  final StorageService storageService;

  const _PrizesTab({
    required this.firebaseService,
    required this.storageService,
  });

  @override
  State<_PrizesTab> createState() => _PrizesTabState();
}

class _PrizesTabState extends State<_PrizesTab> {
  late final Stream<List<PrizeModel>> _prizesStream;

  @override
  void initState() {
    super.initState();
    _prizesStream = widget.firebaseService.streamAllPrizes();
  }

  FirebaseService get firebaseService => widget.firebaseService;
  StorageService get storageService => widget.storageService;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<PrizeModel>>(
      stream: _prizesStream,
      builder: (context, snapshot) {
        final prizes = snapshot.data ?? [];

        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: AppColors.primaryOrange,
            foregroundColor: AppColors.bgDark,
            onPressed: () => _openPrizeDialog(context, null),
            icon: const Icon(Icons.add_rounded),
            label: const Text(
              'Yangi sovg\'a',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            children: [
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.accentGold.withValues(alpha: 0.35),
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Firestore: sovrunlar',
                      style: TextStyle(
                        color: AppColors.accentGold,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Shu yerdan qo\'shilgan / tahrirlangan sovg\'alar baraban va vitrinada ko\'rinadi.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (prizes.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Hozircha sovrunlar kolleksiyasi bo\'sh.',
                        style: TextStyle(
                          color: AppColors.textWhite,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      GradientGlowButton(
                        label: 'Namuna sovg\'alar va rasmlarni Firebase\'ga yuklash',
                        icon: Icons.cloud_upload_rounded,
                        onPressed: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          try {
                            final count = await firebaseService
                                .seedStarterPrizesWithStorageImages();
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                    '$count ta sovg\'a `sovrunlar` kolleksiyasiga yuklandi!'),
                                backgroundColor: AppColors.successGreen,
                              ),
                            );
                          } catch (e) {
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text('Xatolik: $e'),
                                backgroundColor: AppColors.errorRed,
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ...prizes.map(
                (p) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: p.active
                          ? AppColors.accentGold.withValues(alpha: 0.4)
                          : AppColors.borderSubtle,
                    ),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: 56,
                          height: 56,
                          color: AppColors.bgSurface,
                          alignment: Alignment.center,
                          child: p.emoji.trim().isNotEmpty
                              ? Text(
                                  p.emoji.trim(),
                                  style: const TextStyle(fontSize: 28),
                                )
                              : p.imageUrl.isNotEmpty
                                  ? Image.network(p.imageUrl, fit: BoxFit.cover)
                                  : const Icon(
                                      Icons.card_giftcard_rounded,
                                      color: AppColors.accentGold,
                                    ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.name,
                              style: const TextStyle(
                                color: AppColors.textWhite,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Qoldi: ${p.remainingQuantity}/${p.quantity} • Ehtimollik: ${p.probability}',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: p.active,
                        activeThumbColor: AppColors.primaryOrange,
                        onChanged: (val) {
                          firebaseService.savePrize(p.copyWith(active: val));
                        },
                      ),
                      IconButton(
                        onPressed: () => _openPrizeDialog(context, p),
                        icon: const Icon(
                          Icons.edit_rounded,
                          color: AppColors.accentGold,
                        ),
                      ),
                      IconButton(
                        onPressed: () => firebaseService.deletePrize(p),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.errorRed,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openPrizeDialog(BuildContext context, PrizeModel? existing) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final emojiCtrl = TextEditingController(text: existing?.emoji ?? '');
    final qtyCtrl =
        TextEditingController(text: (existing?.quantity ?? 10).toString());
    final remCtrl = TextEditingController(
        text: (existing?.remainingQuantity ?? existing?.quantity ?? 10)
            .toString());
    final probCtrl =
        TextEditingController(text: (existing?.probability ?? 0.2).toString());
    String imageUrl = existing?.imageUrl ?? '';
    String iconName = existing?.iconName ?? 'gift';
    bool saving = false;
    bool uploading = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.bgCard,
          title: Text(
            existing == null
                ? 'Yangi sovrun (`sovrunlar`)'
                : 'Sovrunni tahrirlash',
            style: const TextStyle(color: AppColors.textWhite),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  style: const TextStyle(color: AppColors.textWhite),
                  decoration: _inputDeco('Nomi (nomi / name)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  style: const TextStyle(color: AppColors.textWhite),
                  decoration: _inputDeco('Tavsif'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: emojiCtrl,
                  style: const TextStyle(color: AppColors.textWhite, fontSize: 22),
                  decoration: _inputDeco('Emoji / stiker (masalan: 📱)'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: qtyCtrl,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: AppColors.textWhite),
                        decoration: _inputDeco('Jami soni (miqdor)'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: remCtrl,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: AppColors.textWhite),
                        decoration: _inputDeco('Qolgani (qolgan)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: probCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(color: AppColors.textWhite),
                  decoration: _inputDeco('Ehtimollik / ehtimol (masalan: 0.25)'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: iconName,
                  dropdownColor: AppColors.bgSurface,
                  style: const TextStyle(color: AppColors.textWhite),
                  decoration: _inputDeco('Ikonka (rasm bo\'lmasa)'),
                  items: const [
                    DropdownMenuItem(value: 'gift', child: Text('Sovg\'a')),
                    DropdownMenuItem(value: 'iphone', child: Text('Smartfon')),
                    DropdownMenuItem(
                        value: 'headphones', child: Text('Naushnik')),
                    DropdownMenuItem(value: 'watch', child: Text('Soat')),
                    DropdownMenuItem(value: 'speaker', child: Text('Karnay')),
                    DropdownMenuItem(value: 'voucher', child: Text('Vaucher')),
                  ],
                  onChanged: (v) {
                    if (v != null) setDialogState(() => iconName = v);
                  },
                ),
                const SizedBox(height: 12),
                if (imageUrl.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(imageUrl, height: 100, fit: BoxFit.cover),
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: uploading
                            ? null
                            : () async {
                                final picked = await storageService.pickImage();
                                if (picked == null) return;
                                setDialogState(() => uploading = true);
                                try {
                                  final url =
                                      await storageService.uploadOrReplaceImage(
                                    category: StorageAssetCategory.prize,
                                    file: picked,
                                    itemId: existing?.prizeId ??
                                        'new_${DateTime.now().millisecondsSinceEpoch}',
                                    previousUrl: imageUrl,
                                  );
                                  setDialogState(() {
                                    imageUrl = url;
                                    uploading = false;
                                  });
                                } catch (e) {
                                  setDialogState(() => uploading = false);
                                }
                              },
                        icon: const Icon(Icons.upload_rounded,
                            color: AppColors.accentGold),
                        label: Text(
                          uploading
                              ? 'Yuklanmoqda...'
                              : (imageUrl.isEmpty
                                  ? 'Rasm yuklash'
                                  : 'Almashtirish'),
                          style: const TextStyle(color: AppColors.accentGold),
                        ),
                      ),
                    ),
                    if (imageUrl.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: 'Rasmni o\'chirish',
                        onPressed: () async {
                          await storageService.deleteImageByUrl(imageUrl);
                          setDialogState(() => imageUrl = '');
                        },
                        icon: const Icon(Icons.delete_rounded,
                            color: AppColors.errorRed),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Bekor qilish',
                  style: TextStyle(color: AppColors.textMuted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryOrange,
                foregroundColor: AppColors.bgDark,
              ),
              onPressed: saving
                  ? null
                  : () async {
                      setDialogState(() => saving = true);
                      final qty = int.tryParse(qtyCtrl.text.trim()) ?? 0;
                      final rem = int.tryParse(remCtrl.text.trim()) ?? qty;
                      final prob = double.tryParse(probCtrl.text.trim()) ?? 0.1;

                      final model = PrizeModel(
                        prizeId: existing?.prizeId ?? '',
                        name: nameCtrl.text.trim(),
                        description: descCtrl.text.trim(),
                        imageUrl: imageUrl,
                        emoji: emojiCtrl.text.trim(),
                        quantity: qty,
                        remainingQuantity: rem,
                        probability: prob,
                        active: existing?.active ?? true,
                        iconName: iconName,
                        colorIndex: existing?.colorIndex ?? 0,
                        createdAt: existing?.createdAt,
                      );
                      await firebaseService.savePrize(
                        model,
                        isNew: existing == null,
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
              child: const Text('Saqlash',
                  style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsTab extends StatefulWidget {
  final FirebaseService firebaseService;
  final StorageService storageService;

  const _SettingsTab({
    required this.firebaseService,
    required this.storageService,
  });

  @override
  State<_SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<_SettingsTab> {
  final _storeCtrl = TextEditingController();
  final _tgLinkCtrl = TextEditingController();
  final _tgChannelCtrl = TextEditingController();
  final _igLinkCtrl = TextEditingController();
  final _maxSpinsCtrl = TextEditingController();
  final _termsCtrl = TextEditingController();

  bool _loaded = false;
  bool _campaignActive = true;
  bool _maintenanceMode = false;
  String _igMode = 'manual';
  String _logoUrl = '';
  String _bannerUrl = '';
  String _decorUrl = '';
  bool _saving = false;
  late final Stream<SettingsModel> _settingsStream;

  @override
  void initState() {
    super.initState();
    _settingsStream = widget.firebaseService.streamSettings();
  }

  @override
  void dispose() {
    _storeCtrl.dispose();
    _tgLinkCtrl.dispose();
    _tgChannelCtrl.dispose();
    _igLinkCtrl.dispose();
    _maxSpinsCtrl.dispose();
    _termsCtrl.dispose();
    super.dispose();
  }

  void _syncFromSettings(SettingsModel s) {
    if (_loaded) return;
    _loaded = true;
    _storeCtrl.text = s.storeName;
    _tgLinkCtrl.text = s.telegramLink;
    _tgChannelCtrl.text = s.telegramChannelUsername;
    _igLinkCtrl.text = s.instagramLink;
    _maxSpinsCtrl.text = s.maxSpins.toString();
    _termsCtrl.text = s.termsText;
    _campaignActive = s.campaignActive;
    _maintenanceMode = s.maintenanceMode;
    _igMode = s.instagramVerificationMode;
    _logoUrl = s.logoUrl;
    _bannerUrl = s.bannerUrl;
    _decorUrl = s.decorUrl;
  }

  Future<void> _uploadAsset(
    StorageAssetCategory cat,
    String currentUrl,
    void Function(String newUrl) onDone,
  ) async {
    final file = await widget.storageService.pickImage();
    if (file == null) return;
    final url = await widget.storageService.uploadOrReplaceImage(
      category: cat,
      file: file,
      previousUrl: currentUrl,
    );
    setState(() => onDone(url));
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<SettingsModel>(
      stream: _settingsStream,
      builder: (context, snapshot) {
        final s = snapshot.data ?? SettingsModel();
        _syncFromSettings(s);

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _storeCtrl,
              style: const TextStyle(color: AppColors.textWhite),
              decoration: _inputDeco('Do\'kon nomi'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _tgLinkCtrl,
              style: const TextStyle(color: AppColors.textWhite),
              decoration: _inputDeco('Telegram havolasi'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _tgChannelCtrl,
              style: const TextStyle(color: AppColors.textWhite),
              decoration: _inputDeco('Telegram kanal username (@...)'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _igLinkCtrl,
              style: const TextStyle(color: AppColors.textWhite),
              decoration: _inputDeco('Instagram havolasi'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _maxSpinsCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: AppColors.textWhite),
              decoration: _inputDeco('Maksimal aylanish limiti (maxSpins)'),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _igMode,
              dropdownColor: AppColors.bgSurface,
              style: const TextStyle(color: AppColors.textWhite),
              decoration: _inputDeco('Instagram tekshirish rejimi'),
              items: const [
                DropdownMenuItem(
                  value: 'manual',
                  child: Text('Qo\'lda tasdiqlash (foydalanuvchi belgilaydi)'),
                ),
                DropdownMenuItem(
                  value: 'admin_review',
                  child: Text('Admin tekshiruvi rejimi'),
                ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _igMode = v);
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _termsCtrl,
              maxLines: 3,
              style: const TextStyle(color: AppColors.textWhite),
              decoration: _inputDeco('Qo\'shimcha aksiya qoidalari (termsText)'),
            ),
            const SizedBox(height: 10),
            SwitchListTile(
              title: const Text('Aksiya faol (campaignActive)',
                  style: TextStyle(color: AppColors.textWhite)),
              value: _campaignActive,
              activeThumbColor: AppColors.primaryOrange,
              onChanged: (v) => setState(() => _campaignActive = v),
            ),
            SwitchListTile(
              title: const Text('Texnik rejim (maintenanceMode)',
                  style: TextStyle(color: AppColors.textWhite)),
              value: _maintenanceMode,
              activeThumbColor: AppColors.errorRed,
              onChanged: (v) => setState(() => _maintenanceMode = v),
            ),
            const Divider(color: AppColors.borderSubtle, height: 28),
            const Text(
              'Firebase Storage rasmlari',
              style: TextStyle(
                color: AppColors.accentGold,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            _StorageAssetTile(
              title: 'Do\'kon logotipi (logoUrl)',
              url: _logoUrl,
              onUpload: () => _uploadAsset(
                StorageAssetCategory.logo,
                _logoUrl,
                (u) => _logoUrl = u,
              ),
              onDelete: () async {
                await widget.storageService.deleteImageByUrl(_logoUrl);
                setState(() => _logoUrl = '');
              },
            ),
            _StorageAssetTile(
              title: 'Aksiya banneri (bannerUrl)',
              url: _bannerUrl,
              onUpload: () => _uploadAsset(
                StorageAssetCategory.banner,
                _bannerUrl,
                (u) => _bannerUrl = u,
              ),
              onDelete: () async {
                await widget.storageService.deleteImageByUrl(_bannerUrl);
                setState(() => _bannerUrl = '');
              },
            ),
            _StorageAssetTile(
              title: 'Yangi yil dekor rasmi (decorUrl)',
              url: _decorUrl,
              onUpload: () => _uploadAsset(
                StorageAssetCategory.decoration,
                _decorUrl,
                (u) => _decorUrl = u,
              ),
              onDelete: () async {
                await widget.storageService.deleteImageByUrl(_decorUrl);
                setState(() => _decorUrl = '');
              },
            ),
            const SizedBox(height: 18),
            GradientGlowButton(
              label: 'Sozlamalarni saqlash',
              icon: Icons.save_rounded,
              isLoading: _saving,
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                setState(() => _saving = true);
                final updated = s.copyWith(
                  storeName: _storeCtrl.text.trim(),
                  telegramLink: _tgLinkCtrl.text.trim(),
                  telegramChannelUsername: _tgChannelCtrl.text.trim(),
                  instagramLink: _igLinkCtrl.text.trim(),
                  maxSpins: int.tryParse(_maxSpinsCtrl.text.trim()) ?? 1,
                  campaignActive: _campaignActive,
                  maintenanceMode: _maintenanceMode,
                  instagramVerificationMode: _igMode,
                  termsText: _termsCtrl.text.trim(),
                  logoUrl: _logoUrl,
                  bannerUrl: _bannerUrl,
                  decorUrl: _decorUrl,
                );
                await widget.firebaseService.updateSettings(updated);
                if (mounted) {
                  setState(() => _saving = false);
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Sozlamalar Firestore\'ga saqlandi!'),
                      backgroundColor: AppColors.successGreen,
                    ),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }
}

class _StorageAssetTile extends StatelessWidget {
  final String title;
  final String url;
  final VoidCallback onUpload;
  final VoidCallback onDelete;

  const _StorageAssetTile({
    required this.title,
    required this.url,
    required this.onUpload,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 48,
              height: 48,
              color: AppColors.bgSurface,
              child: url.isNotEmpty
                  ? Image.network(url, fit: BoxFit.cover)
                  : const Icon(Icons.image_outlined, color: AppColors.textMuted),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.textWhite,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          TextButton(
            onPressed: onUpload,
            child: Text(
              url.isEmpty ? 'Yuklash' : 'Almashtirish',
              style: const TextStyle(color: AppColors.accentGold),
            ),
          ),
          if (url.isNotEmpty)
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline, color: AppColors.errorRed),
            ),
        ],
      ),
    );
  }
}

class _WinnersTab extends StatefulWidget {
  final FirebaseService firebaseService;

  const _WinnersTab({required this.firebaseService});

  @override
  State<_WinnersTab> createState() => _WinnersTabState();
}

class _WinnersTabState extends State<_WinnersTab> {
  late final Stream<List<WinnerModel>> _winnersStream;

  @override
  void initState() {
    super.initState();
    _winnersStream = widget.firebaseService.streamAdminWinners();
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('dd.MM.yyyy HH:mm');
    return StreamBuilder<List<WinnerModel>>(
      stream: _winnersStream,
      builder: (context, snapshot) {
        final winners = snapshot.data ?? [];
        if (winners.isEmpty) {
          return const Center(
            child: Text(
              'Hozircha g\'oliblar yo\'q',
              style: TextStyle(color: AppColors.textMuted),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: winners.length,
          itemBuilder: (context, i) {
            final w = winners[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: w.claimed
                      ? AppColors.successGreen.withValues(alpha: 0.4)
                      : AppColors.accentGold.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${w.username} • ${w.prizeName}',
                          style: const TextStyle(
                            color: AppColors.textWhite,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Kod: ${w.prizeCode} • ${df.format(w.wonAt)}',
                          style: const TextStyle(
                            color: AppColors.accentGold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Switch(
                        value: w.claimed,
                        activeThumbColor: AppColors.successGreen,
                        onChanged: (val) => widget.firebaseService
                            .markWinnerClaimed(w.winnerId, val),
                      ),
                      Text(
                        w.claimed ? 'Topshirildi' : 'Kutilmoqda',
                        style: TextStyle(
                          color: w.claimed
                              ? AppColors.successGreen
                              : AppColors.textMuted,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
