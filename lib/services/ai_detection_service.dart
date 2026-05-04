import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:video_compress/video_compress.dart';

class AiDetectionResult {
  final bool isAiGenerated;
  final double aiScore;
  final String message;

  AiDetectionResult({
    required this.isAiGenerated,
    required this.aiScore,
    required this.message,
  });
}

class AiDetectionService {

  static const String _apiKey = "O/ZlORLwWUbuNtYkvuoqUA==";
  static const double _threshold = 0.7;

  // 🗜️ COMPRESS VIDEO BEFORE ANYTHING
  static Future<File> compressVideo(File videoFile) async {
    final originalMB = videoFile.lengthSync() / (1024 * 1024);
    print("📦 Original size: ${originalMB.toStringAsFixed(1)} MB");

    final MediaInfo? mediaInfo = await VideoCompress.compressVideo(
      videoFile.path,
      quality: VideoQuality.MediumQuality,
      deleteOrigin: false,
      includeAudio: true,
    );

    if (mediaInfo?.file == null) {
      print("⚠️ Compression failed, using original");
      return videoFile;
    }

    final compressedMB = mediaInfo!.file!.lengthSync() / (1024 * 1024);
    print("✅ Compressed size: ${compressedMB.toStringAsFixed(1)} MB");

    return mediaInfo.file!;
  }

  static Future<AiDetectionResult> analyzeVideo(File videoFile) async {
    try {

      // 🗜️ COMPRESS FIRST
      final compressedFile = await compressVideo(videoFile);

      // 🔒 FILE SIZE CHECK
      final fileSizeInMB = compressedFile.lengthSync() / (1024 * 1024);
      print("📏 Final size sent to Hive: ${fileSizeInMB.toStringAsFixed(1)} MB");
      if (fileSizeInMB > 10) {
        throw Exception("Video too large. Please use a video under 10MB.");
      }

      // 1️⃣ Convert video to base64
      final bytes = await compressedFile.readAsBytes();
      final base64Video = base64Encode(bytes);

      // 2️⃣ Custom prompt telling AI what to look for
      const prompt = """
You are an AI content detector. Analyze this video carefully.
Determine if this video was AI-generated (made by Sora, Runway, Pika, 
Kling or any AI video generator) or recorded by a real camera.

Respond ONLY in this exact JSON format with no extra text:
{
  "is_ai_generated": true or false,
  "confidence": 0.0 to 1.0,
  "reason": "brief explanation"
}
""";

      // 3️⃣ Send to Hive VLM
      final response = await http.post(
        Uri.parse('https://api.thehive.ai/api/v3/chat/completions'),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          "model": "hive/vision-language-model",
          "max_tokens": 200,
          "messages": [
            {
              "role": "user",
              "content": [
                {
                  "type": "text",
                  "text": prompt,
                },
                {
                  "type": "image_url",
                  "image_url": {
                    "url": "data:video/mp4;base64,$base64Video",
                  }
                }
              ]
            }
          ]
        }),
      ).timeout(
        const Duration(seconds: 60),
        onTimeout: () => throw Exception("Detection timed out. Try a shorter video."),
      );

      print("✅ Hive status: ${response.statusCode}");
      print("✅ Hive body: ${response.body}");

      if (response.statusCode == 200) {

        final data = jsonDecode(response.body);

        // 4️⃣ Get text from VLM response
        final String content = data['choices'][0]['message']['content'];
        print("✅ VLM content: $content");

        // 5️⃣ Clean and parse JSON from response
        final cleanJson = content
            .replaceAll('```json', '')
            .replaceAll('```', '')
            .trim();

        final result = jsonDecode(cleanJson);

        final bool isAi = result['is_ai_generated'] == true;
        final double confidence = (result['confidence'] as num).toDouble();
        final String reason = result['reason'] ?? '';
        final bool approved = isAi && confidence >= _threshold;

        return AiDetectionResult(
          isAiGenerated: approved,
          aiScore: confidence,
          message: approved
              ? "✅ AI video detected! (${(confidence * 100).toStringAsFixed(1)}%)\n$reason"
              : isAi
                  ? "❌ AI detected but confidence too low (${(confidence * 100).toStringAsFixed(1)}%). Try a clearer AI video."
                  : "❌ This looks like a real video. Only AI-generated videos allowed.\n$reason",
        );

      } else {

        print("❌ Hive error body: ${response.body}");
        throw Exception("Hive AI detection failed (${response.statusCode})");

      }

    } catch (e) {
      print("❌ Hive error: $e");
      throw Exception("Hive AI detection failed: $e");
    }
  }
}
