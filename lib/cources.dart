import 'package:flutter/material.dart';
import 'package:learnease/course_detail.dart';

class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0C0E),
      appBar: AppBar(

        leading: IconButton(
    icon: const Icon(
      Icons.arrow_back_ios_new_rounded,
      color: Colors.white, // ✅ white back icon
      size: 20,
    ),
    onPressed: () => Navigator.pop(context), // ✅ back navigation
  ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFF6C5CE7).withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: Color(0xFF6C5CE7),
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              "Learning Modules",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.3,
                color: Colors.white,
              ),
            ),
          ],
        ),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 60,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF1A1F24).withOpacity(0.95),
                const Color(0xFF0F1419).withOpacity(0.98),
              ],
            ),
            border: Border(
              bottom: BorderSide(
                color: Colors.grey.shade800.withOpacity(0.3),
                width: 1,
              ),
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF0A0C0E),
              const Color(0xFF12161A),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Compact header
              Container(
                margin: const EdgeInsets.only(bottom: 16, left: 2),
                child: Row(
                  children: [
                    Container(
                      width: 2,
                      height: 10,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)],
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      "Available Courses",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C5CE7).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF6C5CE7).withOpacity(0.3),
                        ),
                      ),
                      child: const Text(
                        "4",
                        style: TextStyle(
                          color: Color(0xFFA29BFE),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ✅ Smaller grid
              Expanded(
                child: GridView.count(
                    crossAxisCount: 4,          // ✅ two per row
  crossAxisSpacing: 8,        // ⬇ tighter horizontally
  mainAxisSpacing: 12,        // ⬇ tighter vertically
  childAspectRatio: 1.25,
                  physics: const BouncingScrollPhysics(
                    decelerationRate: ScrollDecelerationRate.fast,
                  ),
                  children: [
                    CourseContainer(
                      title: "General Knowledge",
                      subtitle: "World Wonders",
                      shortTitle: "GK",
                      image:
                          "https://images.unsplash.com/photo-1526367790999-0150786686a2?q=80&w=400",
                      color: const Color(0xFF6C5CE7),
                      gradientColors: const [
                        Color(0xFF6C5CE7),
                        Color(0xFF8B7BF9)
                      ],
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const CourseDetailScreen(course: "GK"),
                        ),
                      ),
                    ),
                    CourseContainer(
                      title: "Mathematics",
                      subtitle: "Logic & Algebra",
                      shortTitle: "Maths",
                      image:
                          "https://images.unsplash.com/photo-1509228468518-180dd48a5791?q=80&w=400",
                      color: const Color(0xFF00B894),
                      gradientColors: const [
                        Color(0xFF00B894),
                        Color(0xFF55EFC4)
                      ],
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const CourseDetailScreen(course: "Maths"),
                        ),
                      ),
                    ),
                    CourseContainer(
                      title: "Science",
                      subtitle: "The Universe",
                      shortTitle: "Science",
                      image:
                          "https://images.unsplash.com/photo-1451187580459-43490279c0fa?q=80&w=400",
                      color: const Color(0xFF0984E3),
                      gradientColors: const [
                        Color(0xFF0984E3),
                        Color(0xFF74B9FF)
                      ],
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const CourseDetailScreen(course: "Science"),
                        ),
                      ),
                    ),
                    CourseContainer(
                      title: "English",
                      subtitle: "Literature",
                      shortTitle: "English",
                      image:
                          "https://images.unsplash.com/photo-1456513080510-7bf3a84b82f8?q=80&w=400",
                      color: const Color(0xFFE84342),
                      gradientColors: const [
                        Color(0xFFE84342),
                        Color(0xFFFF7675)
                      ],
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const CourseDetailScreen(course: "English"),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 4),
              Center(
                child: Text(
                  "← Swipe →",
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

// ✅ CourseContainer code stays EXACTLY same as yours (no styling changes)
class CourseContainer extends StatefulWidget {
  final String title;
  final String subtitle;
  final String shortTitle;
  final String image;
  final Color color;
  final List<Color> gradientColors;
  final VoidCallback onTap;

  const CourseContainer({
    super.key,
    required this.title,
    required this.subtitle,
    required this.shortTitle,
    required this.image,
    required this.color,
    required this.gradientColors,
    required this.onTap,
  });

  @override
  State<CourseContainer> createState() => _CourseContainerState();
}

class _CourseContainerState extends State<CourseContainer> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          transform: _isHovered
              ? (Matrix4.identity()..translate(0, -4, 0)..scale(1.01))
              : Matrix4.identity(),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(_isHovered ? 0.3 : 0.15),
                blurRadius: _isHovered ? 12 : 8,
                offset: Offset(0, _isHovered ? 6 : 3),
                spreadRadius: _isHovered ? 1 : 0,
              ),
            ],
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              image: DecorationImage(
                image: NetworkImage(widget.image),
                fit: BoxFit.cover,
              ),
            ),
            child: Stack(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(_isHovered ? 0.2 : 0.1),
                        Colors.black.withOpacity(_isHovered ? 0.9 : 0.8),
                      ],
                    ),
                  ),
                ),
                if (_isHovered)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: widget.color.withOpacity(0.4),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        height: _isHovered ? 4 : 3,
                        width: _isHovered ? 30 : 24,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: widget.gradientColors),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.shortTitle,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: _isHovered ? 18 : 16,
                                fontWeight:
                                    _isHovered ? FontWeight.bold : FontWeight.w600,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                          if (_isHovered)
                            TweenAnimationBuilder(
                              duration: const Duration(milliseconds: 250),
                              tween: Tween<double>(begin: 0, end: 1),
                              curve: Curves.easeOutBack,
                              builder: (context, double value, child) {
                                return Transform.scale(
                                  scale: value,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      Icons.arrow_forward_rounded,
                                      color: widget.color,
                                      size: 12,
                                    ),
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _isHovered ? widget.title : widget.subtitle,
                        style: TextStyle(
                          color: Colors.white.withOpacity(_isHovered ? 0.9 : 0.7),
                          fontSize: _isHovered ? 12 : 11,
                          fontWeight:
                              _isHovered ? FontWeight.w500 : FontWeight.normal,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _isHovered
                          ? widget.color.withOpacity(0.9)
                          : Colors.black.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _isHovered
                            ? Colors.white.withOpacity(0.2)
                            : Colors.transparent,
                        width: 0.5,
                      ),
                    ),
                    child: Text(
                      widget.shortTitle,
                      style: TextStyle(
                        color: _isHovered ? Colors.white : Colors.grey.shade300,
                        fontSize: 9,
                        fontWeight:
                            _isHovered ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
