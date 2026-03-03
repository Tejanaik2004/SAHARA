import 'package:flutter/material.dart';

class WordScrambleGame extends StatefulWidget {
  const WordScrambleGame({super.key});

  @override
  State<WordScrambleGame> createState() => _WordScrambleGameState();
}

class _WordScrambleGameState extends State<WordScrambleGame> {
  final List<String> positiveWords = [
    'peace', 'love', 'joy', 'hope', 'calm', 'bright', 'cheer', 'smile',
    'trust', 'brave', 'heal', 'safe', 'strong', 'worthy', 'grace', 'shine',
    'focus', 'grow', 'thankful', 'bless', 'inspire', 'kind', 'smart',
    'fun', 'happy', 'gentle', 'laugh', 'respect', 'hug', 'dream',
    'pure', 'fresh', 'fair', 'brilliant', 'courage', 'charm',
    'believe', 'magic', 'light', 'care', 'hopeful', 'creative', 'zen',
    'helpful', 'calmness', 'respectful', 'mindful', 'stronger',
    'enough', 'brighten', 'energy', 'smiling', 'stable', 'confident',
    'joyful', 'awesome', 'positive', 'vibrant', 'soulful', 'sweet',
    'freedom', 'clear', 'balanced', 'open', 'honest',
    'humble', 'active', 'win', 'kindness',
    'healing', 'support', 'listen', 'release', 'lighten',
    'affirm', 'grateful', 'calmer', 'focused',
    'present', 'still', 'grounded', 'truthful', 'spiritual',
    'connected', 'divine', 'joyous', 'alive'
  ];

  late String currentWord;
  late String scrambledWord;
  int score = 0;

  final answerController = TextEditingController();
  final sentenceController = TextEditingController();
  bool showSentenceInput = false;
  String feedback = '';

  @override
  void initState() {
    super.initState();
    _newWord();
  }

  void _newWord() {
    setState(() {
      currentWord = (positiveWords..shuffle()).first;
      scrambledWord = _scramble(currentWord);
      answerController.clear();
      sentenceController.clear();
      showSentenceInput = false;
      feedback = '';
    });
  }

  String _scramble(String word) {
    final chars = word.split('');
    chars.shuffle();
    return chars.join('');
  }

  bool _isNegative(String sentence) {
    final negatives = [
      'not', 'never', 'don’t', 'hate', 'sad', 'angry', 'bad', 'cry',
      'depressed', 'anxious', 'upset', 'lonely', 'worthless', 'useless',
      'hurt', 'scared', 'afraid'
    ];
    final lower = sentence.toLowerCase();
    return negatives.any((w) => lower.contains(w));
  }

  String _makePositive(String sentence) {
    final fixes = {
      'not': '',
      'never': '',
      'don’t': 'do',
      'hate': 'dislike',
      'sad': 'hopeful',
      'cry': 'smile',
      'depressed': 'healing',
      'anxious': 'calm',
      'upset': 'balanced',
      'lonely': 'connected',
      'worthless': 'valuable',
      'useless': 'worthy',
      'hurt': 'healing',
      'scared': 'brave',
      'afraid': 'strong',
    };

    var words = sentence.toLowerCase().split(' ');
    for (int i = 0; i < words.length; i++) {
      if (fixes.containsKey(words[i])) {
        words[i] = fixes[words[i]]!;
      }
    }
    return words.join(' ');
  }

  void _checkAnswer() {
    if (answerController.text.trim().toLowerCase() == currentWord.toLowerCase()) {
      setState(() {
        score++;
        showSentenceInput = true;
        feedback = 'Correct! 🎉';
      });
    } else {
      setState(() {
        feedback = 'Try again!';
      });
    }
  }

  void _submitSentence() {
    final sentence = sentenceController.text.trim();
    if (_isNegative(sentence)) {
      final fixed = _makePositive(sentence);
      setState(() {
        feedback = "Hmm, how about saying: \"$fixed\"?";
        showSentenceInput = false;
      });
    } else {
      setState(() {
        feedback = 'Beautiful! 🌟';
        showSentenceInput = false;
      });
    }

    Future.delayed(const Duration(seconds: 2), _newWord);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Word Scramble')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text('Score: $score', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            Text(scrambledWord.toUpperCase(),
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(
              controller: answerController,
              decoration: const InputDecoration(labelText: 'Your guess'),
            ),
            ElevatedButton(onPressed: _checkAnswer, child: const Text('Check')),
            const SizedBox(height: 10),
            if (showSentenceInput) ...[
              const Text('Now make a positive sentence using the word!'),
              TextField(
                controller: sentenceController,
                decoration: const InputDecoration(labelText: 'Your sentence'),
              ),
              ElevatedButton(onPressed: _submitSentence, child: const Text('Submit Sentence')),
            ],
            const SizedBox(height: 20),
            Text(feedback, style: const TextStyle(color: Colors.teal, fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
