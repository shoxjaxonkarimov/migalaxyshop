import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/date_parser.dart';

class AdminModel {
  final String uid;
  final String role;
  final bool active;
  final DateTime createdAt;

  AdminModel({
    required this.uid,
    this.role = 'admin',
    this.active = true,
    required this.createdAt,
  });

  bool get isValidAdmin =>
      active && (role == 'admin' || role == 'superadmin');

  factory AdminModel.fromMap(Map<String, dynamic> map, String docId) {
    return AdminModel(
      uid: (map['uid'] as String?)?.isNotEmpty == true
          ? map['uid'] as String
          : docId,
      role: (map['role'] ?? 'admin').toString(),
      active: map['active'] == true,
      createdAt: parseFirestoreDate(map['createdAt']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'role': role,
      'active': active,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
