import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? profile;
  List<dynamic> activities = [];
  bool loading = true;
  String? error;

  String selectedType = 'notes';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final user = fb_auth.FirebaseAuth.instance.currentUser;
      final supabase = Supabase.instance.client;

      if (user == null) {
        setState(() {
          error = "User not logged in";
          loading = false;
        });
        return;
      }

      var profileData = await supabase
          .from('profiles')
          .select()
          .eq('id', user.uid)
          .maybeSingle();

      if (profileData == null) {
        await supabase.from('profiles').insert({
          'id': user.uid,
          'email': user.email,
          'name': user.displayName ?? 'User',
          'created_at': DateTime.now().toIso8601String(),
        });

        profileData = await supabase
            .from('profiles')
            .select()
            .eq('id', user.uid)
            .maybeSingle();
      }

      final activityData = await supabase
          .from('activity_history')
          .select()
          .eq('user_id', user.uid)
          .order('created_at', ascending: false);

      setState(() {
        profile = profileData;
        activities = activityData;
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  // ✅ Open a history item (note/video) when tapped
  // Handles both item_name formats:
  // - "gk.pdf"
  // - "GK/gk.pdf"
  Future<void> _openHistoryItem(Map item) async {
    final supabase = Supabase.instance.client;

    final type = (item['type'] ?? '').toString().toLowerCase(); // notes/videos
    final course = (item['course'] ?? '').toString();
    final storedName = (item['item_name'] ?? '').toString(); // may include "GK/.."

    if (type.isEmpty || storedName.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Invalid history item")),
        );
      }
      return;
    }

    final bucket = type == 'videos' ? 'videos' : 'notes';

    // ✅ If item_name already contains "GK/file.pdf", use it directly.
    // Else build "course/file.pdf"
    final path = storedName.contains('/')
        ? storedName
        : (course.isNotEmpty ? "$course/$storedName" : storedName);

    try {
      final signedUrl =
          await supabase.storage.from(bucket).createSignedUrl(path, 60);

      final uri = Uri.parse(signedUrl);
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Could not open file")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Open failed: $e")),
        );
      }
    }
  }

  Future<void> _deleteHistoryItem(Map item) async {
    final supabase = Supabase.instance.client;

    final userId = (item['user_id'] ?? '').toString();
    final type = (item['type'] ?? '').toString();
    final course = (item['course'] ?? '').toString();
    final fileName = (item['item_name'] ?? '').toString();
    final createdAt = item['created_at'];

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Remove from history?"),
        content: Text("Remove \"$fileName\" from your history?"),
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
            child: const Text("Remove"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      if (item['id'] != null) {
        await supabase.from('activity_history').delete().eq('id', item['id']);
      } else {
        await supabase
            .from('activity_history')
            .delete()
            .eq('user_id', userId)
            .eq('type', type)
            .eq('course', course)
            .eq('item_name', fileName)
            .eq('created_at', createdAt);
      }

      setState(() {
        activities.removeWhere((a) {
          final m = a as Map;
          if (item['id'] != null && m['id'] != null) {
            return m['id'] == item['id'];
          }
          return (m['user_id'] == userId &&
              m['type'] == type &&
              m['course'] == course &&
              m['item_name'] == fileName &&
              m['created_at'] == createdAt);
        });
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Removed from history"),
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

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  Color _avatarColor(String seed) {
    final colors = [
      Colors.blue.shade500,
      Colors.green.shade600,
      Colors.orange.shade600,
      Colors.purple.shade500,
      Colors.teal.shade600,
      Colors.indigo.shade500,
      Colors.pink.shade500,
      Colors.brown.shade500,
    ];
    return colors[seed.hashCode.abs() % colors.length];
  }

  IconData _historyIcon(String? type) {
    switch ((type ?? '').toLowerCase()) {
      case 'notes':
        return Icons.description_outlined;
      case 'videos':
        return Icons.play_circle_outline;
      default:
        return Icons.history;
    }
  }

  List<Map> get _filteredActivities {
  return activities
      .where((a) =>
          (a['type'] ?? '').toString().toLowerCase() == selectedType)
      // ✅ IMPORTANT: show only rows that have a real file name
      .where((a) {
        final raw = (a['item_name'] ?? '').toString().trim();
        return raw.isNotEmpty;
      })
      .map((e) => e as Map)
      .toList();
}


  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.grey.shade50, Colors.grey.shade200],
            ),
          ),
          child: const Center(
            child: CircularProgressIndicator(color: Colors.blue),
          ),
        ),
      );
    }

    if (error != null) {
      return Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.grey.shade50, Colors.grey.shade200],
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline,
                    size: 64, color: Colors.red.shade300),
                const SizedBox(height: 16),
                Text(
                  error!,
                  style: TextStyle(color: Colors.red.shade700),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final name = (profile?['name']?.toString().trim().isNotEmpty ?? false)
        ? profile!['name'].toString()
        : "User";
    final email = profile?['email']?.toString() ?? "";
    final initials = _initials(name);
    final avatarBg = _avatarColor(name);

    final visible = _filteredActivities;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          "Profile",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.grey.shade900,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.grey.shade50, Colors.grey.shade100],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            avatarBg.withOpacity(0.8),
                            avatarBg,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: avatarBg.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 38,
                        backgroundColor: Colors.transparent,
                        child: Text(
                          initials,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 1,
                            shadows: [
                              Shadow(
                                color: Colors.black26,
                                blurRadius: 2,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              email,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade700,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Activity Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Activity History",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Text(
                      "${visible.length} items",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.blue.shade700,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Filter Chips
              Container(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    _buildFilterChip('notes', Icons.description_outlined),
                    const SizedBox(width: 12),
                    _buildFilterChip('videos', Icons.play_circle_outline),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Activity List
              Expanded(
                child: visible.isEmpty
                    ? Center(
                        child: Container(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.shade300,
                                      blurRadius: 20,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  selectedType == 'notes'
                                      ? Icons.description_outlined
                                      : Icons.play_circle_outline,
                                  size: 48,
                                  color: Colors.grey.shade400,
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                "No ${selectedType == 'notes' ? 'notes' : 'videos'} accessed yet",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "Your ${selectedType == 'notes' ? 'notes' : 'videos'} history will appear here",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        itemCount: visible.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final item = visible[index];
                          final type = item['type']?.toString();

                          // ✅ Display-only name: hide "GK/" and show only "gk.pdf"
                          final rawName = item['item_name']?.toString() ?? '';
                          final displayName = rawName.split('/').last;

                          final time = item['created_at']?.toString() ?? '';

                          // Format date/time nicely
                          String formattedTime = '';
                          try {
                            final dateTime = DateTime.parse(time);
                            formattedTime =
                                '${dateTime.day}/${dateTime.month}/${dateTime.year} at ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
                          } catch (_) {
                            formattedTime = time;
                          }

                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.02),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              leading: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: type == 'notes'
                                      ? Colors.blue.shade50
                                      : Colors.orange.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  _historyIcon(type),
                                  color: type == 'notes'
                                      ? Colors.blue.shade700
                                      : Colors.orange.shade700,
                                  size: 24,
                                ),
                              ),
                              title: Text(
                                displayName, // ✅ show only file name
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              // ✅ Subtitle stays ONLY time (no course)
                              subtitle: Row(
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    size: 14,
                                    color: Colors.grey.shade500,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    formattedTime,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: SizedBox(
                                width: 76,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        color: Colors.blue.shade50,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: IconButton(
                                        constraints: const BoxConstraints(
                                          minWidth: 34,
                                          maxWidth: 34,
                                          minHeight: 34,
                                          maxHeight: 34,
                                        ),
                                        padding: EdgeInsets.zero,
                                        tooltip: "Open",
                                        icon: Icon(
                                          Icons.open_in_new,
                                          size: 18,
                                          color: Colors.blue.shade700,
                                        ),
                                        onPressed: () => _openHistoryItem(item),
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: Colors.red.shade50,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: IconButton(
                                        constraints: const BoxConstraints(
                                          minWidth: 34,
                                          maxWidth: 34,
                                          minHeight: 34,
                                          maxHeight: 34,
                                        ),
                                        padding: EdgeInsets.zero,
                                        tooltip: "Remove",
                                        icon: Icon(
                                          Icons.delete_outline,
                                          size: 18,
                                          color: Colors.red.shade400,
                                        ),
                                        onPressed: () =>
                                            _deleteHistoryItem(item),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              onTap: () => _openHistoryItem(item),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String type, IconData icon) {
    final isSelected = selectedType == type;
    return GestureDetector(
      onTap: () => setState(() => selectedType = type),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? type == 'notes'
                  ? Colors.blue
                  : Colors.orange
              : Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isSelected ? 0.1 : 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected
                  ? Colors.white
                  : type == 'notes'
                      ? Colors.blue.shade700
                      : Colors.orange.shade700,
            ),
            const SizedBox(width: 8),
            Text(
              type == 'notes' ? 'Notes' : 'Videos',
              style: TextStyle(
                fontSize: 15,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? Colors.white : Colors.grey.shade800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
