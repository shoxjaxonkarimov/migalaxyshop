import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/date_parser.dart';

class UserModel {
  final String uid;
  final String telegramId;
  final String firstName;
  final String lastName;
  final String username;
  final String photoUrl;
  final DateTime createdAt;
  final DateTime lastSeenAt;
  final bool subscriptionStatus;
  final int spinsUsed;
  final bool isBlocked;

  UserModel({
    required this.uid,
    this.telegramId = '',
    this.firstName = 'Mehmon',
    this.lastName = '',
    this.username = '',
    this.photoUrl = '',
    required this.createdAt,
    DateTime? lastSeenAt,
    this.subscriptionStatus = false,
    this.spinsUsed = 0,
    this.isBlocked = false,
  }) : lastSeenAt = lastSeenAt ?? createdAt;

  String get displayName {
    final full = '$firstName $lastName'.trim();
    if (full.isNotEmpty) return full;
    if (username.trim().isNotEmpty) return '@${username.trim()}';
    return 'Foydalanuvchi';
  }

  bool canSpinWithMax(int maxSpins) =>
      !isBlocked && subscriptionStatus && (spinsUsed < maxSpins);

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    final created = parseFirestoreDate(map['createdAt']) ?? DateTime.now();
    return UserModel(
      uid: (map['uid'] as String?)?.isNotEmpty == true ? map['uid'] as String : uid,
      telegramId: (map['telegramId'] ?? '').toString(),
      firstName: (map['firstName'] ?? map['name'] ?? 'Mehmon').toString(),
      lastName: (map['lastName'] ?? '').toString(),
      username: (map['username'] ?? '').toString(),
      photoUrl: (map['photoUrl'] ?? '').toString(),
      createdAt: created,
      lastSeenAt: parseFirestoreDate(map['lastSeenAt']) ?? created,
      subscriptionStatus: map['subscriptionStatus'] == true,
      spinsUsed: (map['spinsUsed'] as num?)?.toInt() ?? 0,
      isBlocked: map['isBlocked'] == true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'telegramId': telegramId,
      'firstName': firstName,
      'lastName': lastName,
      'username': username,
      'photoUrl': photoUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastSeenAt': Timestamp.fromDate(lastSeenAt),
      'subscriptionStatus': subscriptionStatus,
      'spinsUsed': spinsUsed,
      'isBlocked': isBlocked,
    };
  }

  UserModel copyWith({
    String? uid,
    String? telegramId,
    String? firstName,
    String? lastName,
    String? username,
    String? photoUrl,
    DateTime? createdAt,
    DateTime? lastSeenAt,
    bool? subscriptionStatus,
    int? spinsUsed,
    bool? isBlocked,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      telegramId: telegramId ?? this.telegramId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      username: username ?? this.username,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      subscriptionStatus: subscriptionStatus ?? this.subscriptionStatus,
      spinsUsed: spinsUsed ?? this.spinsUsed,
      isBlocked: isBlocked ?? this.isBlocked,
    );
  }
}
