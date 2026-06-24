import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/question.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'jp_driving_test.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE questions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category TEXT NOT NULL,
        japanese TEXT NOT NULL,
        chinese TEXT NOT NULL,
        english TEXT,
        vietnamese TEXT,
        thai TEXT,
        indonesian TEXT,
        nepali TEXT,
        answer INTEGER NOT NULL,
        explanationJa TEXT,
        explanationZh TEXT,
        imagePath TEXT,
        categoryId INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE bookmarks(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        questionId INTEGER NOT NULL,
        FOREIGN KEY (questionId) REFERENCES questions(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE wrong_answers(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        questionId INTEGER NOT NULL,
        wrongCount INTEGER DEFAULT 1,
        FOREIGN KEY (questionId) REFERENCES questions(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE exam_records(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        score INTEGER NOT NULL,
        totalQuestions INTEGER NOT NULL,
        timeSpent INTEGER NOT NULL,
        result TEXT NOT NULL
      )
    ''');
  }

  Future<void> importFromJson() async {
    final db = await database;
    final jsonString = await rootBundle.loadString('assets/questions.json');
    final List<dynamic> jsonList = json.decode(jsonString);

    final count = await getQuestionCount();
    if (count > 0) return; // 已有数据就不重复导入

    final batch = db.batch();
    for (var item in jsonList) {
      batch.insert('questions', {
        'category': item['category'] ?? '',
        'japanese': item['japanese'] ?? '',
        'chinese': item['chinese'] ?? '',
        'english': item['english'],
        'vietnamese': item['vietnamese'],
        'thai': item['thai'],
        'indonesian': item['indonesian'],
        'nepali': item['nepali'],
        'answer': item['answer'] == true ? 1 : 0,
        'explanationJa': item['explanationJa'],
        'explanationZh': item['explanationZh'],
        'imagePath': item['imagePath'],
        'categoryId': item['categoryId'],
      });
    }
    await batch.commit(noResult: true);
  }

  Future<List<Question>> getAllQuestions() async {
    final db = await database;
    final maps = await db.query('questions');
    return maps.map((map) => Question.fromMap(map)).toList();
  }

  Future<List<Question>> getQuestionsByCategory(String category) async {
    final db = await database;
    final maps = await db.query(
      'questions',
      where: 'category = ?',
      whereArgs: [category],
    );
    return maps.map((map) => Question.fromMap(map)).toList();
  }

  Future<List<String>> getCategories() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT DISTINCT category FROM questions ORDER BY category'
    );
    return result.map((r) => r['category'] as String).toList();
  }

  Future<int> getQuestionCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM questions');
    return result.first['count'] as int;
  }

  Future<List<Question>> getRandomQuestions(int count) async {
    final db = await database;
    final maps = await db.rawQuery(
      'SELECT * FROM questions ORDER BY RANDOM() LIMIT ?',
      [count],
    );
    return maps.map((map) => Question.fromMap(map)).toList();
  }

  Future<void> toggleBookmark(int questionId) async {
    final db = await database;
    final existing = await db.query(
      'bookmarks',
      where: 'questionId = ?',
      whereArgs: [questionId],
    );
    if (existing.isEmpty) {
      await db.insert('bookmarks', {'questionId': questionId});
    } else {
      await db.delete(
        'bookmarks',
        where: 'questionId = ?',
        whereArgs: [questionId],
      );
    }
  }

  Future<bool> isBookmarked(int questionId) async {
    final db = await database;
    final result = await db.query(
      'bookmarks',
      where: 'questionId = ?',
      whereArgs: [questionId],
    );
    return result.isNotEmpty;
  }

  Future<List<Question>> getBookmarkedQuestions() async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT q.* FROM questions q
      INNER JOIN bookmarks b ON q.id = b.questionId
    ''');
    return maps.map((map) => Question.fromMap(map)).toList();
  }

  Future<void> addWrongAnswer(int questionId) async {
    final db = await database;
    final existing = await db.query(
      'wrong_answers',
      where: 'questionId = ?',
      whereArgs: [questionId],
    );
    if (existing.isEmpty) {
      await db.insert('wrong_answers', {'questionId': questionId});
    } else {
      await db.update(
        'wrong_answers',
        {'wrongCount': (existing.first['wrongCount'] as int) + 1},
        where: 'questionId = ?',
        whereArgs: [questionId],
      );
    }
  }

  Future<List<Question>> getWrongQuestions() async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT q.* FROM questions q
      INNER JOIN wrong_answers w ON q.id = w.questionId
      ORDER BY w.wrongCount DESC
    ''');
    return maps.map((map) => Question.fromMap(map)).toList();
  }

  Future<void> addExamRecord(int score, int total, int timeSpent, String result) async {
    final db = await database;
    await db.insert('exam_records', {
      'date': DateTime.now().toIso8601String(),
      'score': score,
      'totalQuestions': total,
      'timeSpent': timeSpent,
      'result': result,
    });
  }

  Future<List<Map<String, dynamic>>> getExamRecords() async {
    final db = await database;
    return await db.query(
      'exam_records',
      orderBy: 'date DESC',
      limit: 20,
    );
  }

  Future<void> clearAll() async {
    final db = await database;
    await db.delete('questions');
    await db.delete('bookmarks');
    await db.delete('wrong_answers');
    await db.delete('exam_records');
  }
}