import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class UserRepository {

  final _users = FirebaseFirestore.instance.collection("users");

  Future<UserModel?> getUser(String uid) async {

    final doc = await _users.doc(uid).get();

    if (!doc.exists) return null;

    return UserModel.fromMap(doc.id, doc.data()!);
  }

  Future<void> updateUsername(String uid, String username) async {

    await _users.doc(uid).set({
      "username": username,
      "createdAt": Timestamp.now(),
    }, SetOptions(merge: true));
  }

}