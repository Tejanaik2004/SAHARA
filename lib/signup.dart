import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  DateTime? _selectedDate;

  bool _loading = false;
  bool _acceptedGuidelines = false;

  /// ✅ Helper function to capitalize each word
  String capitalizeName(String name) {
    return name
        .trim()
        .split(" ")
        .where((word) => word.isNotEmpty)
        .map((word) =>
            word[0].toUpperCase() + word.substring(1).toLowerCase())
        .join(" ");
  }

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate() ||
        _selectedDate == null ||
        !_acceptedGuidelines) {
      if (_selectedDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select your Date of Birth')),
        );
      }
      if (!_acceptedGuidelines) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please accept Sahara SME Guidelines')),
        );
      }
      return;
    }

    setState(() => _loading = true);

    try {
      final UserCredential userCred = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      // ✅ Format names before saving
      String firstName = capitalizeName(_firstNameController.text);
      String lastName = capitalizeName(_lastNameController.text);

      await FirebaseFirestore.instance
          .collection('users')
          .doc(userCred.user!.uid)
          .set({
        'first_name': firstName,
        'last_name': lastName,
        'email': _emailController.text.trim(),
        'dob': _selectedDate!.toIso8601String(),
        'accepted_guidelines': _acceptedGuidelines,
        'created_at': FieldValue.serverTimestamp(),
      });

      Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2005),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _showPrivacyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Sahara SME Guidelines"),
        content: SingleChildScrollView(
          child: const Text(
            "Welcome to Sahara App! Please read the following guidelines carefully before using the app:\n\n"
            "1. Data Storage: Your personal data (name, email, date of birth, and usage data) is stored securely in Firebase Firestore. We do not share your personal information with third parties without your consent.\n"
            "2. Health Disclaimer: Sahara App provides mental health support features but is NOT a replacement for professional therapy, counseling, or medical advice. For any serious mental health concerns, please consult a licensed professional.\n"
            "3. Community Guidelines: You agree to follow our community guidelines while using the app. This includes respectful communication, no harassment, bullying, or offensive content, especially in chatrooms and peer-support areas.\n"
            "4. Trusted Listeners: The 'Trusted Listeners' feature is designed to provide peer support. Conversations here are confidential within the app but not legally protected. Avoid sharing highly sensitive information.\n"
            "5. Mood Tracking & Graphs: Mood selections and journaling entries are stored securely to provide visual graphs and insights about your emotional trends. This information is only used to improve your personal experience and is not shared outside the app.\n"
            "6. Journaling & Privacy: All journaling entries are private to you. You may delete entries manually at any time.\n"
            "7. Reporting & Safety: You can report inappropriate behavior or content. Sahara App may review reported content and take action to maintain a safe environment.\n"
            "8. Updates & Notifications: Sahara App may update features and guidelines. You will be notified of important changes. Continued use implies acceptance of the updated guidelines.\n"
            "9. User Responsibility: You are responsible for the accuracy of information you provide and your own well-being. Sahara App is a support tool, not a crisis management service.\n\n"
            "By agreeing below, you confirm that you have read, understood, and agree to follow these guidelines and privacy policies.",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Back"),
          ),
          TextButton(
            onPressed: () {
              setState(() => _acceptedGuidelines = true);
              Navigator.of(context).pop();
            },
            child: const Text("I Agree"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign Up')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _firstNameController,
                      decoration: const InputDecoration(labelText: 'First Name'),
                      validator: (value) =>
                          value!.isEmpty ? 'Enter your first name' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _lastNameController,
                      decoration: const InputDecoration(labelText: 'Last Name'),
                      validator: (value) =>
                          value!.isEmpty ? 'Enter your last name' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _emailController,
                      decoration: const InputDecoration(labelText: 'Email'),
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) =>
                          value!.isEmpty ? 'Enter your email' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _passwordController,
                      decoration: const InputDecoration(labelText: 'Password'),
                      obscureText: true,
                      validator: (value) => value!.length < 6
                          ? 'Password must be at least 6 characters'
                          : null,
                    ),
                    const SizedBox(height: 20),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        _selectedDate == null
                            ? 'Select Date of Birth'
                            : 'Date of Birth: ${DateFormat.yMMMd().format(_selectedDate!)}',
                      ),
                      trailing: const Icon(Icons.calendar_month),
                      onTap: _pickDate,
                    ),
                    const SizedBox(height: 20),
                    // Guidelines Checkbox with dialog
                    Row(
                      children: [
                        Checkbox(
                          value: _acceptedGuidelines,
                          onChanged: (value) {
                            setState(() {
                              _acceptedGuidelines = value ?? false;
                            });
                          },
                        ),
                        Flexible(
                          child: GestureDetector(
                            onTap: _showPrivacyDialog,
                            child: const Text(
                              "I accept Sahara SME Guidelines",
                              style: TextStyle(
                                decoration: TextDecoration.underline,
                                color: Colors.blue,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _signUp,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      child: const Text(
                        'Continue',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Already have an account? '),
                        GestureDetector(
                          onTap: () {
                            Navigator.pushReplacementNamed(context, '/login');
                          },
                          child: const Text(
                            'Log In',
                            style: TextStyle(
                              color: Colors.teal,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
