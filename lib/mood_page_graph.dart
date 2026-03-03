import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class MoodGraphPage extends StatefulWidget {
  const MoodGraphPage({super.key});

  @override
  State<MoodGraphPage> createState() => _MoodGraphPageState();
}

class _MoodGraphPageState extends State<MoodGraphPage> {
  final Map<String, int> moodScores = {
    'Happy': 5,
    'Neutral': 3,
    'Sad': 1,
    'Angry': 2,
    'Anxious': 2,
    'Tired': 2,
  };

  List<BarChartGroupData> _barGroups = [];
  List<String> _labels = [];

  @override
  void initState() {
    super.initState();
    _fetchMoodData();
  }

  Future<void> _fetchMoodData() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('moods')
        .where('uid', isEqualTo: uid)
        .orderBy('timestamp')
        .limit(7)
        .get();

    List<BarChartGroupData> groups = [];
    List<String> labels = [];

    int index = 0;
    for (var doc in snapshot.docs) {
      final mood = doc['mood'];
      final timestamp = (doc['timestamp'] as Timestamp).toDate();
      final score = moodScores[mood] ?? 0;

      groups.add(
        BarChartGroupData(
          x: index,
          barRods: [
            BarChartRodData(
              toY: score.toDouble(),
              color: Colors.teal,
              width: 20,
              borderRadius: BorderRadius.circular(6),
            ),
          ],
        ),
      );

      labels.add(DateFormat.Md().format(timestamp));
      index++;
    }

    setState(() {
      _barGroups = groups;
      _labels = labels;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mood Graph'),
        backgroundColor: Colors.teal,
      ),
      body: _barGroups.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: BarChart(
                BarChartData(
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: true),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          return Text(
                            index >= 0 && index < _labels.length
                                ? _labels[index]
                                : '',
                            style: const TextStyle(fontSize: 12),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: _barGroups,
                  gridData: FlGridData(show: true),
                ),
              ),
            ),
    );
  }
}
