import 'package:cloud_firestore/cloud_firestore.dart';

class ItemModel {
  final String? id;
  final String name;
  final int quantity;
  final String? note;
  final String status;
  final String addedBy;
  final Timestamp createdAt;

  ItemModel({
    this.id,
    required this.name,
    this.quantity = 1,
    this.note,
    this.status = 'pending',
    required this.addedBy,
    required this.createdAt,
  });

  // Converte um objeto ItemModel para um mapa (para salvar no Firestore)
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'quantity': quantity,
      'note': note,
      'status': status,
      'addedBy': addedBy,
      'createdAt': createdAt,
    };
  }

  // Converter um snapshot do Firestore para um objeto ItemModel
  factory ItemModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ItemModel(
      id: doc.id,
      name: data['name'] ?? '',
      quantity: (data['quantity'] ?? 1).toInt(),
      note: data['note'],
      status: data['status'] ?? 'pending',
      addedBy: data['addedBy'] ?? '',
      createdAt: data['createdAt'] ?? Timestamp.now(),
    );
  }
}
