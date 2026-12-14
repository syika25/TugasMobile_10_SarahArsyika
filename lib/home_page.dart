import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _todoController = TextEditingController();
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  void _addTodo() {
    final user = _auth.currentUser;

    if (user != null && _todoController.text.isNotEmpty) {
      _firestore
          .collection('users')
          .doc(user.uid)
          .collection('todos')
          .add({
        'task': _todoController.text,
        'createdAt': Timestamp.now(),
        'isDone': false,
      });

      _todoController.clear();
    }
  }

  void _toggleTodo(String docId, bool isDone) {
    final user = _auth.currentUser;

    if (user != null) {
      _firestore
          .collection('users')
          .doc(user.uid)
          .collection('todos')
          .doc(docId)
          .update({
        'isDone': isDone,
      });
    }
  }

  @override
  void dispose() {
    _todoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser!;

    return Scaffold(
      appBar: AppBar(
        title: Text('Daftar Tugas'),
        actions: [
          IconButton(
            onPressed: _auth.signOut,
            icon: Icon(Icons.logout),
          )
        ],
      ),
      body: Column(
        children: [
          Expanded( 
            child: StreamBuilder(
              stream: _firestore
                  .collection('users')
                  .doc(user.uid)
                  .collection('todos')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(),
                  );
                }
                if (!snapshot.hasData ||
                    snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Text('Tidak ada tugas'),
                  );
                }
                final docs = snapshot.data!.docs;
                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final isDone =
                        doc.data().containsKey('isDone')
                            ? doc['isDone']
                            : false;
                    return ListTile(
                      leading: Checkbox(
                        value: isDone,
                        onChanged: (value) {
                          _toggleTodo(
                            doc.id,
                            value ?? false,
                          );
                        },
                      ),
                      title: Text(
                        doc['task'],
                        style: TextStyle(
                          decoration: isDone
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                      trailing: IconButton(
                        onPressed: doc.reference.delete,
                        icon: Icon(Icons.delete),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _todoController,
                    decoration: InputDecoration(
                      hintText: 'Masukkan Tugas',
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _addTodo,
                  icon: Icon(Icons.add_circle),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}