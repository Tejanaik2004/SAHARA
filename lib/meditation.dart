import 'package:flutter/material.dart';
import 'meditation_video.dart';
import 'bodyscan.dart';
import 'sleep.dart';

class MeditationPage extends StatelessWidget {
  const MeditationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Meditation"),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Text(
              "Relax and Breathe",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              "Follow guided sessions to help reduce stress and anxiety.",
              style: TextStyle(fontSize: 16, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            Expanded(
              child: ListView(
                children: [
                  _buildMeditationTile(
                    context: context,
                    imagePath: 'assets/5min.jpg',
                    title: "5-Minute Breathing",
                    subtitle: "Calm your mind in just 5 minutes",
                    icon: Icons.self_improvement,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MeditationVideoPage(),
                        ),
                      );
                    },
                  ),
                  _buildMeditationTile(
                    context: context,
                    imagePath: 'assets/body_scan.png',
                    title: "Body Scan",
                    subtitle: "Tune in to your body’s signals",
                    icon: Icons.spa,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BodyScanPage(),
                        ),
                      );
                    },
                  ),
                  _buildMeditationTile(
                    context: context,
                    imagePath: 'assets/sleep.jpg',
                    title: "Sleep Meditation",
                    subtitle: "Relax before bedtime",
                    icon: Icons.nightlight_round,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SleepMeditationPage(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMeditationTile({
    required BuildContext context,
    required String imagePath,
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            imagePath,
            height: 150,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 10),
          child: ListTile(
            leading: Icon(icon, color: Colors.teal),
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(subtitle),
            trailing: const Icon(Icons.play_arrow),
            onTap: onTap,
          ),
        ),
      ],
    );
  }
}
