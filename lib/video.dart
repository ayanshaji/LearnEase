import 'package:flutter/material.dart';
import 'package:learnease/video_viewer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:firebase_auth/firebase_auth.dart' as fb_auth; // ✅ ADD

class VideosScreen extends StatefulWidget {
  final String initialCourse; // ✅ ADD

  const VideosScreen({super.key, required this.initialCourse}); // ✅ FIX

  @override
  State<VideosScreen> createState() => _VideosScreenState();
}

class _VideosScreenState extends State<VideosScreen> {
  final supabase = Supabase.instance.client;

  final List<String> courses = const ["GK", "Maths", "Science", "English"];
  late String selectedCourse; // ✅ CHANGE

  bool loading = false;
  List<FileObject> videos = [];

  @override
  void initState() {
    super.initState();

    // ✅ Use initial course from CourseDetailScreen
    selectedCourse = courses.contains(widget.initialCourse)
        ? widget.initialCourse
        : "GK";

    _loadVideos();
  }

  Future<void> _loadVideos() async {
    setState(() => loading = true);
    try {
      final res =
          await supabase.storage.from('videos').list(path: selectedCourse);
      setState(() => videos = res);
    } catch (e) {
      setState(() => videos = []);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to load videos: $e")),
        );
      }
    } finally {
      setState(() => loading = false);
    }
  }

  // ✅ ADD: save video open history
 // ✅ ADD: save video open history
Future<void> _logVideoHistory(String fileName) async {
  final user = fb_auth.FirebaseAuth.instance.currentUser;
  if (user == null) return;

  try {
    await supabase.from('activity_history').insert({
      'user_id': user.uid,
      'course': selectedCourse,
      'type': 'videos',
      'action': 'Opened Video',
      'item_name': fileName,
    });
  } catch (_) {
    // Don’t block opening if history fails
  }
}

// ✅ KEEP ONLY THIS ONE _openVideo (in-app)
Future<void> _openVideo(String fileName) async {
  await _logVideoHistory(fileName);

  final path = "$selectedCourse/$fileName";
  debugPrint("OPEN PATH => videos/$path");

  try {
    final signedUrl =
        await supabase.storage.from('videos').createSignedUrl(path, 60);

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VideoViewerScreen(
          url: signedUrl,
          title: fileName,
        ),
      ),
    );
  } catch (e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Open failed: $e")),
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
        _loadVideos();
      },
    );
  }

  IconData _iconFor(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.mp4') ||
        lower.endsWith('.mov') ||
        lower.endsWith('.mkv') ||
        lower.endsWith('.webm') ||
        lower.endsWith('.avi')) {
      return Icons.play_circle_fill;
    }
    return Icons.video_file;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1113),
      appBar: AppBar(
        title: const Text("Videos"),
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
            onPressed: _loadVideos,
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
              "Listing: videos/$selectedCourse/",
              style: TextStyle(color: Colors.white.withOpacity(0.6)),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : videos.isEmpty
                      ? Center(
                          child: Text(
                            "No videos uploaded for $selectedCourse",
                            style: TextStyle(color: Colors.white.withOpacity(0.6)),
                          ),
                        )
                      : ListView.separated(
                          itemCount: videos.length,
                          separatorBuilder: (_, __) =>
                              const Divider(color: Colors.white12),
                          itemBuilder: (context, i) {
                            final file = videos[i];
                            return ListTile(
                              leading: Icon(_iconFor(file.name),
                                  color: Colors.white70),
                              title: Text(file.name,
                                  style: const TextStyle(color: Colors.white)),
                              trailing: const Icon(Icons.open_in_new,
                                  color: Colors.white70),
                              onTap: () => _openVideo(file.name),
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
