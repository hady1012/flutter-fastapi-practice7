import 'package:flutter/material.dart';

import 'api.dart';

void main() {
  runApp(const NotesApp());
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const NotesScreen(),
    );
  }
}

// ---------- The notes screen ----------
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<Note> _notes = [];
  bool _loading = true;
  String? _error;

  final _controller = TextEditingController();
  final Set<int> _deletingIds = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  // Ask the server for the notes
  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final notes = await fetchNotes();

      if (!mounted) return;

      setState(() {
        _notes = notes;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'אין חיבור לשרת\n$serverUrl';
        _loading = false;
      });
    }
  }

  // Send a new note to the server
  Future<void> _send() async {
    final text = _controller.text.trim();

    if (text.isEmpty) return;

    try {
      final note = await addNote(text);

      if (!mounted) return;

      _controller.clear();

      setState(() {
        _notes.add(note);
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('השליחה נכשלה. השרת רץ?')));
    }
  }

  // Delete a note from the server
  Future<void> _delete(Note note) async {
    if (_deletingIds.contains(note.id)) return;

    setState(() {
      _deletingIds.add(note.id);
    });

    try {
      // Wait for the server to confirm deletion.
      await deleteNote(note.id);

      if (!mounted) return;

      // Remove the note locally only after server success.
      setState(() {
        _notes.removeWhere((item) => item.id == note.id);
      });
    } catch (e) {
      if (!mounted) return;

      // Keep the note visible when deletion fails.
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('המחיקה נכשלה. השרת רץ?')));
    } finally {
      if (mounted) {
        setState(() {
          _deletingIds.remove(note.id);
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('הפתקים שלי'),
        backgroundColor: Colors.indigo.shade100,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'רענון פתקים',
            onPressed: _load,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: _buildBody()),
          _buildInput(),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 64),
            const SizedBox(height: 12),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: _load, child: const Text('נסו שוב')),
          ],
        ),
      );
    }

    if (_notes.isEmpty) {
      return const Center(child: Text('אין פתקים כרגע. הוסף פתק חדש!'));
    }

    return ListView(
      children: [
        for (final note in _notes)
          ListTile(
            leading: CircleAvatar(child: Text('${note.id}')),
            title: Text(note.text),
            trailing: _deletingIds.contains(note.id)
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'מחק פתק',
                    color: Colors.red,
                    onPressed: () => _delete(note),
                  ),
          ),
      ],
    );
  }

  Widget _buildInput() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(
                hintText: 'פתק חדש',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _send(),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(onPressed: _send, child: const Text('הוספה')),
        ],
      ),
    );
  }
}
