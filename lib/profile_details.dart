import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class PersonalDetailsPage extends StatefulWidget {
  const PersonalDetailsPage({super.key});

  @override
  State<PersonalDetailsPage> createState() => _PersonalDetailsPageState();
}

class _PersonalDetailsPageState extends State<PersonalDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  final user = FirebaseAuth.instance.currentUser!;
  final picker = ImagePicker();

  File? _imageFile;
  String? _imageUrl;

  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _bloodGroupController = TextEditingController();
  final TextEditingController _emergency1Controller = TextEditingController();
  final TextEditingController _emergency2Controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    DocumentSnapshot doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .get();

    if (doc.exists) {
      var data = doc.data() as Map<String, dynamic>;
      setState(() {
        _imageUrl = data['profileImage'];
        _ageController.text = data['age'] ?? "";
        _heightController.text = data['height'] ?? "";
        _weightController.text = data['weight'] ?? "";
        _bloodGroupController.text = data['bloodGroup'] ?? "";
        _emergency1Controller.text = data['emergency1'] ?? "";
        _emergency2Controller.text = data['emergency2'] ?? "";
      });
    }
  }

  Future<void> _pickImage() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _imageFile = File(picked.path);
      });
    }
  }

  Future<void> _saveDetails() async {
    String? downloadUrl = _imageUrl;

    if (_imageFile != null) {
      final ref = FirebaseStorage.instance
          .ref()
          .child("profileImages")
          .child("${user.uid}.jpg");
      await ref.putFile(_imageFile!);
      downloadUrl = await ref.getDownloadURL();
    }

    await FirebaseFirestore.instance.collection("users").doc(user.uid).set({
      "profileImage": downloadUrl,
      "age": _ageController.text,
      "height": _heightController.text,
      "weight": _weightController.text,
      "bloodGroup": _bloodGroupController.text,
      "emergency1": _emergency1Controller.text,
      "emergency2": _emergency2Controller.text,
    }, SetOptions(merge: true));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Details updated successfully")),
    );
  }

  String _bmiMessage() {
    if (_heightController.text.isEmpty || _weightController.text.isEmpty) {
      return "Enter height and weight to calculate BMI.";
    }
    double height = double.tryParse(_heightController.text) ?? 0;
    double weight = double.tryParse(_weightController.text) ?? 0;

    if (height <= 0 || weight <= 0) return "Invalid height or weight.";

    double heightM = height / 100; // cm -> m
    double bmi = weight / (heightM * heightM);

    if (bmi < 18.5) {
      return "Your BMI is ${bmi.toStringAsFixed(1)} → You are Underweight. 💡 Stay positive, eat a balanced diet, and take care of your health.";
    } else if (bmi < 25) {
      return "Your BMI is ${bmi.toStringAsFixed(1)} → Normal range. ✅ Great! Keep maintaining your healthy lifestyle.";
    } else {
      return "Your BMI is ${bmi.toStringAsFixed(1)} → Overweight. 💡 Stay positive! Include exercise and a balanced diet in your routine.";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Personal Details")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 60,
                  backgroundImage: _imageFile != null
                      ? FileImage(_imageFile!)
                      : (_imageUrl != null
                          ? NetworkImage(_imageUrl!)
                          : const AssetImage("assets/default_profile.png"))
                          as ImageProvider,
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _ageController,
                decoration: const InputDecoration(labelText: "Age"),
                keyboardType: TextInputType.number,
              ),
              TextFormField(
                controller: _heightController,
                decoration: const InputDecoration(labelText: "Height (cm)"),
                keyboardType: TextInputType.number,
              ),
              TextFormField(
                controller: _weightController,
                decoration: const InputDecoration(labelText: "Weight (kg)"),
                keyboardType: TextInputType.number,
              ),
              TextFormField(
                controller: _bloodGroupController,
                decoration: const InputDecoration(labelText: "Blood Group"),
              ),
              TextFormField(
                controller: _emergency1Controller,
                decoration: const InputDecoration(labelText: "Emergency Contact 1"),
                keyboardType: TextInputType.phone,
              ),
              TextFormField(
                controller: _emergency2Controller,
                decoration: const InputDecoration(labelText: "Emergency Contact 2"),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 20),
              Text(
                _bmiMessage(),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveDetails,
                child: const Text("Save Details"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
