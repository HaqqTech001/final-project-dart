import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:daily_mood_journal/db/database_helper.dart';
import 'package:daily_mood_journal/models/mood_entry.dart';
import 'package:daily_mood_journal/widgets/mood_card.dart';
import 'package:daily_mood_journal/widgets/mood_picker.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> with AutomaticKeepAliveClientMixin {
  List<MoodEntry> _entries = [];
  bool _loading = true;
  final List<String> _emojis = ['😃', '🙂', '😐', '☹️', '😢'];

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    setState(() => _loading = true);
    _entries = await DatabaseHelper.instance.getAllEntries();
    setState(() => _loading = false);
  }

  Future<void> _deleteEntry(MoodEntry entry) async {
    if (entry.id != null) {
      await DatabaseHelper.instance.deleteEntry(entry.id!);
      await _loadEntries();
    }
  }

  Future<void> _showEditModal(MoodEntry entry) async {
    final noteController = TextEditingController(text: entry.note);
    int selected = entry.mood;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.55,
          maxChildSize: 0.9,
          minChildSize: 0.3,
          builder: (_, controller) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
              ),
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
              child: ListView(
                controller: controller,
                children: [
                  Center(
                    child: Container(
                      width: 48,
                      height: 6,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    DateFormat('EEEE, MMM d, yyyy').format(DateTime.parse(entry.date)),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  MoodPicker(
                    selected: selected,
                    onChanged: (m) {
                      selected = m;
                      // force rebuild of bottom sheet UI
                      (context as Element).markNeedsBuild();
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFFF6F8FF),
                      hintText: 'Note',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            final updated = entry.copyWith(
                              mood: selected,
                              note: noteController.text.trim(),
                              createdAt: DateTime.now().millisecondsSinceEpoch,
                            );
                            await DatabaseHelper.instance.updateEntry(updated);
                            Navigator.of(ctx).pop();
                            await _loadEntries();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6C8EF5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text('Save changes'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  bool get wantKeepAlive => true;

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text('No entries yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            SizedBox(height: 8),
            Text('When you save a mood for today it will appear here in your history.', textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return RefreshIndicator(
      onRefresh: _loadEntries,
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : _entries.isEmpty
              ? ListView(padding: const EdgeInsets.only(top: 80), children: [_buildEmpty()])
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 12, bottom: 80),
                  itemCount: _entries.length,
                  itemBuilder: (context, index) {
                    final e = _entries[index];
                    final dateLabel = DateFormat('EEE, MMM d').format(DateTime.parse(e.date));
                    return Dismissible(
                      key: ValueKey(e.id ?? e.date),
                      background: Container(
                        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                        padding: const EdgeInsets.only(left: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFCDD2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.centerLeft,
                        child: const Icon(Icons.delete, color: Colors.red),
                      ),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (_) async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Delete entry'),
                            content: const Text('Are you sure you want to delete this entry?'),
                            actions: [
                              TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
                              TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Delete')),
                            ],
                          ),
                        );
                        return confirmed ?? false;
                      },
                      onDismissed: (_) async {
                        await _deleteEntry(e);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Entry deleted')));
                        }
                      },
                      child: MoodCard(
                        emoji: ['😃', '🙂', '😐', '☹️', '😢'][e.mood],
                        title: dateLabel,
                        subtitle: e.note.isEmpty ? 'No note' : e.note,
                        onTap: () => _showEditModal(e),
                      ),
                    );
                  },
                ),
    );
  }
}
