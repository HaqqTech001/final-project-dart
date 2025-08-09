import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:daily_mood_journal/widgets/mood_picker.dart';
import 'package:daily_mood_journal/db/database_helper.dart';
import 'package:daily_mood_journal/models/mood_entry.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with AutomaticKeepAliveClientMixin {
  final _noteController = TextEditingController();
  int _selectedMood = 2;
  late String _todayKey;
  bool _loading = true;

  final List<String> _emojis = ['😃', '🙂', '😐', '☹️', '😢'];

  @override
  void initState() {
    super.initState();
    _todayKey = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _loadToday();
  }

  Future<void> _loadToday() async {
    setState(() => _loading = true);
    final entry = await DatabaseHelper.instance.getEntryByDate(_todayKey);
    if (entry != null) {
      _selectedMood = entry.mood;
      _noteController.text = entry.note;
    } else {
      _selectedMood = 2;
      _noteController.text = '';
    }
    setState(() => _loading = false);
  }

  Future<void> _save() async {
    final now = DateTime.now();
    final entry = MoodEntry(
      date: _todayKey,
      mood: _selectedMood,
      note: _noteController.text.trim(),
      createdAt: now.millisecondsSinceEpoch,
    );
    await DatabaseHelper.instance.insertOrUpdate(entry);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved for today'), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final dateLabel = DateFormat('EEEE, MMM d').format(DateTime.now());
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 90),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(dateLabel, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Align(
                    alignment: Alignment.topLeft,
                    child: Text('How are you feeling today?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 12),
                  _loading
                      ? const SizedBox(height: 64, child: Center(child: CircularProgressIndicator()))
                      : MoodPicker(
                          selected: _selectedMood,
                          onChanged: (m) {
                            setState(() {
                              _selectedMood = m;
                            });
                          },
                        ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _noteController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFFF6F8FF),
                      hintText: 'Write a short note about your day...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _save,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6C8EF5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text('Save'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.black54),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Your entries are stored locally and available offline. You can edit or delete previous entries from History.',
                      style: TextStyle(color: Colors.black.withOpacity(0.7)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
