import 'dart:ui';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:flutter/material.dart';
import 'package:learnease/admin_login.dart';
import 'package:learnease/dashboard.dart';
import 'package:learnease/feedback.dart';
import 'package:learnease/manage%20_notes.dart';
import 'package:learnease/manage_videos.dart';
import 'package:learnease/uploads.dart';
import 'package:learnease/user_analytics.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;
  int _hoveredIndex = -1;

  final List<Widget> _pages = [
  const DashboardScreen(),
   const UploadsScreen(),
  
  const ManageNotesScreen(initialCourse: "GK"), // ✅ open manage notes page
  const ManageVideosScreen(initialCourse: "GK"),
 
  const UserAnalyticsScreen(),

  const FeedbackScreen(),
];

  final List<String> _titles = [
    "Overview",
    "Uploads",
    "Notes",
    "Videos",
    "Analytics",
    "Feedbacks",
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1113),
      body: Row(
        children: [
          // Always Open Sidebar
          Container(
            width: 280, // Fixed width for sidebar
            color: const Color(0xFF14171A),
            child: Column(
              children: [
                // Logo/Header Section
                Container(
                  height: 160,
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Colors.white10)),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white10),
                          ),
                          child: const Icon(
                            Icons.admin_panel_settings,
                            color: Colors.white,
                            size: 40,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'LearnEase Admin',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'v1.0.4',
                          style: TextStyle(color: Colors.white24, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
                
                // Navigation Items
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                    children: [
                      _buildSidebarItem(Icons.dashboard_rounded, 'Dashboard', 0),
                      const SizedBox(height: 4),

                       _buildSidebarItem(Icons.dashboard_rounded, 'Uploads', 1),
                      const SizedBox(height: 4),

                      _buildSidebarItem(Icons.note_alt_rounded, 'Manage Notes', 2),
                      const SizedBox(height: 4),
                      _buildSidebarItem(
                        Icons.video_library_rounded,
                        'Manage Videos',
                        3,
                      ),

                     
                      const SizedBox(height: 4),
                      _buildSidebarItem(Icons.analytics_rounded, 'User Analytics', 4),
                      const SizedBox(height: 4),
                      _buildSidebarItem(Icons.feedback_rounded, 'Feedbacks', 5),
                    ],
                  ),
                ),
                
                // User/Logout Section (optional)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: Colors.white10)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person,
                          color: Colors.white70,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Admin User',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'admin@learnease.com',
                              style: TextStyle(
                                color: Colors.white38,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () async {

                            await fb_auth.FirebaseAuth.instance.signOut();
                              Navigator.pushReplacement(
                                  context,
                                    MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
                                  );
                        },
                        icon: const Icon(
                          Icons.logout,
                          color: Colors.white38,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Main Content Area
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topLeft,
                  radius: 1.5,
                  colors: [const Color(0xFF1A1D21), const Color(0xFF0F1113)],
                ),
              ),
              child: Column(
                children: [
                  // AppBar (now inside the content area)
                  Container(
                    height: 70,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.3),
                      border: const Border(bottom: BorderSide(color: Colors.white10)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _titles[_selectedIndex],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white10),
                          ),
                          child: const Icon(
                            Icons.notifications_none,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Main Content
                  Expanded(
                    child: SafeArea(
                      top: false,
                      child: _pages[_selectedIndex],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(IconData icon, String title, int index) {
    bool isSelected = _selectedIndex == index;
    bool isHovered = _hoveredIndex == index;
    
    final aquaticBlue = const Color(0xFF00BCD4);
    final lightAquaticBlue = const Color(0xFF80DEEA);
    
    return MouseRegion(
      onEnter: (_) => setState(() => _hoveredIndex = index),
      onExit: (_) => setState(() => _hoveredIndex = -1),
      child: GestureDetector(
        onTap: () => _onItemTapped(index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          margin: const EdgeInsets.only(bottom: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: isSelected 
              ? aquaticBlue.withOpacity(0.15)
              : isHovered
                ? aquaticBlue.withOpacity(0.08)
                : Colors.transparent,
            border: isSelected
              ? Border.all(color: lightAquaticBlue.withOpacity(0.3), width: 1.5)
              : isHovered
                ? Border.all(color: lightAquaticBlue.withOpacity(0.2), width: 1)
                : null,
          ),
          child: Row(
            children: [
              Icon(
                icon, 
                size: 24,
                color: isSelected 
                  ? lightAquaticBlue
                  : isHovered
                    ? lightAquaticBlue.withOpacity(0.8)
                    : Colors.white60,
              ),
              const SizedBox(width: 16),
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  color: isSelected 
                    ? lightAquaticBlue
                    : isHovered
                      ? lightAquaticBlue.withOpacity(0.9)
                      : Colors.white60,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              if (isSelected) ...[
                const Spacer(),
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: lightAquaticBlue,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// --- Dashboard Overview Section ---

class DashboardOverviewSection extends StatelessWidget {
  const DashboardOverviewSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Welcome back,",
                style: TextStyle(color: Colors.white60, fontSize: 14),
              ),
              Text(
                "Admin Overview",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.0,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: const [
              _StatCard(
                title: "Total Users",
                value: "1,234",
                icon: Icons.people_rounded,
                color: Color(0xFF4361EE),
                gradient: [Color(0xFF4361EE), Color(0xFF3A56D4)],
              ),
              _StatCard(
                title: "Active Today",
                value: "856",
                icon: Icons.bolt_rounded,
                color: Color(0xFF06D6A0),
                gradient: [Color(0xFF06D6A0), Color(0xFF05C793)],
              ),
              _StatCard(
                title: "Total Notes",
                value: "567",
                icon: Icons.note_alt_rounded,
                color: Color(0xFFF9A826),
                gradient: [Color(0xFFF9A826), Color(0xFFF8961E)],
              ),
              _StatCard(
                title: "New Videos",
                value: "89",
                icon: Icons.video_library_rounded,
                color: Color(0xFFEF476F),
                gradient: [Color(0xFFEF476F), Color(0xFFD62828)],
              ),
            ],
          ),
          const SizedBox(height: 25),
          _buildActivityCard(),
        ],
      ),
    );
  }

  Widget _buildActivityCard() {
    return _GlassContainer(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Recent Activity",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Icon(Icons.more_horiz, color: Colors.white38, size: 20),
              ],
            ),
            const SizedBox(height: 16),
            _buildActivityItem(
              Icons.trending_up,
              "Server Traffic",
              "12% increase from yesterday",
              const Color(0xFF4361EE),
            ),
            const Divider(color: Colors.white10, height: 20),
            _buildActivityItem(
              Icons.cloud_upload_outlined,
              "Storage Usage",
              "64.2 GB of 100 GB used",
              const Color(0xFFF9A826),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(
    IconData icon,
    String title,
    String sub,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              sub,
              style: const TextStyle(color: Colors.white38, fontSize: 11),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final List<Color> gradient;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassContainer(
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: gradient),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: Colors.white, size: 18),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white38,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassContainer extends StatelessWidget {
  final Widget child;
  const _GlassContainer({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: child,
        ),
      ),
    );
  }
}

// --- Placeholder Sections (Themed) ---

class ManageNotesSection extends StatelessWidget {
  const ManageNotesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return _SectionBase(
      icon: Icons.note_alt_rounded,
      title: "Manage Notes",
      subtitle: "Update and curate school materials",
      color: const Color(0xFFF9A826),
      children: [
        _buildActionTile(Icons.upload_file_rounded, "Upload New Note"),
        const SizedBox(height: 8),
        _buildActionTile(Icons.edit_note_rounded, "Edit Library"),
        const SizedBox(height: 8),
        _buildActionTile(Icons.auto_delete_rounded, "Recent Trash"),
      ],
    );
  }

  Widget _buildActionTile(IconData icon, String title) {
    return _GlassContainer(
      child: ListTile(
        leading: Icon(icon, color: Colors.white70, size: 20),
        title: Text(title, 
          style: const TextStyle(color: Colors.white, fontSize: 14)),
        trailing: const Icon(Icons.chevron_right, color: Colors.white24, size: 18),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minLeadingWidth: 30,
      ),
    );
  }
}

class ManageVideosSection extends StatelessWidget {
  const ManageVideosSection({super.key});

  @override
  Widget build(BuildContext context) {
    return _SectionBase(
      icon: Icons.video_library_rounded,
      title: "Video Library",
      subtitle: "Streaming content management",
      color: const Color(0xFFEF476F),
      children: [
        const Center(
          child: Text(
            "Video content placeholder",
            style: TextStyle(color: Colors.white38, fontSize: 13),
          ),
        ),
      ],
    );
  }
}

class UserAnalyticsSection extends StatelessWidget {
  const UserAnalyticsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return _SectionBase(
      icon: Icons.insights_rounded,
      title: "Deep Insights",
      subtitle: "User retention and growth metrics",
      color: const Color(0xFF7209B7),
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.2,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _miniStat("Active", "84%", Colors.green),
            _miniStat("Dropoff", "4%", Colors.red),
            _miniStat("Direct", "12k", Colors.blue),
            _miniStat("Referral", "3k", Colors.purple),
          ],
        ),
      ],
    );
  }

  Widget _miniStat(String label, String val, Color color) {
    return _GlassContainer(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            val,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: Colors.white38, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class FeedbacksSection extends StatelessWidget {
  const FeedbacksSection({super.key});

  @override
  Widget build(BuildContext context) {
    return _SectionBase(
      icon: Icons.forum_rounded,
      title: "User Feedbacks",
      subtitle: "Messages and report logs",
      color: const Color(0xFF06D6A0),
      children: [
        const Center(
          child: Text(
            "No new feedbacks today.",
            style: TextStyle(color: Colors.white38, fontSize: 13),
          ),
        ),
      ],
    );
  }
}

class _SectionBase extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final List<Widget> children;

  const _SectionBase({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }
}