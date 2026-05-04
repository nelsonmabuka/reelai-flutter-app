import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../models/comment_model.dart';

class VideoModel {

  final String id;
  final String videoUrl;
  final String userId;
  final String username;
  final String caption;
  final String description;

  final DateTime createdAt;

  final bool isAiGenerated;

  int likes;
  bool isLiked;

  List<CommentModel> comments;

  VideoModel({
    required this.id,
    required this.videoUrl,
    required this.userId,
    required this.username,
    required this.caption,
    required this.description,
    required this.createdAt,
    required this.isAiGenerated,
    this.likes = 0,
    this.isLiked = false,
    List<CommentModel>? comments,
  }) : comments = comments ?? [];

  /// Convert Firestore data → VideoModel
  factory VideoModel.fromMap(String id, Map<String, dynamic> map) {

    return VideoModel(
      id: id,

      videoUrl: map['videoUrl'] ?? "",

      userId: map['userId'] ?? "",

      username: map['username'] ?? "",

      caption: map['caption'] ?? "",

      description: map['description'] ?? "",

      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),

      isAiGenerated: map['isAiGenerated'] ?? false,

      likes: map['likes'] ?? 0,

      isLiked: map['isLiked'] ?? false,

      comments: [],
    );
  }

  /// Convert VideoModel → Firestore map
  Map<String, dynamic> toMap() {

    return {

      "videoUrl": videoUrl,

      "userId": userId,

      "username": username,

      "caption": caption,

      "description": description,

      "likes": likes,

      "isLiked": isLiked,

      "isAiGenerated": isAiGenerated,

      "createdAt": Timestamp.fromDate(createdAt),

    };

  }
}