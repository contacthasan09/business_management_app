// lib/core/models/client.dart
import 'package:hive/hive.dart';

part 'client.g.dart';


@HiveType(typeId: 4)
class Client {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String name;
  
  @HiveField(2)
  final String email;
  
  @HiveField(3)
  final String phone;
  
  @HiveField(4)
  final String? company;
  
  @HiveField(5)
  final String? address;
  
  @HiveField(6)
  final String? city;
  
  @HiveField(7)
  final String? state;
  
  @HiveField(8)
  final String? country;
  
  @HiveField(9)
  final String? postalCode;
  
  @HiveField(10)
  final String? taxId;
  
  @HiveField(11)
  final String? notes;
  
  @HiveField(12)
  final DateTime createdAt;
  
  @HiveField(13)
  final DateTime updatedAt;
  
  @HiveField(14)
  final bool isActive;
  
  @HiveField(15)
  final String? website;
  
  @HiveField(16)
  final String? contactPerson;

  Client({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.company,
    this.address,
    this.city,
    this.state,
    this.country,
    this.postalCode,
    this.taxId,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
    this.website,
    this.contactPerson,
  });

  Client copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? company,
    String? address,
    String? city,
    String? state,
    String? country,
    String? postalCode,
    String? taxId,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
    String? website,
    String? contactPerson,
  }) {
    return Client(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      company: company ?? this.company,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      postalCode: postalCode ?? this.postalCode,
      taxId: taxId ?? this.taxId,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      isActive: isActive ?? this.isActive,
      website: website ?? this.website,
      contactPerson: contactPerson ?? this.contactPerson,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'company': company,
      'address': address,
      'city': city,
      'state': state,
      'country': country,
      'postalCode': postalCode,
      'taxId': taxId,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isActive': isActive,
      'website': website,
      'contactPerson': contactPerson,
    };
  }

  factory Client.fromMap(Map<String, dynamic> map) {
    return Client(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      phone: map['phone'],
      company: map['company'],
      address: map['address'],
      city: map['city'],
      state: map['state'],
      country: map['country'],
      postalCode: map['postalCode'],
      taxId: map['taxId'],
      notes: map['notes'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
      isActive: map['isActive'] ?? true,
      website: map['website'],
      contactPerson: map['contactPerson'],
    );
  }
}