import 'package:cloud_functions/cloud_functions.dart';
import 'package:url_launcher/url_launcher.dart';

class SubscriptionVerificationResult {
  final bool telegramSubscribed;
  final String instagramStatus;
  final String instagramVerificationMode;
  final bool subscriptionStatus;
  final String detail;

  SubscriptionVerificationResult({
    required this.telegramSubscribed,
    required this.instagramStatus,
    this.instagramVerificationMode = 'manual',
    required this.subscriptionStatus,
    this.detail = '',
  });
}

class SubscriptionService {
  final FirebaseFunctions _functions =
      FirebaseFunctions.instanceFor(region: 'us-central1');

  bool telegramOpened = false;
  bool instagramOpened = false;
  bool instagramManualConfirmed = false;

  Future<bool> launchSocialUrl(String url, {required bool isTelegram}) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null) return false;

    if (isTelegram) {
      telegramOpened = true;
    } else {
      instagramOpened = true;
    }

    if (await canLaunchUrl(uri)) {
      return launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    return false;
  }

  /// Calls the Cloud Function `verifySubscriptions`:
  /// - Telegram is verified server-side via Bot API `getChatMember`.
  /// - Instagram uses honest manual/admin-review confirmation (no fake API claim).
  Future<SubscriptionVerificationResult> verifyOnServer({
    String? telegramId,
  }) async {
    try {
      final callable = _functions.httpsCallable(
        'verifySubscriptions',
        options: HttpsCallableOptions(timeout: const Duration(seconds: 20)),
      );
      final response = await callable.call<Map<String, dynamic>>({
        if (telegramId != null && telegramId.trim().isNotEmpty)
          'telegramId': telegramId.trim(),
        'instagramClicked': instagramOpened,
        'instagramManualConfirmed': instagramManualConfirmed,
      });

      final data = Map<String, dynamic>.from(response.data);
      return SubscriptionVerificationResult(
        telegramSubscribed: data['telegramSubscribed'] == true,
        instagramStatus: (data['instagramStatus'] ?? 'pending').toString(),
        instagramVerificationMode:
            (data['instagramVerificationMode'] ?? 'manual').toString(),
        subscriptionStatus: data['subscriptionStatus'] == true,
        detail: (data['detail'] ?? '').toString(),
      );
    } on FirebaseFunctionsException catch (e) {
      throw Exception(
        (e.message ?? '').isNotEmpty
            ? e.message!
            : 'Obuna tekshiruvida server xatoligi (${e.code}).',
      );
    } catch (e) {
      throw Exception('Internet yoki server xatoligi: $e');
    }
  }
}
