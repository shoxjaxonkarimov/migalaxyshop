import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/date_parser.dart';

class PrizeModel {
  final String prizeId;
  final String name;
  final String description;
  final String imageUrl;
  final String emoji;
  final int quantity;
  final int remainingQuantity;
  final double probability;
  final bool active;
  final int displayOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String iconName;
  final String assetPath;
  final int colorIndex;

  PrizeModel({
    required this.prizeId,
    required this.name,
    required this.description,
    this.imageUrl = '',
    this.emoji = '',
    required this.quantity,
    required this.remainingQuantity,
    required this.probability,
    this.active = true,
    this.displayOrder = 0,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.iconName = 'gift',
    this.assetPath = '',
    this.colorIndex = 0,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  String get id => prizeId;

  bool get hasStock => remainingQuantity > 0;

  factory PrizeModel.fromMap(Map<String, dynamic> map, String docId) {
    final qty = (map['quantity'] as num?)?.toInt() ??
        (map['miqdor'] as num?)?.toInt() ??
        0;
    final rem = (map['remainingQuantity'] as num?)?.toInt() ??
        (map['qolgan'] as num?)?.toInt() ??
        qty;
    final emoji = (map['emoji'] ?? map['stiker'] ?? '').toString().trim();
    final rawName =
        (map['name'] ?? map['nomi'] ?? map['label'] ?? 'Sovg\'a').toString();
    return PrizeModel(
      prizeId: (map['prizeId'] as String?)?.isNotEmpty == true
          ? map['prizeId'] as String
          : docId,
      name: rawName,
      description: (map['description'] ?? '').toString(),
      imageUrl: (map['imageUrl'] ?? map['image'] ?? '').toString(),
      emoji: emoji,
      quantity: qty,
      remainingQuantity: rem,
      probability: (map['probability'] as num?)?.toDouble() ??
          (map['ehtimol'] as num?)?.toDouble() ??
          1.0,
      active: map['active'] != false && map['faol'] != false,
      displayOrder: (map['displayOrder'] as num?)?.toInt() ?? 0,
      createdAt: parseFirestoreDate(map['createdAt']) ?? DateTime.now(),
      updatedAt: parseFirestoreDate(map['updatedAt']) ?? DateTime.now(),
      iconName: (map['iconName'] ?? 'gift').toString(),
      colorIndex: (map['colorIndex'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'prizeId': prizeId,
      'name': name,
      'nomi': name,
      'label': name,
      'description': description,
      'imageUrl': imageUrl,
      'emoji': emoji,
      'stiker': emoji,
      'quantity': quantity,
      'miqdor': quantity,
      'remainingQuantity': remainingQuantity,
      'qolgan': remainingQuantity,
      'probability': probability,
      'ehtimol': probability,
      'active': active,
      'faol': active,
      'displayOrder': displayOrder,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'iconName': iconName,
      'colorIndex': colorIndex,
    };
  }

  PrizeModel copyWith({
    String? prizeId,
    String? name,
    String? description,
    String? imageUrl,
    String? emoji,
    int? quantity,
    int? remainingQuantity,
    double? probability,
    bool? active,
    int? displayOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? iconName,
    String? assetPath,
    int? colorIndex,
  }) {
    return PrizeModel(
      prizeId: prizeId ?? this.prizeId,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      emoji: emoji ?? this.emoji,
      quantity: quantity ?? this.quantity,
      remainingQuantity: remainingQuantity ?? this.remainingQuantity,
      probability: probability ?? this.probability,
      active: active ?? this.active,
      displayOrder: displayOrder ?? this.displayOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      iconName: iconName ?? this.iconName,
      assetPath: assetPath ?? this.assetPath,
      colorIndex: colorIndex ?? this.colorIndex,
    );
  }
}
