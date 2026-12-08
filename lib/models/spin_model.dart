import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/date_parser.dart';

class SpinModel {
  final String spinId;
  final String userId;
  final String prizeId;
  final String prizeName;
  final String prizeCode;
  final DateTime createdAt;
  final String status;
  final String campaignId;

  SpinModel({
    required this.spinId,
    required this.userId,
    required this.prizeId,
    required this.prizeName,
    required this.prizeCode,
    required this.createdAt,
    this.status = 'new',
    this.campaignId = 'new_year_2026',
  });

  String get statusLabel {
    switch (status) {
      case 'confirmed':
        return 'Tasdiqlangan';
      case 'claimed':
        return 'Sovg\'a topshirilgan';
      case 'cancelled':
        return 'Bekor qilingan';
      default:
        return 'Yangi yutuq';
    }
  }

  factory SpinModel.fromMap(Map<String, dynamic> map, String docId) {
    return SpinModel(
      spinId: (map['spinId'] as String?)?.isNotEmpty == true
          ? map['spinId'] as String
          : docId,
      userId: (map['userId'] ?? '').toString(),
      prizeId: (map['prizeId'] ?? '').toString(),
      prizeName: (map['prizeName'] ?? '').toString(),
      prizeCode: (map['prizeCode'] ?? '').toString(),
      createdAt: parseFirestoreDate(map['createdAt']) ?? DateTime.now(),
      status: (map['status'] ?? 'new').toString(),
      campaignId: (map['campaignId'] ?? 'new_year_2026').toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'spinId': spinId,
      'userId': userId,
      'prizeId': prizeId,
      'prizeName': prizeName,
      'prizeCode': prizeCode,
      'createdAt': Timestamp.fromDate(createdAt),
      'status': status,
      'campaignId': campaignId,
    };
  }
}
