class Question {
  final int? id;
  final String category;
  final String japanese;
  final String chinese;
  final String? english;
  final String? vietnamese;
  final String? thai;
  final String? indonesian;
  final String? nepali;
  final bool answer;
  final String? explanationJa;
  final String? explanationZh;
  final String? imagePath;
  final int? categoryId;

  Question({
    this.id,
    required this.category,
    required this.japanese,
    required this.chinese,
    this.english,
    this.vietnamese,
    this.thai,
    this.indonesian,
    this.nepali,
    required this.answer,
    this.explanationJa,
    this.explanationZh,
    this.imagePath,
    this.categoryId,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'category': category,
        'japanese': japanese,
        'chinese': chinese,
        'english': english,
        'vietnamese': vietnamese,
        'thai': thai,
        'indonesian': indonesian,
        'nepali': nepali,
        'answer': answer ? 1 : 0,
        'explanationJa': explanationJa,
        'explanationZh': explanationZh,
        'imagePath': imagePath,
        'categoryId': categoryId,
      };

  factory Question.fromMap(Map<String, dynamic> map) => Question(
        id: map['id'] as int?,
        category: map['category'] as String,
        japanese: map['japanese'] as String,
        chinese: map['chinese'] as String,
        english: map['english'] as String?,
        vietnamese: map['vietnamese'] as String?,
        thai: map['thai'] as String?,
        indonesian: map['indonesian'] as String?,
        nepali: map['nepali'] as String?,
        answer: map['answer'] == 1,
        explanationJa: map['explanationJa'] as String?,
        explanationZh: map['explanationZh'] as String?,
        imagePath: map['imagePath'] as String?,
        categoryId: map['categoryId'] as int?,
      );
}