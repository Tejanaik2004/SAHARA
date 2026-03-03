import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class MedicationsPage extends StatefulWidget {
  const MedicationsPage({super.key});

  @override
  State<MedicationsPage> createState() => _MedicationsPageState();
}

class _MedicationsPageState extends State<MedicationsPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  final TextEditingController _medicineController = TextEditingController();
  final TextEditingController _dosageController = TextEditingController();
  TimeOfDay? selectedTime;

  @override
  void initState() {
    super.initState();
    tz.initializeTimeZones();
    _initializeNotifications();
    _rescheduleNotifications();
  }

  Future<void> _initializeNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await _flutterLocalNotificationsPlugin.initialize(initializationSettings);
  }

  Future<void> _rescheduleNotifications() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final meds = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('medications')
        .get();

    for (var med in meds.docs) {
      final data = med.data();
      final hour = data['hour'];
      final minute = data['minute'];
      final name = data['medicine'];
      if (hour != null && minute != null) {
        await _scheduleNotification(
            TimeOfDay(hour: hour, minute: minute), name, med.id.hashCode);
      }
    }
  }

  Future<void> _scheduleNotification(
      TimeOfDay time, String medicine, int id) async {
    final now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledTime = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    await _flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      'Medication Reminder',
      'Time to take your medicine: $medicine',
      scheduledTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'medication_channel',
          'Medication Reminders',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _addOrUpdateMedication({String? docId}) async {
    if (_medicineController.text.isEmpty || selectedTime == null) return;

    final user = _auth.currentUser;
    if (user == null) return;

    final formattedTime = DateFormat.jm().format(
        DateTime(0, 0, 0, selectedTime!.hour, selectedTime!.minute));

    final medication = {
      'medicine': _medicineController.text,
      'dosage': _dosageController.text,
      'time': formattedTime,
      'hour': selectedTime!.hour,
      'minute': selectedTime!.minute,
      'createdAt': FieldValue.serverTimestamp(),
    };

    if (docId == null) {
      final docRef = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('medications')
          .add(medication);
      await _scheduleNotification(
          selectedTime!, _medicineController.text, docRef.id.hashCode);
    } else {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('medications')
          .doc(docId)
          .update(medication);
      await _scheduleNotification(
          selectedTime!, _medicineController.text, docId.hashCode);
    }

    _medicineController.clear();
    _dosageController.clear();
    setState(() {
      selectedTime = null;
    });
  }

  Future<void> _deleteMedication(String docId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _flutterLocalNotificationsPlugin.cancel(docId.hashCode);
    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('medications')
        .doc(docId)
        .delete();
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time != null) {
      setState(() {
        selectedTime = time;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Medications"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Input fields
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                TextField(
                  controller: _medicineController,
                  decoration: const InputDecoration(labelText: "Medicine Name"),
                ),
                TextField(
                  controller: _dosageController,
                  decoration: const InputDecoration(labelText: "Dosage"),
                ),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: _pickTime,
                      child: const Text("Pick Time"),
                    ),
                    const SizedBox(width: 10),
                    Text(selectedTime == null
                        ? "No time selected"
                        : "Selected: ${selectedTime!.format(context)}"),
                  ],
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () => _addOrUpdateMedication(),
                  child: const Text("Add Medication"),
                ),
              ],
            ),
          ),

          const Divider(),

          // List of Medications
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection('users')
                  .doc(user?.uid)
                  .collection('medications')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final meds = snapshot.data!.docs;

                if (meds.isEmpty) {
                  return const Center(child: Text("No medications added yet."));
                }

                return ListView.builder(
                  itemCount: meds.length,
                  itemBuilder: (context, index) {
                    final med = meds[index];
                    final medData = med.data() as Map<String, dynamic>;
                    final time = medData['time'] ?? '';

                    return Card(
                      child: ListTile(
                        title: Text(
                            "${medData['medicine']} (${medData['dosage']})"),
                        subtitle: Text("Time: $time"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon:
                                  const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () {
                                _medicineController.text =
                                    medData['medicine'];
                                _dosageController.text = medData['dosage'];
                                selectedTime = TimeOfDay(
                                    hour: medData['hour'],
                                    minute: medData['minute']);

                                showDialog(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    title:
                                        const Text("Edit Medication"),
                                    content: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        TextField(
                                          controller: _medicineController,
                                          decoration: const InputDecoration(
                                              labelText: "Medicine Name"),
                                        ),
                                        TextField(
                                          controller: _dosageController,
                                          decoration: const InputDecoration(
                                              labelText: "Dosage"),
                                        ),
                                        ElevatedButton(
                                          onPressed: _pickTime,
                                          child: const Text("Pick Time"),
                                        ),
                                      ],
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          _addOrUpdateMedication(
                                              docId: med.id);
                                          Navigator.pop(context);
                                        },
                                        child: const Text("Save"),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete,
                                  color: Colors.red),
                              onPressed: () => _deleteMedication(med.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
