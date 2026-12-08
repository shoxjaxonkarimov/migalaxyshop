class TelegramWebAppContext {
  final String initData;
  final String telegramId;
  final String firstName;
  final String lastName;
  final String username;
  final String photoUrl;

  const TelegramWebAppContext({
    this.initData = '',
    this.telegramId = '',
    this.firstName = '',
    this.lastName = '',
    this.username = '',
    this.photoUrl = '',
  });

  bool get isInsideTelegram => initData.trim().isNotEmpty;
}
