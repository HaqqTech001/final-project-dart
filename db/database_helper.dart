import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:daily_mood_journal/models/mood_entry.dart';

class DatabaseHelper {
  static const _dbName = 'daily_mood.db';
  static const _dbVersion = 1;
  static const table = 'entries';

  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  Database? _database;

  Future<void> init() async {
    if (_database != null) return;
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, _dbName);
    _database = await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $table (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL UNIQUE,
        mood INTEGER NOT NULL,
        note TEXT,
        createdAt INTEGER
      )
    ''');
  }

  Future<Database> get database async {
    if (_database == null) {
      await init();
    }
    return _database!;
  }

  Future<MoodEntry?> getEntryByDate(String date) async {
    final db = await database;
    final maps = await db.query(
      table,
      where: 'date = ?',
      whereArgs: [date],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return MoodEntry.fromMap(maps.first);
    }
    return null;
  }

  Future<int> insertEntry(MoodEntry entry) async {
    final db = await database;
    return await db.insert(table, entry.toMap());
  }

  Future<int> updateEntry(MoodEntry entry) async {
    final db = await database;
    return await db.update(
      table,
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  Future<int> insertOrUpdate(MoodEntry entry) async {
    final db = await database;
    // try update by date
    final existing = await getEntryByDate(entry.date);
    if (existing != null) {
      final updated = existing.copyWith(
        mood: entry.mood,
        note: entry.note,
        createdAt: entry.createdAt,
      );
      return await updateEntry(updated);
    } else {
      return await insertEntry(entry);
    }
  }

  Future<List<MoodEntry>> getAllEntries() async {
    final db = await database;
    final maps = await db.query(
      table,
      orderBy: 'date DESC',
    );
    return maps.map((m) => MoodEntry.fromMap(m)).toList();
  }

  Future<List<MoodEntry>> getEntriesBetween(String startDate, String endDate) async {
    final db = await database;
    final maps = await db.query(
      table,
      where: 'date BETWEEN ? AND ?',
      whereArgs: [startDate, endDate],
      orderBy: 'date ASC',
    );
    return maps.map((m) => MoodEntry.fromMap(m)).toList();
  }

  Future<int> deleteEntry(int id) async {
    final db = await database;
    return await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }
}
