import 'package:flutter_test/flutter_test.dart';
import 'package:techquiz_flutter/models/quiz_question.dart';

void main() {
  test('QuizQuestion model parses correctly', () {
    final json = {
      'question': 'What is Flutter?',
      'options': ['A framework', 'A programming language', 'A database', 'An OS'],
      'correctAnswer': 'A framework'
    };

    final question = QuizQuestion.fromJson(json);

    expect(question.question, 'What is Flutter?');
    expect(question.options.length, 4);
    expect(question.correctAnswer, 'A framework');
    expect(question.selectedAnswer, isNull);
    expect(question.isCorrect, isFalse);

    question.selectedAnswer = 'A framework';
    expect(question.isCorrect, isTrue);
  });
}
