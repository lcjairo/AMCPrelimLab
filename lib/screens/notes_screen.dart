import 'package:flutter/material.dart';
import '../services/pdf_service.dart';
import '../services/storage_service.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<Map<String, dynamic>> notes = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    notes = await StorageService.loadNotes();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes'),
        actions: [
          IconButton(
            tooltip: 'Export to PDF',
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: notes.isEmpty ? null : () => PdfService.exportNotesToPdf(notes),
          ),
          IconButton(
            tooltip: 'Clear notes',
            icon: const Icon(Icons.delete_forever),
            onPressed: () async {
              await StorageService.clearNotes();
              await _load();
            },
          ),
        ],
      ),
      body: notes.isEmpty
          ? const Center(child: Text('No notes saved yet.\n(Long-press a message to save)'))
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: notes.length,
        itemBuilder: (_, i) {
          final n = notes[i];
          return Card(
            child: ListTile(
              title: Text(
                (n['text'] ?? '').toString(),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text('Subject: ${n['personaName'] ?? ''} • Role: ${n['role'] ?? ''}'),
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () async {
                  await StorageService.deleteNote(i);
                  await _load();
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
