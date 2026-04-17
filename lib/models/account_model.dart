import 'package:cloud_firestore/cloud_firestore.dart';

class AccountModel {
  final String id;
  final String userId;
  final String numeroCompte;
  final double solde;
  final String typeCompte;
  final String statut;
  final String agence;
  final String devise;
  final String nom;
  final String email;
  final DateTime createdAt;

  AccountModel({
    required this.id,
    required this.userId,
    required this.numeroCompte,
    required this.solde,
    required this.typeCompte,
    required this.statut,
    required this.agence,
    required this.devise,
    required this.nom,
    required this.email,
    required this.createdAt,
  });

  factory AccountModel.fromMap(Map<String, dynamic> map, String id) {
    return AccountModel.fromMapWithUser(map, id, null);
  }

  factory AccountModel.fromMapWithUser(
    Map<String, dynamic> map,
    String id,
    Map<String, dynamic>? userData,
  ) {
    DateTime createdAt;
    if (map['createdAt'] is Timestamp) {
      createdAt = (map['createdAt'] as Timestamp).toDate();
    } else if (map['createdAt'] is DateTime) {
      createdAt = map['createdAt'] as DateTime;
    } else {
      createdAt = DateTime.now();
    }

    // Récupérer nom/email depuis userData si manquants dans le compte
    String nom = map['nom'] ?? '';
    String email = map['email'] ?? '';

    if (nom.isEmpty && userData != null) {
      nom = userData['nom'] ?? userData['name'] ?? '';
    }
    if (email.isEmpty && userData != null) {
      email = userData['email'] ?? '';
    }

    return AccountModel(
      id: id,
      userId: map['userId'] ?? '',
      numeroCompte: map['numeroCompte'] ?? '',
      solde: (map['solde'] ?? 0).toDouble(),
      typeCompte: map['typeCompte'] ?? 'courant',
      statut: map['statut'] ?? 'actif',
      agence: map['agence'] ?? 'Dakar Main Hub',
      devise: map['devise'] ?? 'XOF',
      nom: nom,
      email: email,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'numeroCompte': numeroCompte,
      'solde': solde,
      'typeCompte': typeCompte,
      'statut': statut,
      'agence': agence,
      'devise': devise,
      'nom': nom,
      'email': email,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
