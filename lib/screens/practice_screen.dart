import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/question.dart';
import '../providers/question_provider.dart';

class PracticeScreen extends StatefulWidget {
  final String? category;
  final List<Question>? questions;
  final bool isExam;

  const PracticeScreen({
    super.key,
    this.category,
    this.questions,
    this.isExam = false,
  });

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  List<Question> _questions = [];
  int _currentIndex = 0;
  int? _selectedAnswer; // 0=×, 1=○, null=未选择
  bool _showExplanation = false;
  bool _isBookmarked = false;

  // 考试相关
  int _score = 0;
  int _remainingTime = 30 * 60; // 30分 = 1800秒
  bool _examFinished = false;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    final provider = context.read<QuestionProvider>();
    List<Question> questions;

    if (widget.questions != null) {
      questions = widget.questions!;
    } else if (widget.category != null) {
      questions = await provider.getQuestionsByCategory(widget.category!);
    } else {
      questions = await provider.getRandomQuestions(10);
    }

    if (widget.isExam && questions.length > 50) {
      questions = questions.sublist(0, 50);
    }

    setState(() {
      _questions = questions;
      _checkBookmark();
    });

    if (widget.isExam) {
      _startTimer();
    }
  }

  void _startTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted && !_examFinished) {
        setState(() {
          _remainingTime--;
        });
        if (_remainingTime > 0) {
          _startTimer();
        } else {
          _finishExam();
        }
      }
    });
  }

  Future<void> _checkBookmark() async {
    if (_questions.isEmpty) return;
    final provider = context.read<QuestionProvider>();
    final bookmarked = await provider.isBookmarked(_questions[_currentIndex].id!);
    setState(() => _isBookmarked = bookmarked);
  }

  void _selectAnswer(int answer) {
    if (_selectedAnswer != null) return;

    final isCorrect = answer == (_questions[_currentIndex].answer ? 1 : 0);
    setState(() {
      _selectedAnswer = answer;
      _showExplanation = true;
      if (isCorrect && widget.isExam) _score++;
    });

    if (!widget.isExam && !isCorrect) {
      context.read<QuestionProvider>().addWrongAnswer(_questions[_currentIndex].id!);
    }
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
        _showExplanation = false;
      });
      _checkBookmark();
    } else if (widget.isExam) {
      _finishExam();
    } else {
      _showCompleteDialog();
    }
  }

  void _finishExam() {
    setState(() => _examFinished = true);
    final provider = context.read<QuestionProvider>();
    final total = _questions.length;
    final passed = _score >= total * 0.9; // 90%合格

    // 记录错题
    // 这里简化处理，考试结束弹结果
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('試験結果'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('スコア: $_score / $total'),
            const SizedBox(height: 8),
            Text(
              passed ? '合格！' : '不合格',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: passed ? Colors.green : Colors.red,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('戻る'),
          ),
        ],
      ),
    );
  }

  void _showCompleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('練習完了'),
        content: const Text('全ての問題を解答しました。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('練習')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final question = _questions[_currentIndex];
    final correctAnswer = question.answer ? '○' : '×';

    return Scaffold(
      appBar: AppBar(
        title: Text('${_currentIndex + 1} / ${_questions.length}'),
        actions: [
          if (!widget.isExam)
            IconButton(
              icon: Icon(
                _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                color: _isBookmarked ? Colors.yellow : null,
              ),
              onPressed: () async {
                await context.read<QuestionProvider>().toggleBookmark(question.id!);
                _checkBookmark();
              },
            ),
        ],
      ),
      body: Column(
        children: [
          if (widget.isExam)
            LinearProgressIndicator(
              value: _remainingTime / (30 * 60),
              backgroundColor: Colors.grey[200],
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 分类标签
                  if (!widget.isExam)
                    Chip(
                      label: Text(question.category),
                      backgroundColor: Colors.blue[50],
                    ),
                  const SizedBox(height: 12),
                  // 日文题目
                  Text(
                    question.japanese,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  // 中文题目
                  Text(
                    question.chinese,
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  // 答题按钮
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _selectedAnswer == null ? () => _selectAnswer(0) : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _selectedAnswer == 0
                                ? (0 == (question.answer ? 1 : 0) ? Colors.green : Colors.red)
                                : null,
                            padding: const EdgeInsets.symmetric(vertical: 20),
                          ),
                          child: const Text('×', style: TextStyle(fontSize: 24)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _selectedAnswer == null ? () => _selectAnswer(1) : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _selectedAnswer == 1
                                ? (1 == (question.answer ? 1 : 0) ? Colors.green : Colors.red)
                                : null,
                            padding: const EdgeInsets.symmetric(vertical: 20),
                          ),
                          child: const Text('○', style: TextStyle(fontSize: 24)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // 答案解析
                  if (_showExplanation) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('正解: $correctAnswer',
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          if (question.explanationZh != null)
                            Text(question.explanationZh!),
                          const SizedBox(height: 4),
                          if (question.explanationJa != null)
                            Text(question.explanationJa!,
                                style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _nextQuestion,
                        child: Text(
                          _currentIndex == _questions.length - 1
                              ? (widget.isExam ? '結果を見る' : '完了')
                              : '次の問題',
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}