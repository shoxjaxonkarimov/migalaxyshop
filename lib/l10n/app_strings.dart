enum AppLanguage { uz, ru, en }

class AppStrings {
  final AppLanguage language;

  const AppStrings([this.language = AppLanguage.uz]);

  String get welcomeCampaignBadge => switch (language) {
        AppLanguage.uz => 'YANGI YIL MAXSUS AKSIYASI',
        AppLanguage.ru => 'НОВОГОДНЯЯ СПЕЦИАЛЬНАЯ АКЦИЯ',
        AppLanguage.en => 'NEW YEAR SPECIAL CAMPAIGN',
      };

  String get welcomeSubtitle => switch (language) {
        AppLanguage.uz =>
          'Omadingizni sinab ko\'ring va ajoyib sovg\'alarni qo\'lga kiriting!',
        AppLanguage.ru =>
          'Испытайте удачу и получите потрясающие подарки!',
        AppLanguage.en =>
          'Try your luck and win amazing gifts from MIGALAXYSHOP!',
      };

  String get tryLuckButton => switch (language) {
        AppLanguage.uz => 'OMADNI SINAB KO\'RISH',
        AppLanguage.ru => 'ИСПЫТАТЬ УДАЧУ',
        AppLanguage.en => 'TRY YOUR LUCK',
      };

  String get spinWheelButton => switch (language) {
        AppLanguage.uz => '🎁 BARABANNI AYLANTIRISH',
        AppLanguage.ru => '🎁 КРУТИТЬ КОЛЕСО',
        AppLanguage.en => '🎁 SPIN THE WHEEL',
      };

  String get rulesTitle => switch (language) {
        AppLanguage.uz => 'O\'yin qoidalari',
        AppLanguage.ru => 'Правила акции',
        AppLanguage.en => 'Campaign Rules',
      };

  String get prizesShowcaseTitle => switch (language) {
        AppLanguage.uz => 'Sovg\'alar vitrinasi',
        AppLanguage.ru => 'Витрина подарков',
        AppLanguage.en => 'Prizes Showcase',
      };
}
