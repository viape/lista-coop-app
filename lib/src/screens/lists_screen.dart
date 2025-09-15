import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lista_coop/src/screens/list_detail_screen.dart';
import 'package:lista_coop/src/services/firestore_service.dart';
import 'package:lista_coop/src/services/auth_service.dart';
import 'package:lista_coop/src/models/list_model.dart';

class ListsScreen extends StatelessWidget {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Minhas Listas'),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              await _authService.signOut();
            },
          ),
        ],
      ),
      body: StreamBuilder<List<ListModel>>(
        stream: _firestoreService.getLists(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erro ao carregar as listas.'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child:
                  Text('Nenhuma lista encontrada. Crie a sua primeira lista!'),
            );
          }

          final lists = snapshot.data!;
          return ListView.builder(
            itemCount: lists.length,
            itemBuilder: (context, index) {
              final list = lists[index];
              return Card(
                elevation: 4,
                margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ListTile(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => ListDetailScreen(list: list)),
                    );
                  },
                  title: Text(list.name),
                  trailing: IconButton(
                    icon: Icon(Icons.delete),
                    onPressed: () {
                      _firestoreService.deleteList(list.id!);
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {
          _showCreateListDialog(context);
        },
      ),
    );
  }

  void _showCreateListDialog(BuildContext context) {
    final TextEditingController _listNameController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Criar Nova Lista'),
          content: TextField(
            controller: _listNameController,
            decoration: InputDecoration(labelText: 'Nome da lista'),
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
                if (_listNameController.text.isNotEmpty) {
                  final newList = ListModel(
                    name: _listNameController.text.trim(),
                    createdBy: _firestoreService.currentUser!.uid,
                    createdAt: Timestamp.now(),
                  );
                  _firestoreService.addList(newList);
                  Navigator.of(context).pop();
                }
              },
              child: Text('Criar'),
            ),
          ],
        );
      },
    );
  }
}
