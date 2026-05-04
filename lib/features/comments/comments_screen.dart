import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CommentsScreen extends StatefulWidget {

  final String videoId;

  const CommentsScreen({super.key, required this.videoId});

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {

  final TextEditingController _commentController = TextEditingController();

  void addComment() async {

    if (_commentController.text.trim().isEmpty) return;

    await FirebaseFirestore.instance
        .collection("videos")
        .doc(widget.videoId)
        .collection("comments")
        .add({
      "username": "user",
      "text": _commentController.text.trim(),
      "createdAt": Timestamp.now(),
    });

    _commentController.clear();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Comments"),
        backgroundColor: Colors.black,
      ),

      backgroundColor: Colors.black,

      body: Column(
        children: [

          Expanded(
            child: StreamBuilder(
              stream: FirebaseFirestore.instance
                  .collection("videos")
                  .doc(widget.videoId)
                  .collection("comments")
                  .orderBy("createdAt", descending: true)
                  .snapshots(),

              builder: (context, snapshot) {

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final comments = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: comments.length,

                  itemBuilder: (context, index) {

                    final data = comments[index];

                    return ListTile(
                      title: Text(
                        "@${data['username']}",
                        style: const TextStyle(color: Colors.amber),
                      ),

                      subtitle: Text(
                        data['text'],
                        style: const TextStyle(color: Colors.white),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          /// COMMENT INPUT
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [

                Expanded(
                  child: TextField(
                    controller: _commentController,
                    style: const TextStyle(color: Colors.white),

                    decoration: const InputDecoration(
                      hintText: "Write a comment...",
                      hintStyle: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),

                IconButton(
                  icon: const Icon(Icons.send, color: Colors.amber),
                  onPressed: addComment,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}