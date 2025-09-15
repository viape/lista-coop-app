import 'package:cloud_firestore/cloud_firestore.dart';

class ListModel {
  final String? id;
  final String name;
  final String createdBy;
  final Timestamp createdAt;

  ListModel({
    this.id,
    required this.name,
    required this.createdBy,
    required this.createdAt,
  });

  // Converter um objeto ListModel para um mapa (para salvar no Firestore)
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'createdBy': createdBy,
      'createdAt': createdAt,
    };
  }

  // Converter um snapshot do Firestore para um objeto ListModel
  factory ListModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ListModel(
      id: doc.id,
      name: data['name'],
      createdBy: data['createdBy'],
      createdAt: data['createdAt'],
    );
  }
}
