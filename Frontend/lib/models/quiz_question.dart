class QuizQuestion {
  final String question;
  final List<String> options;
  final String correctAnswer;
  String? selectedAnswer;

  QuizQuestion({
    required this.question,
    required this.options,
    required this.correctAnswer,
    this.selectedAnswer,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    // Parse options safely as List<String>
    var optionsList = (json['options'] as List? ?? [])
        .map((e) => e.toString())
        .toList();

    return QuizQuestion(
      question: json['question'] as String? ?? '',
      options: optionsList,
      correctAnswer: json['correctAnswer'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'question': question,
      'options': options,
      'correctAnswer': correctAnswer,
    };
  }

  bool get isAnswered => selectedAnswer != null;
  bool get isCorrect => selectedAnswer != null && selectedAnswer!.trim() == correctAnswer.trim();
}
