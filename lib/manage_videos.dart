import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ManageVideosScreen extends StatefulWidget {
  final String initialCourse;

  const ManageVideosScreen({super.key, required this.initialCourse});

  @override
  State<ManageVideosScreen> createState() => _ManageVideosScreenState();
}

class _ManageVideosScreenState extends State<ManageVideosScreen> {
  final supabase = Supabase.instance.client;

  final List<String> courses = const ["GK", "Maths", "Science", "English"];
  late String selectedCourse;

  bool loading = false;
  List<FileObject> videos = [];

  @override
  void initState() {
    super.initState();

    selectedCourse =
        courses.contains(widget.initialCourse) ? widget.initialCourse : "GK";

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

  Future<void> _deleteVideo(String fileName) async {
    final path = "$selectedCourse/$fileName";

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Delete video?"),
        content: Text("Remove \"$fileName\" from $selectedCourse?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade400,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await supabase.storage.from('videos').remove([path]);

      setState(() {
        videos.removeWhere((f) => f.name == fileName);
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Deleted"),
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Delete failed: $e"),
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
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
        title: const Text("Manage Videos" ,
        style: TextStyle(
    color: Colors.white, // 👈 change this to any color you want
    fontWeight: FontWeight.w600, // optional
  ),),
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
                              title: Text(
                                file.name,
                                style: const TextStyle(color: Colors.white),
                              ),
                              trailing: TextButton.icon(
                                onPressed: () => _deleteVideo(file.name),
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.redAccent),
                                label: const Text(
                                  "Remove",
                                  style: TextStyle(color: Colors.redAccent),
                                ),
                              ),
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
