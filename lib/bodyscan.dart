import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class BodyScanPage extends StatefulWidget {
  const BodyScanPage({super.key});

  @override
  State<BodyScanPage> createState() => _BodyScanPageState();
}

class _BodyScanPageState extends State<BodyScanPage> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool isPlaying = false;
  Duration currentPosition = Duration.zero;
  Duration totalDuration = Duration.zero;

  @override
  void initState() {
    super.initState();

    _audioPlayer.onPositionChanged.listen((pos) {
      setState(() => currentPosition = pos);
    });

    _audioPlayer.onDurationChanged.listen((dur) {
      setState(() => totalDuration = dur);
    });

    _audioPlayer.onPlayerComplete.listen((_) {
      setState(() => isPlaying = false);
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    if (isPlaying) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play(AssetSource("bodyscan.mp3"));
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
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFE8F0FF)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 🔙 Back Arrow
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 10),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black87),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Spacer(),
                  ],
                ),
              ),

              // Title
              const Text(
                "BODY SCAN",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0D1B3D),
                ),
              ),
              const SizedBox(height: 6),
              RichText(
                text: const TextSpan(
                  children: [
                    TextSpan(
                      text: "But you'll ",
                      style: TextStyle(color: Colors.black87, fontSize: 16),
                    ),
                    TextSpan(
                      text: "never be alone",
                      style: TextStyle(color: Colors.blueGrey, fontSize: 16),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // 🎵 Vertical Controls
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.replay_10, size: 32, color: Colors.black54),
                            onPressed: _seekBackward,
                          ),
                          const SizedBox(height: 20),
                          IconButton(
                            icon: Icon(
                              isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                              size: 50,
                              color: Colors.teal,
                            ),
                            onPressed: _togglePlay,
                          ),
                          const SizedBox(height: 20),
                          IconButton(
                            icon: const Icon(Icons.forward_10, size: 32, color: Colors.black54),
                            onPressed: _seekForward,
                          ),
                          const SizedBox(height: 30),
                          const Icon(Icons.favorite, size: 28, color: Colors.red),
                          const SizedBox(height: 20),
                          const Icon(Icons.volume_up, size: 28, color: Colors.black54),
                        ],
                      ),
                    ),

                    // 🌗 Hemisphere Image
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: ClipOval(
                          child: Container(
                            width: 250,
                            height: 250,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                            ),
                            child: Image.asset(
                              "assets/bodyscan.jpg",
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ⏳ Slider & Duration
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                child: Column(
                  children: [
                    Slider(
                      value: currentPosition.inSeconds.toDouble(),
                      max: totalDuration.inSeconds.toDouble() > 0
                          ? totalDuration.inSeconds.toDouble()
                          : 1,
                      activeColor: Colors.teal,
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
                  ],
                ),
              ),

              // 🌿 Bottom Caption
              Container(
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.teal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Text(
                  "Nothing worth more than your peace",
                  style: TextStyle(color: Colors.teal, fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
