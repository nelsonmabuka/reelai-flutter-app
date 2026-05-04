import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_colors.dart';
import '../videos/models/video_model.dart';
import 'screens/edit_profile_screen.dart';
import 'repositories/user_repository.dart';
import 'models/user_model.dart';

class ProfileScreen extends StatelessWidget {

  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final user = FirebaseAuth.instance.currentUser!;
    final userRepo = UserRepository();

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          "Profile",
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: FutureBuilder<UserModel?>(
        future: userRepo.getUser(user.uid),

        builder: (context, userSnap) {

          final username = userSnap.data?.username ?? "Set Username";

          return StreamBuilder<QuerySnapshot>(

            stream: FirebaseFirestore.instance
                .collection('videos')
                .where('userId', isEqualTo: user.uid)
                .snapshots(),

            builder: (context, snapshot) {

              final docs = snapshot.data?.docs ?? [];

              final videos = docs.map((doc) =>
                  VideoModel.fromMap(
                    doc.id,
                    doc.data() as Map<String, dynamic>,
                  )).toList();

              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),

                child: Column(

                  children: [

                    const SizedBox(height: 30),

                    const CircleAvatar(
                      radius: 45,
                      backgroundColor: Colors.black,
                      child: Icon(Icons.person,
                          size: 45, color: Colors.white70),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      "@$username",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      user.email ?? "",
                      style: const TextStyle(color: Colors.grey),
                    ),

                    const SizedBox(height: 20),

                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const EditProfileScreen(),
                          ),
                        );
                      },
                      child: const Text("Edit Profile"),
                    ),

                    const SizedBox(height: 30),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [

                        _StatItem(
                          label: "Videos",
                          value: videos.length.toString(),
                        ),

                        const _StatItem(label: "Followers", value: "0"),
                        const _StatItem(label: "Following", value: "0"),

                      ],
                    ),

                    const SizedBox(height: 40),

                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: videos.length,

                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),

                      itemBuilder: (_, index) {

                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.play_arrow),
                        );

                      },
                    ),

                    const SizedBox(height: 30),

                    ElevatedButton(
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                      },
                      child: const Text("Logout"),
                    )

                  ],

                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _StatItem extends StatelessWidget {

  final String label;
  final String value;

  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {

    return Column(
      children: [

        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),

        Text(label),

      ],
    );
  }
}