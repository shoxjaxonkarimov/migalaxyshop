import 'telegram_context.dart';
import 'telegram_webapp_stub.dart'
    if (dart.library.js_interop) 'telegram_webapp_web.dart' as impl;

class TelegramWebAppBridge {
  static TelegramWebAppContext getContext() => impl.readTelegramWebAppContext();
  static void ready() => impl.notifyTelegramReady();
}
