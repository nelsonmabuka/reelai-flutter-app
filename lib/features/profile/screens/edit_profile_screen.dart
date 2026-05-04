import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../repositories/user_repository.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {

  final TextEditingController _usernameController = TextEditingController();
  final UserRepository _userRepository = UserRepository();

  bool loading = false;

  void saveUsername() async {

    setState(() => loading = true);

    final uid = FirebaseAuth.instance.currentUser!.uid;

    await _userRepository.updateUsername(
      uid,
      _usernameController.text.trim(),
    );

    setState(() => loading = false);

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Profile"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(
                labelText: "Username",
              ),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: loading ? null : saveUsername,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text("Save"),
            )

          ],
        ),
      ),
    );
  }
}