import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/date_parser.dart';

class CampaignModel {
  final String campaignId;
  final String title;
  final String description;
  final DateTime? startAt;
  final DateTime? endAt;
  final bool active;
  final int maxSpinsPerUser;

  CampaignModel({
    required this.campaignId,
    this.title = 'Yangi Yil Maxsus Aksiyasi',
    this.description = '',
    this.startAt,
    this.endAt,
    this.active = true,
    this.maxSpinsPerUser = 1,
  });

  factory CampaignModel.fromMap(Map<String, dynamic> map, String docId) {
    return CampaignModel(
      campaignId: (map['campaignId'] as String?)?.isNotEmpty == true
          ? map['campaignId'] as String
          : docId,
      title: (map['title'] ?? 'Yangi Yil Maxsus Aksiyasi').toString(),
      description: (map['description'] ?? '').toString(),
      startAt: parseFirestoreDate(map['startAt']),
      endAt: parseFirestoreDate(map['endAt']),
      active: map['active'] != false,
      maxSpinsPerUser: (map['maxSpinsPerUser'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'campaignId': campaignId,
      'title': title,
      'description': description,
      'startAt': startAt != null ? Timestamp.fromDate(startAt!) : null,
      'endAt': endAt != null ? Timestamp.fromDate(endAt!) : null,
      'active': active,
      'maxSpinsPerUser': maxSpinsPerUser,
    };
  }
}
