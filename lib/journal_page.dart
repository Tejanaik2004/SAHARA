import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'saved_journals_page.dart';

class JournalPage extends StatefulWidget {
  const JournalPage({super.key});

  @override
  State<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends State<JournalPage> {
  final _ctr = TextEditingController();
  final _auth = FirebaseAuth.instance;
  final _fs = FirebaseFirestore.instance;

  Future<void> _save() async {
    final user = _auth.currentUser;
    final text = _ctr.text.trim();
    if (user == null || text.isEmpty) return;

    print('Saving: ${user.uid} -> "$text"');
    await _fs.collection('journals').add({
      'uid': user.uid,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved!')));
    _ctr.clear();
  }

  @override
  Widget build(BuildContext c) {
    return Scaffold(
      appBar: AppBar(title: const Text('Journal')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('Express Yourself'), 
            const SizedBox(height: 16),
            Expanded(child: TextField(controller: _ctr, maxLines: null, decoration: const InputDecoration(hintText: 'Dear Journal...'))),
            ElevatedButton(onPressed: _save, child: const Text('Save Journal')),
            ElevatedButton(onPressed: () => Navigator.push(c, MaterialPageRoute(builder: (_) => const SavedJournalsPage())), child: const Text('View Saved Journals')),
          ],
        ),
      ),
    );
  }
}
