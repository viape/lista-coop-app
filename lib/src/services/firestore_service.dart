import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lista_coop/src/models/item_model.dart';
import 'package:lista_coop/src/models/list_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final User? currentUser = FirebaseAuth.instance.currentUser;

  // Criar uma nova lista
  Future<void> addList(ListModel list) async {
    if (currentUser != null) {
      await _db.collection('lists').add(list.toMap());
    }
  }

  // Ler todas as listas do usuário
  Stream<List<ListModel>> getLists() {
    if (currentUser != null) {
      return _db
          .collection('lists')
          .where('createdBy', isEqualTo: currentUser!.uid)
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => ListModel.fromFirestore(doc))
              .toList());
    }
    return Stream.empty();
  }

  // Deletar uma lista
  Future<void> deleteList(String listId) async {
    await _db.collection('lists').doc(listId).delete();
  }

  Future<void> addItemToList(String listId, ItemModel item) async {
    if (currentUser != null) {
      await _db
          .collection('lists')
          .doc(listId)
          .collection('items')
          .add(item.toMap());
    }
  }

// Ler todos os itens de uma lista em tempo real
  Stream<List<ItemModel>> getListItems(String listId) {
    return _db
        .collection('lists')
        .doc(listId)
        .collection('items')
        .orderBy('createdAt')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ItemModel.fromFirestore(doc)).toList());
  }

// Marcar um item como comprado/pendente
  Future<void> toggleItemStatus(
      String listId, String itemId, bool isBought) async {
    await _db
        .collection('lists')
        .doc(listId)
        .collection('items')
        .doc(itemId)
        .update({'status': isBought ? 'bought' : 'pending'});
  }

// Deletar um item de uma lista
  Future<void> deleteItem(String listId, String itemId) async {
    await _db
        .collection('lists')
        .doc(listId)
        .collection('items')
        .doc(itemId)
        .delete();
  }
}
