import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lista_coop/src/models/list_model.dart';
import 'package:lista_coop/src/models/item_model.dart';
import 'package:lista_coop/src/services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ListDetailScreen extends StatelessWidget {
  final ListModel list;
  final FirestoreService _firestoreService = FirestoreService();
  final User? currentUser = FirebaseAuth.instance.currentUser;

  ListDetailScreen({required this.list});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(list.name),
      ),
      body: list.id == null
          ? Center(child: Text('Erro: ID da lista não encontrado.'))
          : StreamBuilder<List<ItemModel>>(
              stream: _firestoreService.getListItems(list.id!),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Erro ao carregar os itens.'));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Text('Nenhum item na lista. Adicione o primeiro!'),
                  );
                }

                final items = snapshot.data!;
                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Dismissible(
                      key: Key(item.id!),
                      background: Container(
                        color: Colors.green,
                        alignment: Alignment.centerLeft,
                        padding: EdgeInsets.only(left: 20),
                        child: Icon(Icons.check, color: Colors.white),
                      ),
                      secondaryBackground: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: EdgeInsets.only(right: 20),
                        child: Icon(Icons.delete, color: Colors.white),
                      ),
                      confirmDismiss: (direction) async {
                        if (direction == DismissDirection.startToEnd) {
                          _firestoreService.toggleItemStatus(
                            list.id!,
                            item.id!,
                            true,
                          );
                          return false;
                        } else if (direction == DismissDirection.endToStart) {
                          return await showDialog(
                            context: context,
                            builder: (context) {
                              return AlertDialog(
                                title: Text('Confirmação'),
                                content: Text(
                                    'Tem certeza que deseja excluir o item?'),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(false),
                                    child: Text('Não'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(true),
                                    child: Text('Sim'),
                                  ),
                                ],
                              );
                            },
                          );
                        }
                        return false;
                      },
                      onDismissed: (direction) {
                        if (direction == DismissDirection.endToStart) {
                          _firestoreService.deleteItem(list.id!, item.id!);
                        }
                      },
                      child: ListTile(
                        title: Text(
                          item.name,
                          style: TextStyle(
                            color: item.status == 'bought'
                                ? Colors.green[700]
                                : Colors.black,
                            decoration: item.status == 'bought'
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                        ),
                        subtitle: Text(
                            'Qtd: ${item.quantity} - Nota: ${item.note ?? ''}'),
                      ),
                    );
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {
          _showAddItemDialog(context);
        },
      ),
    );
  }

  void _showAddItemDialog(BuildContext context) {
    final TextEditingController _itemNameController = TextEditingController();
    final TextEditingController _itemQtyController = TextEditingController();
    final TextEditingController _itemNoteController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Adicionar Novo Item'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _itemNameController,
                decoration: InputDecoration(labelText: 'Nome do item'),
              ),
              TextField(
                controller: _itemQtyController,
                decoration: InputDecoration(labelText: 'Quantidade (opcional)'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: _itemNoteController,
                decoration: InputDecoration(labelText: 'Nota (opcional)'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                if (_itemNameController.text.isNotEmpty &&
                    list.id != null &&
                    currentUser != null) {
                  final newItem = ItemModel(
                    name: _itemNameController.text.trim(),
                    quantity: int.tryParse(_itemQtyController.text) ?? 1,
                    note: _itemNoteController.text.trim(),
                    addedBy: currentUser!.uid,
                    createdAt: Timestamp.now(),
                  );
                  _firestoreService.addItemToList(list.id!, newItem);
                  Navigator.of(context).pop();
                }
              },
              child: Text('Adicionar'),
            ),
          ],
        );
      },
    );
  }
}
