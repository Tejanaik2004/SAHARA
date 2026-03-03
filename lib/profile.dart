import 'package:flutter/material.dart';
import 'profile_details.dart';
import 'medications.dart';
import 'feedback.dart';
import 'login.dart';
import 'privacy.dart'; // import the new privacy page

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        backgroundColor: Colors.teal,
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.account_circle, color: Colors.teal),
            title: const Text("About / Personal Details"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PersonalDetailsPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.medication, color: Colors.teal),
            title: const Text("Medications"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MedicationsPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.feedback, color: Colors.teal),
            title: const Text("App Suggestions / Feedback"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FeedbackPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip, color: Colors.teal),
            title: const Text("Privacy & Policy"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PrivacyPolicyPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Logout"),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              );
            },
          ),
        ],
      ),
    );
  }
}
