import 'package:flutter/material.dart';

import 'audio_432hz.dart';
import 'audio_432hzom.dart';
import 'audio_741hz.dart';
import 'audio_852hz.dart';

class FrequencyMeditationPage extends StatelessWidget {
  const FrequencyMeditationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Frequency Meditation"),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildFrequencyButton(
            context,
            "432 Hz - Relaxation Music (15 mins)",
            const Audio432HzPage(),
          ),
          const SizedBox(height: 12),
          _buildFrequencyButton(
            context,
            "432 Hz - Om Mantra (15 mins)",
            const Audio432HzOmPage(),
          ),
          const SizedBox(height: 12),
          _buildFrequencyButton(
            context,
            "741 Hz - Higher Consciousness (10 mins)",
            const Audio741HzPage(),
          ),
          const SizedBox(height: 12),
          _buildFrequencyButton(
            context,
            "852 Hz - Elevate Positive Energy (15 mins)",
            const Audio852HzPage(),
          ),
        ],
      ),
    );
  }

  Widget _buildFrequencyButton(
      BuildContext context, String label, Widget page) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.deepPurple,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => page),
          );
        },
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 16,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
