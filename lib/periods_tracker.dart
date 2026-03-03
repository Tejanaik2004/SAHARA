import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzData;

class PeriodsTrackerPage extends StatefulWidget {
  const PeriodsTrackerPage({super.key});

  @override
  State<PeriodsTrackerPage> createState() => _PeriodsTrackerPageState();
}

class _PeriodsTrackerPageState extends State<PeriodsTrackerPage> {
  DateTime? _lastPeriodDate;
  final TextEditingController _cycleLengthController = TextEditingController();
  bool _isSaving = false;

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    _initNotifications();
  }

  // Init local notifications
  void _initNotifications() async {
    tzData.initializeTimeZones();
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const initSettings =
        InitializationSettings(android: androidInit, iOS: iosInit);
    await _notificationsPlugin.initialize(initSettings);
  }

  // Schedule reminder notification
  Future<void> _scheduleReminder(DateTime date) async {
    await _notificationsPlugin.zonedSchedule(
      0,
      'Period Reminder',
      'It might be time to update your period tracker.',
      tz.TZDateTime.from(date, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'period_channel',
          'Period Tracker Reminders',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  // Save data to Firestore
  Future<void> _savePeriodData() async {
    if (_lastPeriodDate == null || _cycleLengthController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception("User not logged in");

      final cycleLength = int.parse(_cycleLengthController.text);

      await FirebaseFirestore.instance
          .collection("period_tracker")
          .doc(user.uid)
          .collection("entries")
          .add({
        "uid": user.uid,
        "last_period_date": Timestamp.fromDate(_lastPeriodDate!),
        "cycle_length": cycleLength,
        "saved_at": FieldValue.serverTimestamp(),
      });

      // Schedule reminder notification
      final reminderDate = _lastPeriodDate!.add(Duration(days: cycleLength));
      await _scheduleReminder(reminderDate);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Data saved successfully")),
      );

      setState(() {
        _lastPeriodDate = null;
        _cycleLengthController.clear();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => _isSaving = false);
    }
  }

  // Pick date
  Future<void> _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _lastPeriodDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    setState(() => _lastPeriodDate = picked);
  }

  // Delete entry
  Future<void> _deleteEntry(String docId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance
          .collection("period_tracker")
          .doc(user.uid)
          .collection("entries")
          .doc(docId)
          .delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Entry deleted")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Periods Tracker"),
        backgroundColor: Colors.pinkAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Date Picker
            ListTile(
              title: Text(
                _lastPeriodDate == null
                    ? "Select Last Period Date"
                    : "Last Period Date: ${_lastPeriodDate!.toLocal().toString().split(' ')[0]}",
              ),
              trailing: const Icon(Icons.calendar_today, color: Colors.pink),
              onTap: _pickDate,
            ),
            const SizedBox(height: 16),

            // Cycle length
            TextField(
              controller: _cycleLengthController,
              decoration: const InputDecoration(
                labelText: "Cycle Length (in days)",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),

            // Save button
            ElevatedButton.icon(
              onPressed: _isSaving ? null : _savePeriodData,
              icon: const Icon(Icons.save),
              label:
                  _isSaving ? const Text("Saving...") : const Text("Save Data"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pinkAccent,
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
            const SizedBox(height: 24),
            const Divider(),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Past Period Dates",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),

            // History list
            Expanded(
              child: user == null
                  ? const Center(child: Text("Please log in to see history"))
                  : StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection("period_tracker")
                          .doc(user.uid)
                          .collection("entries")
                          .orderBy("last_period_date", descending: true)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return const Center(
                              child: Text("No past records found"));
                        }

                        final docs = snapshot.data!.docs;
                        return ListView.builder(
                          itemCount: docs.length,
                          itemBuilder: (context, index) {
                            final doc = docs[index];
                            final data =
                                doc.data() as Map<String, dynamic>;
                            final date =
                                (data["last_period_date"] as Timestamp)
                                    .toDate();
                            final cycle = data["cycle_length"];

                            return ListTile(
                              leading: const Icon(Icons.favorite,
                                  color: Colors.pink),
                              title: Text(
                                  "Date: ${date.toLocal().toString().split(' ')[0]}"),
                              subtitle: Text("Cycle Length: $cycle days"),
                              onLongPress: () {
                                showDialog(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    title: const Text("Delete Entry?"),
                                    content: const Text(
                                        "Are you sure you want to delete this entry?"),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context),
                                        child: const Text("Cancel"),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                          _deleteEntry(doc.id);
                                        },
                                        child: const Text("Delete",
                                            style: TextStyle(
                                                color: Colors.red)),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
