import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class AiScreen extends StatefulWidget {
  const AiScreen({super.key});

  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> messages = [];
  bool _isTyping = false; // To trigger the animation

  // Theme Colors
  final Color bgDark = const Color(0xFF0F172A); // Midnight Navy
  final Color surfaceDark = const Color(0xFF1E293B); // Slate Blue
  final Color accentCyan = const Color(0xFF06B6D4); // Bright Cyan

  void sendMessage() async {
    if (_controller.text.trim().isEmpty) return;
    final userText = _controller.text.trim();

    setState(() {
      messages.add({"sender": "user", "text": userText});
      _isTyping = true; // Show animation
    });
    _controller.clear();

    // Mock delay for AI thinking
    await Future.delayed(const Duration(milliseconds: 1500));

    setState(() {
      _isTyping = false;
      final aiReply = mockAiResponse(userText);
      messages.add({"sender": "ai", "text": aiReply});
    });
  } // ✅ FIX: missing closing brace was causing errors

  Future<void> pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['txt', 'pdf'],
    );

    if (result != null) {
      final fileName = result.files.single.name;
      setState(() {
        messages.add({"sender": "user", "text": "📄 Uploaded file: $fileName"});
        _isTyping = true;
      });

      await Future.delayed(const Duration(milliseconds: 2000));

      setState(() {
        _isTyping = false;
        messages.add({"sender": "ai", "text": mockAiResponseForFile(fileName)});
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white, // ✅ white back icon
            size: 20,
          ),
          onPressed: () => Navigator.pop(context), // ✅ back navigation
        ),
        title: const Text(
          "Learn Ease AI",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: bgDark,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.white10, height: 1),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              itemCount: messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (_isTyping && index == messages.length) {
                  return _buildTypingIndicator();
                }

                final msg = messages[index];
                final isUser = msg["sender"] == "user";

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Row(
                    mainAxisAlignment:
                        isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!isUser) ...[
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: accentCyan.withOpacity(0.2),
                          child: Icon(Icons.bolt, size: 18, color: accentCyan),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: isUser ? accentCyan : surfaceDark,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(16),
                              topRight: const Radius.circular(16),
                              bottomLeft: Radius.circular(isUser ? 16 : 4),
                              bottomRight: Radius.circular(isUser ? 4 : 16),
                            ),
                          ),
                          child: Text(
                            msg["text"]!,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                height: 1.4),
                          ),
                        ),
                      ),
                      if (isUser) const SizedBox(width: 8),
                    ],
                  ),
                );
              },
            ),
          ),

          // MODERN DARK INPUT BAR
          Container(
            padding:
                const EdgeInsets.only(left: 8, right: 8, bottom: 30, top: 10),
            decoration: BoxDecoration(
              color: bgDark,
              border: const Border(top: BorderSide(color: Colors.white10)),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.attach_file, color: Colors.white54),
                  onPressed: pickFile,
                ),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: surfaceDark,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: TextField(
                      controller: _controller,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: "Ask Learn Ease AI...",
                        hintStyle: TextStyle(color: Colors.white38),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: sendMessage,
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: accentCyan,
                    child: const Icon(Icons.send_rounded,
                        color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Bouncing Dot Animation Widget
  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(left: 40, bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: surfaceDark,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const TypingDots(),
      ),
    );
  }
}

// Sub-widget for the dot animation
class TypingDots extends StatefulWidget {
  const TypingDots({super.key});
  @override
  State<TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<TypingDots> with TickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        return FadeTransition(
          opacity: CurvedAnimation(
              parent: _controller,
              curve: Interval(i * 0.2, 1.0, curve: Curves.easeIn)),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            height: 6,
            width: 6,
            decoration: const BoxDecoration(
                color: Color.fromARGB(255, 5, 100, 155),
                shape: BoxShape.circle),
          ),
        );
      }),
    );
  }
}

/// ✅ NEW: Mock reply based on uploaded file name (5–6 files)
String mockAiResponseForFile(String fileName) {
  final name = fileName.toLowerCase();

  // 1) Maths
  if (name.contains("math") ||
      name.contains("algebra") ||
      name.contains("trigo")) {
    return"📘 *Introduction to Mathematics*\n"
       "• Mathematics is the study of numbers, shapes, patterns, and logical thinking\n"
       "• It helps us count, measure, calculate, compare, and solve problems\n"
       "• Mathematics is used in daily life, science, engineering, and computers\n\n"
       
       "🔢 *Basic Concepts of Mathematics*\n"
       "• Numbers are used to count and measure quantities\n"
       "• Types of numbers: Natural, Whole, Integers, Fractions, Decimals\n\n"
       
       "➕ *Basic Arithmetic Operations*\n"
       "• Addition: Combining numbers (Example: 2 + 3 = 5)\n"
       "• Subtraction: Finding the difference (Example: 5 − 2 = 3)\n"
       "• Multiplication: Repeated addition (Example: 4 × 3 = 12)\n"
       "• Division: Equal sharing (Example: 12 ÷ 3 = 4)\n\n"
       
       "📐 *Fractions and Decimals*\n"
       "• Fractions represent parts of a whole (Example: 1/2, 3/4)\n"
       "• Decimals are another way to write fractions (Example: 1/2 = 0.5)\n\n"
       
       "📏 *Geometry Basics*\n"
       "• Geometry deals with shapes and sizes\n"
       "• Common shapes: Circle, Square, Rectangle, Triangle\n"
       "• Shapes have properties like sides, corners, and area\n\n"
       
       "⏱ *Measurement*\n"
       "• Length: meter, centimeter\n"
       "• Weight: kilogram, gram\n"
       "• Time: seconds, minutes, hours\n\n"
       
       "✏️ *Basic Algebra*\n"
       "• Algebra uses letters to represent unknown values\n"
       "• Example: x + 2 = 5, then x = 3\n\n"
       
       "⭐ *Importance of Mathematics*\n"
       "• Improves logical thinking and problem-solving skills\n"
       "• Essential for science, technology, and programming\n"
       "• Helps in making accurate daily-life decisions\n\n"
       
       "🧾 *Conclusion*\n"
       "• Mathematics starts with simple calculations and grows into advanced topics\n"
       "• Strong basics are important for higher studies and real-life applications\n"
       "• Regular practice helps in mastering mathematical concepts";
  }

  // 2) Science
  if (name.contains("science") ||
      name.contains("physics") ||
      name.contains("chem")) {
    return "🔬 *Science Notes Summary*\n"
        "• Explains core concepts with examples\n"
        "• Key topics: Motion, Energy, Basic reactions\n"
        "• Remember: Definitions + diagrams\n\n"
        "⭐ Important Focus Areas:\n"
        "• Diagrams & labels\n"
        "• Key definitions\n"
        "• Numericals (if physics)";
  }

  // 3) English
  if (name.contains("english") ||
      name.contains("grammar") ||
      name.contains("essay")) {
    return "📗 *English Notes Summary*\n"
        "• Focus on Grammar rules and writing\n"
        "• Key topics: Tenses, Parts of speech, Vocabulary\n"
        "• Improve: 5 new words daily\n\n"
        "⭐ Important Focus Areas:\n"
        "• Grammar rules\n"
        "• Synonyms/Antonyms\n"
        "• Writing formats";
  }

  // 4) GK
  if (name.contains("gk") ||
      name.contains("general") ||
      name.contains("current")) {
    return "📰 *GK Summary*\n"
        "• Mix of static GK + current affairs\n"
        "• Key topics: India, World, Awards, Sports\n"
        "• Revise in short points daily\n\n"
        "⭐ Important Focus Areas:\n"
        "• Dates & events\n"
        "• Capitals/Currencies\n"
        "• Recent awards";
  }

  // 5) DBMS / SQL
  if (name.contains("dbms") || name.contains("sql") || name.contains("database")) {
    return "🗄️ *DBMS / SQL Summary*\n"
        "• Explains DB basics and SQL queries\n"
        "• Key topics: Keys, Normalization, Joins\n"
        "• Practice: SELECT, WHERE, JOIN queries\n\n"
        "⭐ Important Focus Areas:\n"
        "• Primary/Foreign keys\n"
        "• Normal forms\n"
        "• Joins differences";
  }

  // 6) DSA
  if (name.contains("dsa") ||
      name.contains("data structure") ||
      name.contains("algorithm")) {
    return "🧠 *DSA Summary*\n"
        "• Covers core data structures & algorithms\n"
        "• Key topics: Arrays, Stack/Queue, Trees\n"
        "• Must do: Time complexity basics\n\n"
        "⭐ Important Focus Areas:\n"
        "• Big-O\n"
        "• Tree traversals\n"
        "• Sorting + Searching";
  }

  // ✅ Default if file name doesn't match
  return "📄 *File received: $fileName*\n"
      "I couldn’t detect a known mock category from this file name.\n\n"
      "⭐ Tip: Rename like `math_notes.pdf`, `science_unit1.pdf`, `dbms_sql.pdf` etc.";
}

String mockAiResponse(String text) {
  if (text.trim().isEmpty) return "⚠️ No readable content found.";
  final sentences = text
      .replaceAll('\n', ' ')
      .split('.')
      .where((s) => s.trim().isNotEmpty)
      .toList();
  final summaryPoints = sentences.take(5).toList();
  String response = " Summary:\n";
  for (int i = 0; i < summaryPoints.length; i++) {
    response += "• ${summaryPoints[i].trim()}.\n";
  }
  response += "\n⭐ Important Focus Areas:\n• Definitions and keywords\n• Exam-oriented topics";
  return response;
}