import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/reminder_providers.dart';
import '../../home/providers/car_providers.dart';

class RemindersPage extends ConsumerStatefulWidget {
  const RemindersPage({Key? key}) : super(key: key);

  @override
  ConsumerState<RemindersPage> createState() => _RemindersPageState();
}

class _RemindersPageState extends ConsumerState<RemindersPage> {
  static const primaryColor = Color(0xFF304FFE);

  @override
  Widget build(BuildContext context) {
    final selectedCar = ref.watch(selectedCarProvider);
    final remindersAsync = selectedCar != null
        ? ref.watch(pendingRemindersProvider(selectedCar.id))
        : null;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9F9FA),
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello User',
              style: TextStyle(
                  color: Colors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
            Text(
              'Your Reminders',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: primaryColor),
            onPressed: () {
              context.push('/add-reminder');
            },
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: CircleAvatar(
              backgroundImage: const AssetImage('assets/Profile.jpg'),
              radius: 20,
              onBackgroundImageError: (_, __) => const Icon(Icons.person),
            ),
          ),
        ],
      ),
      body: remindersAsync == null
          ? const Center(child: Text('Please select a car'))
          : remindersAsync.when(
              data: (reminders) {
                if (reminders.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.notifications_off,
                            size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        const Text('No pending reminders'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            context.push('/add-reminder');
                          },
                          child: const Text('Add Reminder'),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: reminders.length,
                  itemBuilder: (context, index) {
                    final reminder = reminders[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF304FFE)
                                        .withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.alarm,
                                    color: Color(0xFF304FFE),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        reminder.title,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        reminder.description,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Checkbox(
                                  value: reminder.isCompleted,
                                  onChanged: (value) {
                                    if (value != null) {
                                      ref.read(updateReminderProvider(
                                        reminder.copyWith(isCompleted: value),
                                      ));
                                    }
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Chip(
                                  avatar: const Icon(Icons.calendar_today,
                                      size: 16),
                                  label: Text(
                                    reminder.reminderDate
                                        .toString()
                                        .split(' ')[0],
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  backgroundColor: Colors.grey[200],
                                ),
                                const SizedBox(width: 8),
                                Chip(
                                  avatar: const Icon(Icons.timeline, size: 16),
                                  label: Text(
                                    '${reminder.mileageThreshold} km',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  backgroundColor: Colors.grey[200],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text('Error: $error')),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.push('/add-reminder');
        },
        backgroundColor: primaryColor,
        child: const Icon(Icons.add),
      ),
    );
  }
}
