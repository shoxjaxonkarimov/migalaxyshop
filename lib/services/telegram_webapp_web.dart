import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'telegram_context.dart';

@JS('window')
external JSObject get _window;

String _readJsString(JSObject obj, String prop) {
  final val = obj.getProperty(prop.toJS);
  if (val.isUndefinedOrNull) return '';
  return (val as JSString).toDart;
}

TelegramWebAppContext readTelegramWebAppContext() {
  try {
    final tg = _window.getProperty('Telegram'.toJS);
    if (tg.isUndefinedOrNull) return const TelegramWebAppContext();
    final webApp = (tg as JSObject).getProperty('WebApp'.toJS);
    if (webApp.isUndefinedOrNull) return const TelegramWebAppContext();

    final webAppObj = webApp as JSObject;
    final initData = _readJsString(webAppObj, 'initData');

    String telegramId = '';
    String firstName = '';
    String lastName = '';
    String username = '';
    String photoUrl = '';

    final unsafeRaw = webAppObj.getProperty('initDataUnsafe'.toJS);
    if (!unsafeRaw.isUndefinedOrNull) {
      final userRaw = (unsafeRaw as JSObject).getProperty('user'.toJS);
      if (!userRaw.isUndefinedOrNull) {
        final userObj = userRaw as JSObject;
        final idVal = userObj.getProperty('id'.toJS);
        if (!idVal.isUndefinedOrNull) {
          telegramId = (idVal as JSNumber).toDartInt.toString();
        }
        firstName = _readJsString(userObj, 'first_name');
        lastName = _readJsString(userObj, 'last_name');
        username = _readJsString(userObj, 'username');
        photoUrl = _readJsString(userObj, 'photo_url');
      }
    }

    return TelegramWebAppContext(
      initData: initData,
      telegramId: telegramId,
      firstName: firstName,
      lastName: lastName,
      username: username,
      photoUrl: photoUrl,
    );
  } catch (_) {
    return const TelegramWebAppContext();
  }
}

void notifyTelegramReady() {
  try {
    final tg = _window.getProperty('Telegram'.toJS);
    if (tg.isUndefinedOrNull) return;
    final webApp = (tg as JSObject).getProperty('WebApp'.toJS);
    if (webApp.isUndefinedOrNull) return;
    final webAppObj = webApp as JSObject;
    webAppObj.callMethod('ready'.toJS);
    webAppObj.callMethod('expand'.toJS);
  } catch (_) {}
}
