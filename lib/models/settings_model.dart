import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/date_parser.dart';

class SettingsModel {
  final String storeName;
  final String logoUrl;
  final String bannerUrl;
  final String decorUrl;
  final String telegramLink;
  final String instagramLink;
  final String telegramChannelUsername;
  final int maxSpins;
  final bool campaignActive;
  final DateTime? campaignStart;
  final DateTime? campaignEnd;
  final bool maintenanceMode;
  final String instagramVerificationMode;
  final String termsText;

  SettingsModel({
    this.storeName = 'MIGALAXYSHOP',
    this.logoUrl = '',
    this.bannerUrl = '',
    this.decorUrl = '',
    this.telegramLink = 'https://t.me/migalaxyshop_uz',
    this.instagramLink =
        'https://www.instagram.com/migalaxyshop.uz?dmpr=Mno0bmtubnV0eThp',
    this.telegramChannelUsername = '@migalaxyshop_uz',
    this.maxSpins = 1,
    this.campaignActive = true,
    this.campaignStart,
    this.campaignEnd,
    this.maintenanceMode = false,
    this.instagramVerificationMode = 'manual',
    this.termsText = '',
  });

  bool isWithinCampaignWindow([DateTime? now]) {
    final current = now ?? DateTime.now();
    if (!campaignActive || maintenanceMode) return false;
    if (campaignStart != null && current.isBefore(campaignStart!)) return false;
    if (campaignEnd != null && current.isAfter(campaignEnd!)) return false;
    return true;
  }

  factory SettingsModel.fromMap(Map<String, dynamic> map) {
    return SettingsModel(
      storeName: (map['storeName'] ?? 'MIGALAXYSHOP').toString(),
      logoUrl: (map['logoUrl'] ?? '').toString(),
      bannerUrl: (map['bannerUrl'] ?? '').toString(),
      decorUrl: (map['decorUrl'] ?? '').toString(),
      telegramLink:
          (map['telegramLink'] ?? 'https://t.me/migalaxyshop_uz').toString(),
      instagramLink: (map['instagramLink'] ??
              'https://www.instagram.com/migalaxyshop.uz?dmpr=Mno0bmtubnV0eThp')
          .toString(),
      telegramChannelUsername:
          (map['telegramChannelUsername'] ?? '@migalaxyshop_uz').toString(),
      maxSpins: (map['maxSpins'] as num?)?.toInt() ?? 1,
      campaignActive: map['campaignActive'] != false,
      campaignStart: parseFirestoreDate(map['campaignStart']),
      campaignEnd: parseFirestoreDate(map['campaignEnd']),
      maintenanceMode: map['maintenanceMode'] == true,
      instagramVerificationMode:
          (map['instagramVerificationMode'] ?? 'manual').toString(),
      termsText: (map['termsText'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'storeName': storeName,
      'logoUrl': logoUrl,
      'bannerUrl': bannerUrl,
      'decorUrl': decorUrl,
      'telegramLink': telegramLink,
      'instagramLink': instagramLink,
      'telegramChannelUsername': telegramChannelUsername,
      'maxSpins': maxSpins,
      'campaignActive': campaignActive,
      'campaignStart':
          campaignStart != null ? Timestamp.fromDate(campaignStart!) : null,
      'campaignEnd':
          campaignEnd != null ? Timestamp.fromDate(campaignEnd!) : null,
      'maintenanceMode': maintenanceMode,
      'instagramVerificationMode': instagramVerificationMode,
      'termsText': termsText,
    };
  }

  SettingsModel copyWith({
    String? storeName,
    String? logoUrl,
    String? bannerUrl,
    String? decorUrl,
    String? telegramLink,
    String? instagramLink,
    String? telegramChannelUsername,
    int? maxSpins,
    bool? campaignActive,
    DateTime? campaignStart,
    DateTime? campaignEnd,
    bool? maintenanceMode,
    String? instagramVerificationMode,
    String? termsText,
  }) {
    return SettingsModel(
      storeName: storeName ?? this.storeName,
      logoUrl: logoUrl ?? this.logoUrl,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      decorUrl: decorUrl ?? this.decorUrl,
      telegramLink: telegramLink ?? this.telegramLink,
      instagramLink: instagramLink ?? this.instagramLink,
      telegramChannelUsername:
          telegramChannelUsername ?? this.telegramChannelUsername,
      maxSpins: maxSpins ?? this.maxSpins,
      campaignActive: campaignActive ?? this.campaignActive,
      campaignStart: campaignStart ?? this.campaignStart,
      campaignEnd: campaignEnd ?? this.campaignEnd,
      maintenanceMode: maintenanceMode ?? this.maintenanceMode,
      instagramVerificationMode:
          instagramVerificationMode ?? this.instagramVerificationMode,
      termsText: termsText ?? this.termsText,
    );
  }
}
