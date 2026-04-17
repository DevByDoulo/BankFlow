import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String nom;
  final String email;
  final String telephone;
  final String role;
  final String statut;
  final DateTime createdAt;
  final bool mustChangePassword;

  UserModel({
    required this.uid,
    required this.nom,
    required this.email,
    required this.telephone,
    required this.role,
    required this.statut,
    required this.createdAt,
    this.mustChangePassword = false,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    DateTime createdAt;
    if (map['createdAt'] is Timestamp) {
      createdAt = (map['createdAt'] as Timestamp).toDate();
    } else if (map['createdAt'] is DateTime) {
      createdAt = map['createdAt'] as DateTime;
    } else {
      createdAt = DateTime.now();
    }

    return UserModel(
      uid: uid,
      nom: map['nom'] ?? '',
      email: map['email'] ?? '',
      telephone: map['telephone'] ?? '',
      role: map['role'] ?? 'client',
      statut: map['statut'] ?? 'actif',
      createdAt: createdAt,
      mustChangePassword: map['mustChangePassword'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nom': nom,
      'email': email,
      'telephone': telephone,
      'role': role,
      'statut': statut,
      'createdAt': Timestamp.fromDate(createdAt),
      'mustChangePassword': mustChangePassword,
    };
  }

  UserModel copyWith({
    String? uid,
    String? nom,
    String? email,
    String? telephone,
    String? role,
    String? statut,
    DateTime? createdAt,
    bool? mustChangePassword,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      nom: nom ?? this.nom,
      email: email ?? this.email,
      telephone: telephone ?? this.telephone,
      role: role ?? this.role,
      statut: statut ?? this.statut,
      createdAt: createdAt ?? this.createdAt,
      mustChangePassword: mustChangePassword ?? this.mustChangePassword,
    );
  }
}
