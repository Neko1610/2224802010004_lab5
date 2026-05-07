import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../model/note.dart';
import 'note_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final box = Hive.box('notesBox');

  List<Note> getNotes() {
    return box.values
        .map((e) => Note.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  void deleteNote(int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Xóa ghi chú"),
        content: const Text("Bạn có chắc muốn xóa?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Hủy"),
          ),
          TextButton(
            onPressed: () {
              box.deleteAt(index);
              Navigator.pop(context);
              setState(() {});
            },
            child: const Text(
              "Xóa",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  String formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    final notes = getNotes();

    return Scaffold(
      backgroundColor: const Color(0xfff5f5f5),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.deepPurple,
        title: const Text(
          "Ghi chú cá nhân",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),

      body: notes.isEmpty
          ? const Center(
              child: Text(
                "Chưa có ghi chú",
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: notes.length,
              itemBuilder: (_, index) {
                final note = notes[index];

                return Dismissible(
                  key: UniqueKey(),

                  background: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.only(right: 20),
                    alignment: Alignment.centerRight,

                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(16),
                    ),

                    child: const Icon(
                      Icons.delete,
                      color: Colors.white,
                    ),
                  ),

                  onDismissed: (_) {
                    box.deleteAt(index);
                    setState(() {});
                  },

                  child: Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: 3,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),

                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),

                      title: Text(
                        note.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),

                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          note.content,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      trailing: Text(
                        formatDate(note.createdAt),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),

                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => NoteScreen(
                              note: note,
                              index: index,
                            ),
                          ),
                        );

                        setState(() {});
                      },

                      onLongPress: () => deleteNote(index),
                    ),
                  ),
                );
              },
            ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple,

        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),

        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const NoteScreen(),
            ),
          );

          setState(() {});
        },
      ),
    );
  }
}