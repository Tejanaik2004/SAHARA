import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class Audio432HzOmPage extends StatefulWidget {
  const Audio432HzOmPage({super.key});

  @override
  State<Audio432HzOmPage> createState() => _Audio432HzOmPageState();
}

class _Audio432HzOmPageState extends State<Audio432HzOmPage>
    with SingleTickerProviderStateMixin {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool isPlaying = false;
  Duration currentPosition = Duration.zero;
  Duration totalDuration = const Duration(minutes: 9, seconds: 59);


  // Animation
  late AnimationController _controller;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();

    // audio setup
    _audioPlayer.onPositionChanged.listen((pos) {
      setState(() => currentPosition = pos);
    });

    _audioPlayer.onDurationChanged.listen((dur) {
      setState(() => totalDuration = dur);
    });

    _audioPlayer.onPlayerComplete.listen((_) {
      setState(() => isPlaying = false);
    });

    // circle glow animation
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 6))
          ..repeat(reverse: true);

    _colorAnimation = ColorTween(
      begin: Colors.deepPurple.withOpacity(0.3),
      end: Colors.purpleAccent.withOpacity(0.6),
    ).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    if (isPlaying) {
      await _audioPlayer.pause();
    } else {
      // play your Om mantra audio
      await _audioPlayer.play(AssetSource("432hzom.mp3"));
    }
    setState(() => isPlaying = !isPlaying);
  }

  void _seekForward() {
    final newPosition = currentPosition + const Duration(seconds: 10);
    _audioPlayer.seek(newPosition < totalDuration ? newPosition : totalDuration);
  }

  void _seekBackward() {
    final newPosition = currentPosition - const Duration(seconds: 10);
    _audioPlayer.seek(newPosition > Duration.zero ? newPosition : Duration.zero);
  }

  String _formatTime(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return "${twoDigits(d.inMinutes)}:${twoDigits(d.inSeconds % 60)}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("432 Hz Om Mantra"),
        backgroundColor: Colors.deepPurple,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.favorite_border, color: Colors.white),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const SizedBox(height: 10),
            const Text(
              "The 432 Hz Om Mantra resonates with the frequency of the universe. "
              "Chanting or listening to it helps in deep meditation, balancing emotions, "
              "and creating harmony within the body and mind.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Colors.black54),
            ),
            const Divider(height: 30),
            const SizedBox(height: 20),

            // Animated Circle with Image
            AnimatedBuilder(
              animation: _colorAnimation,
              builder: (context, child) {
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _colorAnimation.value,
                  ),
                  child: const CircleAvatar(
                    radius: 90,
                    backgroundImage: AssetImage("assets/meditation.png"),
                  ),
                );
              },
            ),

            const SizedBox(height: 20),

            // Tags
            Wrap(
              spacing: 10,
              children: const [
                Chip(label: Text("Om")),
                Chip(label: Text("Balance")),
                Chip(label: Text("Harmony")),
                Chip(label: Text("Calm")),
              ],
            ),

            const SizedBox(height: 30),

            // Progress Bar
            Slider(
              value: (currentPosition.inSeconds > 0)
                  ? currentPosition.inSeconds.toDouble()
                  : 0,
              max: (totalDuration.inSeconds > 0)
                  ? totalDuration.inSeconds.toDouble()
                  : 1,
              activeColor: Colors.deepPurple,
              onChanged: (value) {
                _audioPlayer.seek(Duration(seconds: value.toInt()));
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_formatTime(currentPosition)),
                Text(_formatTime(totalDuration)),
              ],
            ),

            const SizedBox(height: 20),

            // Controls
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.replay_10, size: 36),
                  onPressed: _seekBackward,
                ),
                const SizedBox(width: 20),
                IconButton(
                  icon: Icon(
                    isPlaying
                        ? Icons.pause_circle_filled
                        : Icons.play_circle_fill,
                    size: 60,
                    color: Colors.deepPurple,
                  ),
                  onPressed: _togglePlay,
                ),
                const SizedBox(width: 20),
                IconButton(
                  icon: const Icon(Icons.forward_10, size: 36),
                  onPressed: _seekForward,
                ),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
