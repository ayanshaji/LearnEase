import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UploadsScreen extends StatefulWidget {
  const UploadsScreen({super.key});

  @override
  State<UploadsScreen> createState() => _UploadsScreenState();
}

class _UploadsScreenState extends State<UploadsScreen> {
  final supabase = Supabase.instance.client;

  final List<String> courses = const ["GK", "Maths", "Science", "English"];
  String selectedCourse = "GK";

  // notes | videos
  String selectedType = "notes";

  PlatformFile? pickedFile;
  bool isUploading = false;

  Future<void> pickFile() async {
    final res = await FilePicker.platform.pickFiles(
      withData: true, // bytes needed for uploadBinary
      type: FileType.custom,
      allowedExtensions: selectedType == "notes"
          ? ["pdf", "png", "jpg", "jpeg", "doc", "docx", "ppt", "pptx"]
          : ["mp4", "mov", "mkv", "avi", "webm"],
    );

    if (res == null || res.files.isEmpty) return;

    setState(() => pickedFile = res.files.first);
  }

  Future<void> uploadFile() async {
    if (pickedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please pick a file first")),
      );
      return;
    }

    final Uint8List? bytes = pickedFile!.bytes;
    if (bytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("File bytes not found")),
      );
      return;
    }

    setState(() => isUploading = true);

    try {
      final bucket = selectedType; // "notes" or "videos"
      final filePath = "$selectedCourse/${pickedFile!.name}";

      await supabase.storage.from(bucket).uploadBinary(
            filePath,
            bytes,
            fileOptions: const FileOptions(upsert: true),
          );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Uploaded to $bucket/$filePath ✅"),
          backgroundColor: Colors.green[800],
          behavior: SnackBarBehavior.floating,
        ),
      );

      setState(() => pickedFile = null);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Upload failed: $e"),
          backgroundColor: Colors.red[800],
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      setState(() => isUploading = false);
    }
  }

  Widget _courseChip(String course) {
    final selected = selectedCourse == course;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: FilterChip(
        label: Text(
          course,
          style: TextStyle(
            color: selected ? Colors.white : Colors.white70,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        selected: selected,
        onSelected: (_) {
          setState(() {
            selectedCourse = course;
          });
        },
        backgroundColor: const Color(0xFF1A1D21),
        selectedColor: Colors.blue[800],
        checkmarkColor: Colors.white,
        side: BorderSide(
          color: selected ? Colors.blue[300]! : const Color(0xFF2D3339),
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: selected ? 2 : 0,
        showCheckmark: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1113),
      appBar: AppBar(
  title: const Text(
    "Uploads",
    style: TextStyle(
      fontWeight: FontWeight.w700,
      letterSpacing: 0.5,
    ),
  ),
  centerTitle: true,
  backgroundColor: const Color(0xFF1A1D21),
  elevation: 2,
  shadowColor: Colors.black.withOpacity(0.3),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(
      bottom: Radius.circular(0),
    ),
  ),
  leading: IconButton(
    icon: const Icon(Icons.arrow_back_ios_new_rounded), // Or Icons.arrow_back
    color: const Color.fromARGB(255, 229, 231, 233), // Your desired color
    onPressed: () => Navigator.of(context).pop(),
  ),
),


      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1D21),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.folder_open_rounded,
                          color: Colors.blue[300],
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          "Upload to Course",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Select a course to upload your files",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Course selection
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: courses.map(_courseChip).toList(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Content Type Section
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1D21),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          selectedType == "notes"
                              ? Icons.description_rounded
                              : Icons.videocam_rounded,
                          color: Colors.blue[300],
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          "Content Type",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Notes / Videos toggle
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selectedType == "notes"
                                    ? Colors.blue[800]!
                                    : const Color(0xFF2D3339),
                                width: 2,
                              ),
                            ),
                            child: Material(
                              color: selectedType == "notes"
                                  ? Colors.blue[800]
                                  : const Color(0xFF1A1D21),
                              borderRadius: BorderRadius.circular(10),
                              child: InkWell(
                                onTap: () => setState(() {
                                  selectedType = "notes";
                                  pickedFile = null;
                                }),
                                borderRadius: BorderRadius.circular(10),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 16,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.description_rounded,
                                        color: selectedType == "notes"
                                            ? Colors.white
                                            : Colors.white70,
                                        size: 22,
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        "Notes",
                                        style: TextStyle(
                                          color: selectedType == "notes"
                                              ? Colors.white
                                              : Colors.white70,
                                          fontSize: 16,
                                          fontWeight: selectedType == "notes"
                                              ? FontWeight.w600
                                              : FontWeight.normal,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selectedType == "videos"
                                    ? Colors.blue[800]!
                                    : const Color(0xFF2D3339),
                                width: 2,
                              ),
                            ),
                            child: Material(
                              color: selectedType == "videos"
                                  ? Colors.blue[800]
                                  : const Color(0xFF1A1D21),
                              borderRadius: BorderRadius.circular(10),
                              child: InkWell(
                                onTap: () => setState(() {
                                  selectedType = "videos";
                                  pickedFile = null;
                                }),
                                borderRadius: BorderRadius.circular(10),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 16,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.videocam_rounded,
                                        color: selectedType == "videos"
                                            ? Colors.white
                                            : Colors.white70,
                                        size: 22,
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        "Videos",
                                        style: TextStyle(
                                          color: selectedType == "videos"
                                              ? Colors.white
                                              : Colors.white70,
                                          fontSize: 16,
                                          fontWeight: selectedType == "videos"
                                              ? FontWeight.w600
                                              : FontWeight.normal,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // File Selection Section
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1D21),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.attach_file_rounded,
                          color: Colors.blue[300],
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          "File Selection",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Selected file display
                    if (pickedFile != null)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.green[900]!.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.green[800]!,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              color: Colors.green[400],
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    pickedFile!.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${(pickedFile!.size / 1024 / 1024).toStringAsFixed(2)} MB",
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.6),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => setState(() => pickedFile = null),
                              icon: Icon(
                                Icons.close_rounded,
                                color: Colors.red[300],
                                size: 20,
                              ),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 16),

                    // Pick file button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: isUploading ? null : pickFile,
                        icon: Icon(
                          pickedFile == null
                              ? Icons.attach_file_rounded
                              : Icons.repeat_rounded,
                          size: 22,
                        ),
                        label: Text(
                          pickedFile == null
                              ? "Select File"
                              : "Change File",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[800],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 3,
                          shadowColor: Colors.blue[900]?.withOpacity(0.5),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),
                    Text(
                      selectedType == "notes"
                          ? "Supported: PDF, Images, DOC, PPT"
                          : "Supported: MP4, MOV, MKV, AVI, WEBM",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Upload button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isUploading || pickedFile == null
                      ? null
                      : uploadFile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: pickedFile == null
                        ? Colors.grey[800]
                        : Colors.blue[700],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 4,
                    shadowColor: Colors.blue[900]?.withOpacity(0.4),
                  ),
                  child: isUploading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: Colors.white,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.cloud_upload_rounded,
                              size: 24,
                              color: pickedFile == null
                                  ? Colors.white70
                                  : Colors.white,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              pickedFile == null
                                  ? "Select a file to upload"
                                  : "Upload to $selectedCourse",
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 20),

              // Info Section
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue[900]!.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.blue[800]!.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: Colors.blue[300],
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "Files will be saved to: $selectedType/$selectedCourse/",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}