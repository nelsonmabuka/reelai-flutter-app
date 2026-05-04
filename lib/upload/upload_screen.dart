import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/constants/app_colors.dart';
import '../data/video_upload_service.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final ImagePicker _picker = ImagePicker();
  final VideoUploadService _uploadService = VideoUploadService();

  File? _videoFile;

  final TextEditingController _captionController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  bool _isUploading = false;

  /// PICK VIDEO
  Future<void> pickVideo() async {
    final picked = await _picker.pickVideo(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        _videoFile = File(picked.path);
      });
    }
  }

  /// UPLOAD VIDEO
  Future<void> uploadVideo() async {
    if (_videoFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a video first")),
      );

      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      await _uploadService.uploadVideo(
        videoFile: _videoFile!,
        caption: _captionController.text,
        description: _descriptionController.text,
        userId: "testUser",
        username: "Nelson",
      );

      /// SUCCESS MESSAGE

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("AI Video uploaded successfully")),
      );

      setState(() {
        _videoFile = null;
        _captionController.clear();
        _descriptionController.clear();
      });
    } catch (e) {
      /// ERROR MESSAGE (AI rejection OR upload failure)

      print("UPLOAD ERROR: $e");

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }

    setState(() {
      _isUploading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: const Text("Upload Video"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            /// VIDEO PICKER
            GestureDetector(
              onTap: pickVideo,

              child: Container(
                height: 180,
                width: double.infinity,

                decoration: BoxDecoration(
                  color: AppColors.grey.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary, width: 2),
                ),

                child: Center(
                  child: _videoFile == null
                      ? const Text(
                          "Tap to select video",
                          style: TextStyle(fontSize: 16),
                        )
                      : const Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 50,
                        ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// CAPTION FIELD
            TextField(
              controller: _captionController,

              decoration: const InputDecoration(
                labelText: "Caption",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            /// DESCRIPTION FIELD
            TextField(
              controller: _descriptionController,

              decoration: const InputDecoration(
                labelText: "Description",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 30),

            /// UPLOAD BUTTON
            SizedBox(
              width: double.infinity,
              height: 50,

              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),

                onPressed: _isUploading ? null : uploadVideo,

                child: _isUploading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Upload Video",
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
