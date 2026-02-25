import 'package:flutter/material.dart';
import 'package:learnease/notes.dart';
import 'package:learnease/video.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:supabase_flutter/supabase_flutter.dart';

class CourseDetailScreen extends StatelessWidget {
  final String course;

  const CourseDetailScreen({super.key, required this.course});

  Future<void> _logHistory({
    required String course,
    required String type,
  }) async {
    final user = fb_auth.FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final supabase = Supabase.instance.client;

    await supabase.from('activity_history').insert({
      'user_id': user.uid,
      'course': course,
      'type': type, // notes/videos
      'action': type == 'notes' ? 'Opened Notes' : 'Opened Videos',
      // created_at auto set by DB
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1113),
      appBar: AppBar(

        leading: IconButton(
    icon: const Icon(
      Icons.arrow_back_ios_new_rounded,
      color: Colors.white, // ✅ white back icon
      size: 20,
    ),
    onPressed: () => Navigator.pop(context), // ✅ back navigation
  ),
        title: Text(course),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _bigButton(
              icon: Icons.description_outlined,
              label: "Notes",
              onTap: () async {
                try {
                  await _logHistory(course: course, type: 'notes');
                } catch (_) {}
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => NotesScreen(initialCourse: course),
                  ),
                );
              },
            ),
            const SizedBox(height: 18),
            _bigButton(
              icon: Icons.play_circle_outline,
              label: "Videos",
              onTap: () async {
                try {
                  await _logHistory(course: course, type: 'videos');
                } catch (_) {}
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => VideosScreen(initialCourse: course),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _bigButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: Colors.white.withOpacity(0.08),
          border: Border.all(color: Colors.white.withOpacity(0.12)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
