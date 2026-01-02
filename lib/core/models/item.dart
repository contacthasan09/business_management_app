// lib/core/models/item.dart
import 'package:hive/hive.dart';

part 'item.g.dart';
@HiveType(typeId: 5)
class Item {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String name;
  
  @HiveField(2)
  final String description;
  
  @HiveField(3)
  final double price;
  
  @HiveField(4)
  final String? unit;
  
  @HiveField(5)
  final double? taxRate;
  
  @HiveField(6)
  final String? category;
  
  @HiveField(7)
  final String? sku;
  
  @HiveField(8)
  final DateTime createdAt;
  
  @HiveField(9)
  final DateTime updatedAt;
  
  @HiveField(10)
  final bool isActive;
  
  @HiveField(11)
  final String? imageUrl;

  Item({
    required this.id,
    required this.name,
    this.description = '',
    required this.price,
    this.unit,
    this.taxRate,
    this.category,
    this.sku,
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
    this.imageUrl,
  });

  Item copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    String? unit,
    double? taxRate,
    String? category,
    String? sku,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
    String? imageUrl,
  }) {
    return Item(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      unit: unit ?? this.unit,
      taxRate: taxRate ?? this.taxRate,
      category: category ?? this.category,
      sku: sku ?? this.sku,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      isActive: isActive ?? this.isActive,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'unit': unit,
      'taxRate': taxRate,
      'category': category,
      'sku': sku,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isActive': isActive,
      'imageUrl': imageUrl,
    };
  }

  factory Item.fromMap(Map<String, dynamic> map) {
    return Item(
      id: map['id'],
      name: map['name'],
      description: map['description'] ?? '',
      price: map['price'],
      unit: map['unit'],
      taxRate: map['taxRate'],
      category: map['category'],
      sku: map['sku'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
      isActive: map['isActive'] ?? true,
      imageUrl: map['imageUrl'],
    );
  }
}