import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class MeditationVideoPage extends StatelessWidget {
  // Replace this URL with your preferred meditation video link
  final String youtubeUrl = 'https://www.youtube.com/watch?v=dQw4w9WgXcQ';

  const MeditationVideoPage({super.key});

  Future<void> _launchURL() async {
    final Uri url = Uri.parse(youtubeUrl);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      // Show a snackbar on failure instead of throwing
      // because throwing in build context isn't recommended
      // Better user experience:
      throw 'Could not launch $youtubeUrl';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Meditation Video'),
      ),
      body: Center(
        child: ElevatedButton.icon(
          icon: Icon(Icons.play_circle_fill),
          label: Text('Watch Meditation Video'),
          onPressed: _launchURL,
          style: ElevatedButton.styleFrom(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            textStyle: TextStyle(fontSize: 18),
          ),
        ),
      ),
    );
  }
}
