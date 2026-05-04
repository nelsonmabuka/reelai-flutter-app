import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../features/videos/models/video_model.dart';
import '../core/constants/app_colors.dart';
import '../features/comments/comments_bottom_sheet.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.black,

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("videos")
            .orderBy("createdAt", descending: true)
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          final videos = docs.map((doc) =>
              VideoModel.fromMap(
                doc.id,
                doc.data() as Map<String, dynamic>,
              )).toList();

          return PageView.builder(
            scrollDirection: Axis.vertical,
            itemCount: videos.length,

            itemBuilder: (context, index) {
              return VideoPlayerItem(video: videos[index]);
            },
          );
        },
      ),
    );
  }
}

class VideoPlayerItem extends StatefulWidget {

  final VideoModel video;

  const VideoPlayerItem({super.key, required this.video});

  @override
  State<VideoPlayerItem> createState() => _VideoPlayerItemState();
}

class _VideoPlayerItemState extends State<VideoPlayerItem> {

  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();

    _controller = VideoPlayerController.network(widget.video.videoUrl)
      ..initialize().then((_) {
        setState(() {});
        _controller.play();
        _controller.setLooping(true);
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> toggleLike() async {

    final userId = FirebaseAuth.instance.currentUser!.uid;

    final likeRef = FirebaseFirestore.instance
        .collection("videos")
        .doc(widget.video.id)
        .collection("likes")
        .doc(userId);

    final likeDoc = await likeRef.get();

    if (likeDoc.exists) {

      await likeRef.delete();

      await FirebaseFirestore.instance
          .collection("videos")
          .doc(widget.video.id)
          .update({
        "likes": widget.video.likes - 1
      });

    } else {

      await likeRef.set({
        "createdAt": Timestamp.now(),
      });

      await FirebaseFirestore.instance
          .collection("videos")
          .doc(widget.video.id)
          .update({
        "likes": widget.video.likes + 1
      });

    }
  }

  @override
  Widget build(BuildContext context) {

    final userId = FirebaseAuth.instance.currentUser!.uid;

    return Stack(
      children: [

        /// VIDEO
        Positioned.fill(
          child: _controller.value.isInitialized
              ? FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _controller.value.size.width,
                    height: _controller.value.size.height,
                    child: VideoPlayer(_controller),
                  ),
                )
              : const Center(child: CircularProgressIndicator()),
        ),

        /// VIDEO INFO
        Positioned(
          left: 16,
          bottom: 60,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              Text(
                "@${widget.video.username}",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                widget.video.caption,
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),

        /// RIGHT ACTIONS
        Positioned(
          right: 12,
          bottom: 80,

          child: Column(
            children: [

              /// LIKE
              StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("videos")
                    .doc(widget.video.id)
                    .collection("likes")
                    .doc(userId)
                    .snapshots(),

                builder: (context, snapshot) {

                  final liked = snapshot.data?.exists ?? false;

                  return Column(
                    children: [

                      IconButton(
                        icon: Icon(
                          Icons.favorite,
                          color: liked
                              ? AppColors.primary
                              : Colors.white,
                          size: 36,
                        ),
                        onPressed: toggleLike,
                      ),

                      Text(
                        widget.video.likes.toString(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 20),

              /// COMMENT
              IconButton(
                icon: const Icon(
                  Icons.comment,
                  color: Colors.white,
                  size: 36,
                ),

                onPressed: () {

                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.white,
                    shape: const RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                    builder: (_) => CommentsBottomSheet(
                      videoId: widget.video.id,
                    ),
                  );

                },
              ),

              const SizedBox(height: 20),

              /// SHARE
              const Icon(
                Icons.share,
                color: Colors.white,
                size: 36,
              ),

              const SizedBox(height: 20),

              /// PROFILE ICON
              const CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.primary,
                child: Icon(
                  Icons.person,
                  color: Colors.black,
                ),
              ),

            ],
          ),
        ),

      ],
    );
  }
}