import 'package:flutter/material.dart';
import 'dart:math';

class ChillJarScreen extends StatefulWidget {
  const ChillJarScreen({super.key});

  @override
  State<ChillJarScreen> createState() => _ChillJarScreenState();
}

class _ChillJarScreenState extends State<ChillJarScreen>
    with SingleTickerProviderStateMixin {
  final List<String> messages = [
    "Take a deep breath, you're doing great.",
    "Smile softly. That’s enough for now.",
    "This too shall pass.",
    "Close your eyes and feel the moment.",
    "You are safe. You are strong.",
    "Let go. Just for a moment.",
    "Feel the calm in your body.",
    "Breathe in peace. Breathe out stress."
  ];

  final List<Widget> marbles = [];
  final Random _random = Random();
  int marbleCount = 0;
  String currentMessage = "";

  // Background animation
  late AnimationController _controller;
  late Animation<Color?> _color1;
  late Animation<Color?> _color2;

  @override
  void initState() {
    super.initState();

    // Background color animation
    _controller = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..repeat(reverse: true);

    _color1 = ColorTween(
      begin: Colors.blue.shade100,
      end: Colors.purple.shade100,
    ).animate(_controller);

    _color2 = ColorTween(
      begin: Colors.pink.shade100,
      end: Colors.green.shade100,
    ).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _dropMarble() {
    setState(() {
      marbleCount++;
      marbles.add(_buildMarble());
      currentMessage = messages[_random.nextInt(messages.length)];
    });
  }

  Widget _buildMarble() {
    final colors = [
      Colors.blueAccent,
      Colors.deepPurple,
      Colors.teal,
      Colors.pink,
      Colors.amber
    ];
    return Positioned(
      bottom: marbleCount * 10.0,
      left: 50 + _random.nextInt(100).toDouble(),
      child: Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors[_random.nextInt(colors.length)],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: const Text("Chill Jar"),
            backgroundColor: Colors.teal,
          ),
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _color1.value ?? Colors.white,
                  _color2.value ?? Colors.white
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  const Text(
                    "Tap to drop a marble of calm",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (currentMessage.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: const [
                            BoxShadow(color: Colors.black12, blurRadius: 4),
                          ],
                        ),
                        child: Text(
                          currentMessage,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            fontStyle: FontStyle.italic,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  const Spacer(),
                  Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      Container(
                        width: 200,
                        height: 250,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(100),
                          border: Border.all(color: Colors.blueGrey, width: 2),
                        ),
                      ),
                      ...marbles,
                    ],
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _dropMarble,
                    icon: const Icon(Icons.bubble_chart),
                    label: const Text("Drop Marble"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 14),
                      textStyle: const TextStyle(fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
