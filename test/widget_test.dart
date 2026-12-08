import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:migalaxyshop/l10n/app_strings.dart';
import 'package:migalaxyshop/models/prize_model.dart';
import 'package:migalaxyshop/models/settings_model.dart';
import 'package:migalaxyshop/screens/rules_screen.dart';
import 'package:migalaxyshop/widgets/festive_background.dart';
import 'package:migalaxyshop/widgets/gradient_glow_button.dart';
import 'package:migalaxyshop/widgets/header_banner.dart';
import 'package:migalaxyshop/widgets/history_section.dart';
import 'package:migalaxyshop/widgets/lucky_wheel_3d.dart';
import 'package:migalaxyshop/widgets/prizes_showcase.dart';
import 'package:migalaxyshop/widgets/welcome_view.dart';

void main() {
  final samplePrizes = [
    PrizeModel(
      prizeId: 'p1',
      name: 'iPhone 16 Pro Max',
      description: '256GB',
      quantity: 1,
      remainingQuantity: 1,
      probability: 0.1,
      iconName: 'iphone',
      colorIndex: 0,
    ),
    PrizeModel(
      prizeId: 'p2',
      name: 'AirPods Max',
      description: 'Pro',
      quantity: 2,
      remainingQuantity: 2,
      probability: 0.2,
      iconName: 'headphones',
      colorIndex: 1,
    ),
    PrizeModel(
      prizeId: 'p3',
      name: 'Galaxy Watch 6',
      description: 'Smart',
      quantity: 3,
      remainingQuantity: 0,
      probability: 0.3,
      iconName: 'watch',
      colorIndex: 2,
    ),
    PrizeModel(
      prizeId: 'p4',
      name: '100 000 Vaucher',
      description: 'Gift',
      quantity: 10,
      remainingQuantity: 10,
      probability: 0.4,
      iconName: 'voucher',
      colorIndex: 3,
    ),
  ];

  testWidgets('WelcomeView transitions to main wheel screen on mobile viewport',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    bool entered = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WelcomeView(
            settings: SettingsModel(),
            strings: const AppStrings(AppLanguage.uz),
            onEnter: () => entered = true,
          ),
        ),
      ),
    );

    expect(find.text('MIGALAXYSHOP'), findsOneWidget);
    expect(find.text('YANGI YIL MAXSUS AKSIYASI'), findsOneWidget);
    expect(find.text('OMADNI SINAB KO\'RISH'), findsOneWidget);

    await tester.tap(find.text('OMADNI SINAB KO\'RISH'));
    expect(entered, isTrue);
  });

  testWidgets(
      'Mobile and desktop responsive UI renders 3D wheel, prizes showcase, and winners feed without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    bool animEnabled = true;
    final wheelKey = GlobalKey<LuckyWheel3DState>();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return FestiveBackground(
                animationsEnabled: animEnabled,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      HeaderBanner(
                        animationsEnabled: animEnabled,
                        onToggleAnimations: () =>
                            setState(() => animEnabled = !animEnabled),
                        onOpenAdmin: () {},
                      ),
                      const SizedBox(height: 12),
                      LuckyWheel3D(
                        key: wheelKey,
                        prizes: samplePrizes,
                        animationsEnabled: animEnabled,
                        wheelSize: 300,
                      ),
                      const SizedBox(height: 12),
                      GradientGlowButton(
                        label: '🎁 BARABANNI AYLANTIRISH',
                        icon: Icons.casino_rounded,
                        onPressed: () {},
                      ),
                      const SizedBox(height: 12),
                      PrizesShowcase(
                        prizes: samplePrizes,
                        title: 'O\'yindagi sovg\'alar',
                      ),
                      const SizedBox(height: 12),
                      HistorySection(
                        winners: [
                          StoreWinnerEntry(
                            id: 'w1',
                            winnerName: 'Ali',
                            prizeId: 'p2',
                            prizeName: 'AirPods Max',
                            prizeCode: 'MIGALAXY-2026-XYZ123',
                            wonAt: DateTime(2026, 12, 20, 14, 30),
                          ),
                        ],
                        allPrizes: samplePrizes,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('MIGALAXYSHOP'), findsAtLeastNWidgets(1));
    expect(find.text('🎁 BARABANNI AYLANTIRISH'), findsOneWidget);
    expect(find.text('Tugagan'), findsOneWidget);
    expect(find.text('G\'oliblar'), findsOneWidget);
    expect(find.text('Ali — AirPods Max'), findsOneWidget);

    await tester.ensureVisible(find.byTooltip('Harakatlarni o\'chirish'));
    await tester.tap(find.byTooltip('Harakatlarni o\'chirish'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byTooltip('Harakatlarni yoqish'), findsOneWidget);
  });

  testWidgets('Large store monitor viewport scales 3D wheel cleanly without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: LuckyWheel3D(
              prizes: samplePrizes,
              wheelSize: 520,
            ),
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('MIGALAXYSHOP'), findsOneWidget);
  });

  testWidgets('Empty Firestore prizes leaves wheel and showcase empty cleanly',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                LuckyWheel3D(prizes: [], wheelSize: 300),
                PrizesShowcase(prizes: [], title: 'O\'yindagi sovg\'alar'),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('0 ta sovg\'a'), findsOneWidget);
  });

  testWidgets('RulesScreen displays all required campaign rule sections',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RulesScreen(
          settings: SettingsModel(termsText: 'Do\'kon maxsus qoidasi'),
        ),
      ),
    );
    expect(find.text('O\'yin qoidalari'), findsOneWidget);
    expect(find.text('Do\'kon shartlari'), findsOneWidget);
    expect(find.text('1. Kimlar qatnasha oladi?'), findsOneWidget);
  });
}
