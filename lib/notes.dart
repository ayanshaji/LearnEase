import 'package:flutter/material.dart';
import 'package:learnease/note_viewer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth; // ✅ ADD

class NotesScreen extends StatefulWidget {
  final String initialCourse; // ✅ ADD

  const NotesScreen({super.key, required this.initialCourse}); // ✅ FIX

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final supabase = Supabase.instance.client;

  final List<String> courses = const ["GK", "Maths", "Science", "English"];
  late String selectedCourse; // ✅ CHANGE (late)

  bool loading = false;
  List<FileObject> notes = [];

  @override
  void initState() {
    super.initState();

    // ✅ Use initial course from CourseDetailScreen
    selectedCourse = courses.contains(widget.initialCourse)
        ? widget.initialCourse
        : "GK";

    _loadNotes();
  }

  Future<void> _loadNotes() async {
    setState(() => loading = true);
    try {
      final res =
          await supabase.storage.from('notes').list(path: selectedCourse);
      setState(() => notes = res);
    } catch (e) {
      setState(() => notes = []);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to load notes: $e")),
        );
      }
    } finally {
      setState(() => loading = false);
    }
  }

  // ✅ ADD: save note open history
  Future<void> _logNoteHistory(String fileName) async {
    final user = fb_auth.FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await supabase.from('activity_history').insert({
        'user_id': user.uid,
        'course': selectedCourse,
        'type': 'notes',
        'action': 'Opened Note',
        'item_name': fileName, // ✅ specific note name
        // created_at default now() in DB
      });
    } catch (_) {
      // Don’t block opening the note if history fails
    }
  }

 Future<void> _openNote(String fileName) async {
  await _logNoteHistory(fileName);

  final path = "$selectedCourse/$fileName";
  try {
    final signedUrl =
        await supabase.storage.from('notes').createSignedUrl(path, 60);

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NoteViewerScreen(
          url: signedUrl,
          title: fileName,
        ),
      ),
    );
  } catch (e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Object not found / open failed: $e")),
      );
    }
  }
}

  Widget _courseChip(String c) {
    return ChoiceChip(
      label: Text(c),
      selected: selectedCourse == c,
      onSelected: (_) {
        setState(() => selectedCourse = c);
        _loadNotes();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1113),
      appBar: AppBar(
        title: const Text("Notes"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          color: const Color.fromARGB(255, 229, 231, 233),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            tooltip: "Refresh",
            icon: const Icon(Icons.refresh),
            onPressed: _loadNotes,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Select Course",
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: courses.map(_courseChip).toList(),
            ),
            const SizedBox(height: 14),
            Text(
              "Showing: notes/$selectedCourse/",
              style: TextStyle(color: Colors.white.withOpacity(0.6)),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : notes.isEmpty
                      ? Center(
                          child: Text(
                            "No notes uploaded for $selectedCourse",
                            style:
                                TextStyle(color: Colors.white.withOpacity(0.6)),
                          ),
                        )
                      : ListView.separated(
                          itemCount: notes.length,
                          separatorBuilder: (_, __) =>
                              const Divider(color: Colors.white12),
                          itemBuilder: (context, i) {
                            final file = notes[i];
                            return ListTile(
                              leading: const Icon(Icons.description,
                                  color: Colors.white70),
                              title: Text(file.name,
                                  style: const TextStyle(color: Colors.white)),
                              trailing: const Icon(Icons.open_in_new,
                                  color: Colors.white70),
                              onTap: () => _openNote(file.name),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
