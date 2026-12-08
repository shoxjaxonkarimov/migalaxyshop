import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/date_parser.dart';

class WinnerModel {
  final String winnerId;
  final String userId;
  final String username;
  final String prizeId;
  final String prizeName;
  final String prizeCode;
  final DateTime wonAt;
  final bool claimed;
  final DateTime? claimedAt;
  final String status;

  WinnerModel({
    required this.winnerId,
    required this.userId,
    required this.username,
    required this.prizeId,
    required this.prizeName,
    required this.prizeCode,
    required this.wonAt,
    this.claimed = false,
    this.claimedAt,
    this.status = 'new',
  });

  factory WinnerModel.fromMap(Map<String, dynamic> map, String docId) {
    final claimed = map['claimed'] == true;
    return WinnerModel(
      winnerId: (map['winnerId'] as String?)?.isNotEmpty == true
          ? map['winnerId'] as String
          : docId,
      userId: (map['userId'] ?? '').toString(),
      username: (map['username'] ?? 'Ishtirokchi').toString(),
      prizeId: (map['prizeId'] ?? '').toString(),
      prizeName: (map['prizeName'] ?? '').toString(),
      prizeCode: (map['prizeCode'] ?? '').toString(),
      wonAt: parseFirestoreDate(map['wonAt']) ?? DateTime.now(),
      claimed: claimed,
      claimedAt: parseFirestoreDate(map['claimedAt']),
      status: (map['status'] ?? (claimed ? 'claimed' : 'new')).toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'winnerId': winnerId,
      'userId': userId,
      'username': username,
      'prizeId': prizeId,
      'prizeName': prizeName,
      'prizeCode': prizeCode,
      'wonAt': Timestamp.fromDate(wonAt),
      'claimed': claimed,
      'claimedAt': claimedAt != null ? Timestamp.fromDate(claimedAt!) : null,
      'status': status,
    };
  }
}
