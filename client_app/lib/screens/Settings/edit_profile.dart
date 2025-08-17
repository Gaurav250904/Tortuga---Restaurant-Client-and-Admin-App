import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class EditProfileScreen extends StatefulWidget {
  final String currentName;
  final String currentPhone;

  const EditProfileScreen({
    super.key,
    required this.currentName,
    required this.currentPhone,
  });

  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  // Controllers for text fields
  TextEditingController firstNameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    firstNameController.text = widget.currentName;
    phoneController.text = widget.currentPhone;
  }

  // Save action for profile
  void _saveProfile() async {
    String updatedName = firstNameController.text;
    String updatedPhone = phoneController.text;

    // Update data in Firestore (or wherever the user data is stored)
    String userId = FirebaseAuth.instance.currentUser?.uid ?? '';
    if (userId.isNotEmpty) {
      await FirebaseFirestore.instance.collection('users').doc(userId).update({
        'userName': updatedName,
        'userPhone': updatedPhone,
      });
    }

    // Return updated data to the previous screen
    Navigator.pop(context, {'name': updatedName, 'phone': updatedPhone});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Profile"),
        actions: [
          TextButton(
            onPressed: _saveProfile,
            child: const Text("Save", style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("First Name"),
            TextField(controller: firstNameController),
            const SizedBox(height: 16),
            const Text("Phone Number"),
            TextField(controller: phoneController),
          ],
        ),
      ),
    );
  }
}
