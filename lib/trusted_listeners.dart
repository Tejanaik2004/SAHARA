import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/foundation.dart'; // For kIsWeb

class TrustedListenersPage extends StatelessWidget {
  const TrustedListenersPage({super.key});

  void _launchCaller(BuildContext context, String number) async {
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Calling is not supported on Web')),
      );
      return;
    }

    final Uri url = Uri.parse('tel:$number');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not launch call to $number')),
      );
    }
  }

  void _confirmCall(BuildContext context, String name, String number) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text("Confirm Call"),
          content: Text("Are you sure you want to call $name?"),
          actions: [
            TextButton(
              child: const Text("Cancel"),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            TextButton(
              child: const Text("Call"),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _launchCaller(context, number);
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildListenerCard(
      BuildContext context, String name, String number, String role) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      elevation: 4,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        title: Text(
          name,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(role),
        trailing: IconButton(
          icon: const Icon(Icons.call, color: Colors.green),
          onPressed: () => _confirmCall(context, name, number),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trusted Listeners'),
        backgroundColor: Colors.teal,
      ),
      body: ListView(
        children: [
          _buildListenerCard(
              context, 'Akshata', '9019947522', 'Listener & Emotional Support'),
          _buildListenerCard(
              context, 'Kartik', '8904563374', 'Emotional & Mindful Guardian'),
          _buildListenerCard(
              context, 'Bhuvan', '8197376948', 'Mood Uplifter & Good Listener'),
          _buildListenerCard(
              context, 'Teja ', '9742726813', 'Emergency Support'),
        ],
      ),
    );
  }
}
