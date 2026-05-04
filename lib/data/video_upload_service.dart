import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/ai_detection_service.dart';

class VideoUploadService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final String cloudName = "drob4x46l";
  final String uploadPreset = "unsigned_preset";

  Future<void> uploadVideo({
    required File videoFile,
    required String caption,
    required String description,
    required String userId,
    required String username,
  }) async {
    /// STEP 1: AI DETECTION

    //bool isAi = await AiDetectionService.detectAiVideo(videoFile);
    // NEW - correct method name
    AiDetectionResult result = await AiDetectionService.analyzeVideo(videoFile);
    bool isAi = result.isAiGenerated;

    if (!isAi) {
      throw Exception("Upload rejected. Only AI generated videos allowed.");
    }

    /// STEP 2: Upload video to Cloudinary

    final uri = Uri.parse(
      "https://api.cloudinary.com/v1_1/$cloudName/video/upload",
    );

    var request = http.MultipartRequest("POST", uri);

    request.fields["upload_preset"] = uploadPreset;

    request.files.add(
      await http.MultipartFile.fromPath("file", videoFile.path),
    );

    var response = await request.send();

    if (response.statusCode != 200) {
      throw Exception("Video upload failed");
    }

    final responseData = await response.stream.bytesToString();
    final data = jsonDecode(responseData);

    String videoUrl = data["secure_url"];

    /// STEP 3: Save video in Firestore

    await _firestore.collection("videos").add({
      "userId": userId,
      "username": username,
      "caption": caption,
      "description": description,
      "videoUrl": videoUrl,
      "likes": 0,
      "comments": 0,
      "isAiGenerated": true,
      "createdAt": Timestamp.now(),
    });
  }
}
