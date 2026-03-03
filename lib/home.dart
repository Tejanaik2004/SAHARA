import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:google_fonts/google_fonts.dart';

// ✅ Import all feature pages
import 'frequency_meditation.dart';
import 'chill_jar.dart';
import 'meditation.dart';
import 'journal_page.dart';
import 'mood_tracker_page.dart';
import 'todo.dart';
import 'trusted_listeners.dart';
import 'word_scramble_game.dart';
import 'chatroom/chatroom.dart';
import 'periods_tracker.dart';
import 'profile.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  int _unreadCount = 0;
  final List<String> _notificationMessages = [];

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    tz.initializeTimeZones();
    _initNotifications();
    _checkFirstLogin();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ----------------- NOTIFICATIONS -----------------
  Future<void> _initNotifications() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings =
        InitializationSettings(android: androidSettings);

    await _notificationsPlugin.initialize(initSettings);

    _scheduleDailyNotifications();
  }

  Future<void> _checkFirstLogin() async {
    final prefs = await SharedPreferences.getInstance();
    bool isFirstLogin = prefs.getBool('isFirstLogin') ?? true;

    if (isFirstLogin) {
      _showInAppNotification("Welcome to Sahara! 🌸 We're happy to have you.");
      await prefs.setBool('isFirstLogin', false);
    }
  }

  void _showInAppNotification(String message) {
    setState(() {
      _notificationMessages.insert(0, message);
      _unreadCount++;
    });
    _showPushNotification("Sahara", message);
  }

  Future<void> _showPushNotification(String title, String body) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'sahara_channel',
      'Sahara Notifications',
      channelDescription: 'Daily reminders and updates',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails details =
        NotificationDetails(android: androidDetails);

    await _notificationsPlugin.show(
      DateTime.now().millisecond,
      title,
      body,
      details,
    );
  }

  void _scheduleDailyNotifications() {
    _scheduleNotification(
      id: 1,
      hour: 8,
      minute: 30,
      message: "Time to plan your day! 📝 Make your To-Do list.",
    );
    _scheduleNotification(
      id: 2,
      hour: 14,
      minute: 0,
      message: "How’s your mood today? 😊 Track it now.",
    );
    _scheduleNotification(
      id: 3,
      hour: 20,
      minute: 0,
      message: "Wind down with a quick journal entry 📓",
    );
  }

  Future<void> _scheduleNotification({
    required int id,
    required int hour,
    required int minute,
    required String message,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledTime = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    await _notificationsPlugin.zonedSchedule(
      id,
      "Sahara",
      message,
      scheduledTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'sahara_channel',
          'Sahara Notifications',
          channelDescription: 'Daily reminders and updates',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // ----------------- USER DATA -----------------
  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
  }

  Future<Map<String, dynamic>> _fetchUserData() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return {'name': 'Buddy', 'imageUrl': null};

    final doc =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();
    if (doc.exists) {
      return {
        'name': doc.data()?['first_name'] ?? 'Buddy',
        'imageUrl': doc.data()?['profileImage'] // stored in Firestore
      };
    }
    return {'name': 'Buddy', 'imageUrl': null};
  }

  // ----------------- UI WIDGETS -----------------
  Widget _buildFeatureCard({
    required String imagePath,
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            ListTile(
              leading: Icon(icon, color: Colors.teal),
              title: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openNotificationsList() {
    setState(() {
      _unreadCount = 0;
    });
    showModalBottomSheet(
      context: context,
      builder: (_) => ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _notificationMessages.length,
        itemBuilder: (_, index) => ListTile(
          leading: const Icon(Icons.notifications, color: Colors.teal),
          title: Text(_notificationMessages[index]),
        ),
      ),
    );
  }

  // ----------------- BUILD -----------------
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _fetchUserData(),
      builder: (context, snapshot) {
        final userData = snapshot.data ?? {'name': 'Buddy', 'imageUrl': null};
        final name = userData['name'];
        final imageUrl = userData['imageUrl'];

        return Scaffold(
          appBar: AppBar(
            title: FadeTransition(
              opacity: _fadeAnimation,
              child: Row(
                children: [
                  Text(
                    'Sahara',
                    style: GoogleFonts.sacramento(
                      textStyle: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text('🌸', style: TextStyle(fontSize: 22)),
                ],
              ),
            ),
            backgroundColor: Colors.teal,
            actions: [
              Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications),
                    tooltip: 'Notifications',
                    onPressed: _openNotificationsList,
                  ),
                  if (_unreadCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          _unreadCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              // ✅ Profile picture button
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const ProfilePage()),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundImage: imageUrl != null
                        ? NetworkImage(imageUrl)
                        : const AssetImage('assets/default_avatar.png')
                            as ImageProvider,
                  ),
                ),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_greeting()}, $name 👋',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.9,
                    children: [
                      _buildFeatureCard(
                        imagePath: 'assets/home_meditation.jpg',
                        title: 'Meditation',
                        icon: Icons.self_improvement,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const MeditationPage()),
                          );
                        },
                      ),
                      _buildFeatureCard(
                        imagePath: 'assets/home_frequency.jpg',
                        title: 'Frequency Meditation',
                        icon: Icons.graphic_eq,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const FrequencyMeditationPage(),
                            ),
                          );
                        },
                      ),
                      _buildFeatureCard(
                        imagePath: 'assets/home_journal.jpg',
                        title: 'Journal',
                        icon: Icons.favorite,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const JournalPage()),
                          );
                        },
                      ),
                      _buildFeatureCard(
                        imagePath: 'assets/home_mood.jpg',
                        title: 'Mood Tracker',
                        icon: Icons.insert_emoticon,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const MoodTrackerPage()),
                          );
                        },
                      ),
                      _buildFeatureCard(
                        imagePath: 'assets/todo.jpg',
                        title: 'To-Do List',
                        icon: Icons.check_circle_outline,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const TodoScreen()),
                          );
                        },
                      ),
                      _buildFeatureCard(
                        imagePath: 'assets/trusted_listeners.jpg',
                        title: 'Trusted Listeners',
                        icon: Icons.phone_in_talk,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    const TrustedListenersPage()),
                          );
                        },
                      ),
                      _buildFeatureCard(
                        imagePath: 'assets/chilljar.jpg',
                        title: 'Chill Jar',
                        icon: Icons.bubble_chart,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ChillJarScreen(),
                            ),
                          );
                        },
                      ),
                      _buildFeatureCard(
                        imagePath: 'assets/chatroom.jpg',
                        title: 'Chatroom',
                        icon: Icons.chat_bubble_outline,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ChatroomMain(),
                            ),
                          );
                        },
                      ),
                      _buildFeatureCard(
                        imagePath: 'assets/word_scramble.jpg',
                        title: 'Word Scramble',
                        icon: Icons.extension,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const WordScrambleGame(),
                            ),
                          );
                        },
                      ),
                      _buildFeatureCard(
                        imagePath: 'assets/periods_tracker.jpg',
                        title: 'Periods Tracker',
                        icon: Icons.calendar_today,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const PeriodsTrackerPage(),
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
      },
    );
  }
}
