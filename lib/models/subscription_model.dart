import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/date_parser.dart';

class SubscriptionModel {
  final String userId;
  final bool telegramSubscribed;
  final String instagramStatus;
  final DateTime? checkedAt;

  SubscriptionModel({
    required this.userId,
    this.telegramSubscribed = false,
    this.instagramStatus = 'pending',
    this.checkedAt,
  });

  bool get isFullyVerified =>
      telegramSubscribed &&
      (instagramStatus == 'verified' || instagramStatus == 'clicked');

  factory SubscriptionModel.fromMap(Map<String, dynamic> map, String docId) {
    return SubscriptionModel(
      userId: (map['userId'] as String?)?.isNotEmpty == true
          ? map['userId'] as String
          : docId,
      telegramSubscribed: map['telegramSubscribed'] == true,
      instagramStatus: (map['instagramStatus'] ?? 'pending').toString(),
      checkedAt: parseFirestoreDate(map['checkedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'telegramSubscribed': telegramSubscribed,
      'instagramStatus': instagramStatus,
      'checkedAt': checkedAt != null ? Timestamp.fromDate(checkedAt!) : null,
    };
  }
}
