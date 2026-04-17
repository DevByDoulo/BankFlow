import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionModel {
  final String id;
  final String fromAccount;
  final String toAccount;
  final double montant;
  final double frais;
  final String type;
  final DateTime date;
  final String description;

  TransactionModel({
    required this.id,
    required this.fromAccount,
    required this.toAccount,
    required this.montant,
    required this.frais,
    required this.type,
    required this.date,
    this.description = '',
  });

  factory TransactionModel.fromMap(Map<String, dynamic> map, String id) {
    DateTime date;
    if (map['date'] is Timestamp) {
      date = (map['date'] as Timestamp).toDate();
    } else if (map['date'] is DateTime) {
      date = map['date'] as DateTime;
    } else {
      date = DateTime.now();
    }

    return TransactionModel(
      id: id,
      fromAccount: map['fromAccount'] ?? '',
      toAccount: map['toAccount'] ?? '',
      montant: (map['montant'] ?? 0).toDouble(),
      frais: (map['frais'] ?? 0).toDouble(),
      type: map['type'] ?? 'transfert',
      date: date,
      description: map['description'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fromAccount': fromAccount,
      'toAccount': toAccount,
      'montant': montant,
      'frais': frais,
      'type': type,
      'date': Timestamp.fromDate(date),
      'description': description,
    };
  }
}
