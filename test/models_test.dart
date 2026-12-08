import 'package:flutter_test/flutter_test.dart';
import 'package:migalaxyshop/l10n/app_strings.dart';
import 'package:migalaxyshop/models/admin_model.dart';
import 'package:migalaxyshop/models/campaign_model.dart';
import 'package:migalaxyshop/models/prize_model.dart';
import 'package:migalaxyshop/models/settings_model.dart';
import 'package:migalaxyshop/models/spin_model.dart';
import 'package:migalaxyshop/models/subscription_model.dart';
import 'package:migalaxyshop/models/user_model.dart';
import 'package:migalaxyshop/models/winner_model.dart';
import 'package:migalaxyshop/utils/code_generator.dart';

void main() {
  group('Firestore data models', () {
    test('UserModel parses and checks spin limit & block status', () {
      final user = UserModel.fromMap({
        'uid': 'tg_1001',
        'telegramId': '1001',
        'firstName': 'Ali',
        'lastName': 'Valiyev',
        'username': 'ali_uz',
        'photoUrl': 'https://t.me/i/userpic/320/ali.jpg',
        'subscriptionStatus': true,
        'spinsUsed': 0,
        'isBlocked': false,
      }, 'tg_1001');

      expect(user.displayName, 'Ali Valiyev');
      expect(user.canSpinWithMax(1), isTrue);
      expect(user.copyWith(spinsUsed: 1).canSpinWithMax(1), isFalse);
      expect(user.copyWith(isBlocked: true).canSpinWithMax(2), isFalse);
      expect(user.copyWith(subscriptionStatus: false).canSpinWithMax(2), isFalse);
    });

    test('PrizeModel tracks stock, displayOrder and serializes all required fields', () {
      final prize = PrizeModel.fromMap({
        'prizeId': 'p1',
        'name': 'iPhone 16 Pro Max',
        'description': '256GB',
        'imageUrl': 'https://example.com/iphone.png',
        'quantity': 5,
        'remainingQuantity': 2,
        'probability': 0.15,
        'displayOrder': 1,
        'active': true,
      }, 'p1');

      expect(prize.hasStock, isTrue);
      expect(prize.remainingQuantity, 2);
      expect(prize.displayOrder, 1);
      final map = prize.toMap();
      expect(map.containsKey('remainingQuantity'), isTrue);
      expect(map.containsKey('displayOrder'), isTrue);
      expect(map.containsKey('updatedAt'), isTrue);
      expect(map['prizeId'], 'p1');
    });

    test('SpinModel, WinnerModel & CampaignModel serialize and parse safely', () {
      final spin = SpinModel.fromMap({
        'spinId': 's1',
        'userId': 'u1',
        'prizeId': 'p1',
        'prizeName': 'AirPods Max',
        'prizeCode': 'MIGALAXY-2026-ABC123',
        'status': 'confirmed',
        'campaignId': 'new_year_2026',
      }, 's1');
      expect(spin.prizeCode, 'MIGALAXY-2026-ABC123');
      expect(spin.statusLabel, 'Tasdiqlangan');

      final winner = WinnerModel.fromMap({
        'winnerId': 'w1',
        'userId': 'u1',
        'username': '@ali_uz',
        'prizeId': 'p1',
        'prizeName': 'AirPods Max',
        'prizeCode': 'MIGALAXY-2026-ABC123',
        'claimed': false,
        'status': 'new',
      }, 'w1');
      expect(winner.claimed, isFalse);
      expect(winner.status, 'new');

      final campaign = CampaignModel.fromMap({
        'campaignId': 'c1',
        'title': 'Yangi Yil 2026',
        'active': true,
        'maxSpinsPerUser': 2,
      }, 'c1');
      expect(campaign.maxSpinsPerUser, 2);
    });

    test('SettingsModel campaign window, maintenance mode & termsText', () {
      final now = DateTime(2026, 12, 25);
      final activeSettings = SettingsModel(
        campaignActive: true,
        maintenanceMode: false,
        campaignStart: DateTime(2026, 12, 20),
        campaignEnd: DateTime(2026, 12, 31),
        instagramVerificationMode: 'manual',
        termsText: 'Maxsus shartlar',
      );
      expect(activeSettings.isWithinCampaignWindow(now), isTrue);
      expect(
        activeSettings.copyWith(maintenanceMode: true).isWithinCampaignWindow(now),
        isFalse,
      );
      expect(
        activeSettings.copyWith(campaignActive: false).isWithinCampaignWindow(now),
        isFalse,
      );
    });

    test('SubscriptionModel, AdminModel & AppStrings multi-language', () {
      final sub = SubscriptionModel.fromMap({
        'userId': 'u1',
        'telegramSubscribed': true,
        'instagramStatus': 'verified',
      }, 'u1');
      expect(sub.isFullyVerified, isTrue);

      final admin = AdminModel.fromMap({
        'uid': 'a1',
        'role': 'admin',
        'active': true,
      }, 'a1');
      expect(admin.isValidAdmin, isTrue);

      expect(const AppStrings(AppLanguage.uz).tryLuckButton, 'OMADNI SINAB KO\'RISH');
      expect(const AppStrings(AppLanguage.en).tryLuckButton, 'TRY YOUR LUCK');
    });

    test('CodeGenerator generates MIGALAXY-2026-XXXXXX format', () {
      final code = CodeGenerator.generatePrizeCode();
      expect(RegExp(r'^MIGALAXY-2026-[A-Z2-9]{6}$').hasMatch(code), isTrue);
    });
  });
}
