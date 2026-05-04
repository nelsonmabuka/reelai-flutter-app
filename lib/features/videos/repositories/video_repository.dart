import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ai_video_social/features/videos/models/video_model.dart';

class VideoRepository {

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// STREAM ALL VIDEOS (FEED)

  Stream<List<VideoModel>> getVideos() {

    return _firestore
        .collection('videos')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {

      return snapshot.docs.map((doc) {

        final data = doc.data();

        return VideoModel.fromMap(
          doc.id,
          data,
        );

      }).toList();

    });

  }

  /// GET VIDEOS BY USER (PROFILE)

  Stream<List<VideoModel>> getVideosByUser(String userId) {

    return _firestore
        .collection('videos')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {

      return snapshot.docs.map((doc) {

        final data = doc.data();

        return VideoModel.fromMap(
          doc.id,
          data,
        );

      }).toList();

    });

  }

}