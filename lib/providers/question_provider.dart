import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import '../models/question.dart';
import '../database/database_helper.dart';

class QuestionProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();

  List<Question> _allQuestions = [];

  List<Question> get allQuestions => _allQuestions;

  List<String> _categories = [];

  List<String> get categories => _categories;

  int _totalCount = 0;

  int get totalCount => _totalCount;

  bool _isLoading = true;

  bool get isLoading => _isLoading;

  bool _dbAvailable = true;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      // 先从 JSON 导入数据库
      await _db.importFromJson();
      _allQuestions = await _db.getAllQuestions();
      _categories = await _db.getCategories();
      _totalCount = _allQuestions.length;
      _dbAvailable = true;
    } catch (e) {
      // 数据库不可用，直接从 JSON 读
      _dbAvailable = false;
      final jsonString = await rootBundle.loadString('assets/questions.json');
      final List<dynamic> jsonList = json.decode(jsonString);
      _allQuestions = jsonList.map((item) =>
          Question.fromMap({
            'id': null,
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
          })).toList();

      _categories = _allQuestions
          .map((q) => q.category)
          .toSet()
          .toList()
        ..sort();
      _totalCount = _allQuestions.length;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<List<Question>> getQuestionsByCategory(String category) async {
    if (_dbAvailable) return await _db.getQuestionsByCategory(category);
    return _allQuestions.where((q) => q.category == category).toList();
  }

  Future<List<Question>> getRandomQuestions(int count) async {
    final list = _dbAvailable ? await _db.getAllQuestions() : List<
        Question>.from(_allQuestions);
    list.shuffle();
    return list.take(count).toList();
  }

  Future<void> toggleBookmark(int questionId) async {
    if (_dbAvailable) await _db.toggleBookmark(questionId);
    notifyListeners();
  }

  Future<bool> isBookmarked(int questionId) async {
    if (!_dbAvailable) return false;
    return await _db.isBookmarked(questionId);
  }

  Future<List<Question>> getBookmarkedQuestions() async {
    if (!_dbAvailable) return [];
    return await _db.getBookmarkedQuestions();
  }

  Future<void> addWrongAnswer(int questionId) async {
    if (_dbAvailable) await _db.addWrongAnswer(questionId);
  }

  Future<List<Question>> getWrongQuestions() async {
    if (!_dbAvailable) return [];
    return await _db.getWrongQuestions();
  }

  Future<void> addExamRecord(int score, int total, int timeSpent,
      String result) async {
    if (_dbAvailable) await _db.addExamRecord(score, total, timeSpent, result);
  }

  Future<List<Map<String, dynamic>>> getExamRecords() async {
    if (!_dbAvailable) return [];
    return await _db.getExamRecords();
  }
}