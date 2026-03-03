import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class Audio741HzPage extends StatefulWidget {
  const Audio741HzPage({super.key});

  @override
  State<Audio741HzPage> createState() => _Audio741HzPageState();
}

class _Audio741HzPageState extends State<Audio741HzPage>
    with SingleTickerProviderStateMixin {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool isPlaying = false;
  Duration currentPosition = Duration.zero;
  Duration totalDuration = const Duration(minutes: 10);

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
      // play your 741 Hz audio
      await _audioPlayer.play(AssetSource("741hz.mp3"));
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
        title: const Text("741 Hz Frequency"),
        backgroundColor: Colors.deepPurple,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.favorite_border, color: Colors.white),
          ),
        ],
      ),
      body: SingleChildScrollView( // ✅ prevents overflow
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              const SizedBox(height: 10),
              const Text(
                "The 741 Hz frequency is linked with detoxifying the body and mind, "
                "freeing us from negativity, and awakening intuition. It’s often used "
                "to promote a healthier lifestyle and self-expression.",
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
                  Chip(label: Text("Detox")),
                  Chip(label: Text("Healing")),
                  Chip(label: Text("Freedom")),
                  Chip(label: Text("Balance")),
                ],
              ),

              const SizedBox(height: 40),

              // Progress Bar
              Slider(
                value: currentPosition.inSeconds.toDouble(),
                max: totalDuration.inSeconds.toDouble(),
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
      ),
    );
  }
}
