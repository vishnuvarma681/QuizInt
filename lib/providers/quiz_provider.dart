import 'dart:async';
import 'package:flutter/material.dart';
import '../models/quiz_question.dart';
import '../services/api_service.dart';

class QuizProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  // Selected config
  String? _selectedDomain;
  String? _selectedDifficulty;

  // Quiz load states
  bool _isLoading = false;
  String? _errorMessage;

  // Quiz active states
  List<QuizQuestion> _questions = [];
  int _currentQuestionIndex = 0;
  bool _isQuizSubmitted = false;

  // Timer fields
  Timer? _timer;
  int _remainingSeconds = 1800; // 30 minutes in seconds

  // Getters
  String? get selectedDomain => _selectedDomain;
  String? get selectedDifficulty => _selectedDifficulty;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<QuizQuestion> get questions => _questions;
  int get currentQuestionIndex => _currentQuestionIndex;
  bool get isQuizSubmitted => _isQuizSubmitted;
  int get remainingSeconds => _remainingSeconds;
  
  // Progress ratio (0.0 to 1.0)
  double get quizProgress {
    if (_questions.isEmpty) return 0.0;
    return (_currentQuestionIndex + 1) / _questions.length;
  }

  // Answered questions count
  int get answeredCount {
    return _questions.where((q) => q.isAnswered).length;
  }

  // Time formatting utility (MM:SS)
  String get formattedRemainingTime {
    final minutes = (_remainingSeconds / 60).floor().toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void selectDomain(String domain) {
    _selectedDomain = domain;
    _selectedDifficulty = null; // Reset difficulty when domain changes
    _errorMessage = null;
    notifyListeners();
  }

  void selectDifficulty(String difficulty) {
    _selectedDifficulty = difficulty;
    _errorMessage = null;
    notifyListeners();
  }

  // Fetch quiz and initiate timer
  Future<bool> loadQuiz() async {
    if (_selectedDomain == null || _selectedDifficulty == null) {
      _errorMessage = 'Please select both domain and difficulty.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    _questions = [];
    _currentQuestionIndex = 0;
    _isQuizSubmitted = false;
    _remainingSeconds = 1800; // Reset to 30 mins
    notifyListeners();

    try {
      _questions = await _apiService.generateQuiz(_selectedDomain!, _selectedDifficulty!);
      _isLoading = false;
      _startTimer();
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        notifyListeners();
      } else {
        submitQuiz(); // Auto submit when time runs out
      }
    });
  }

  void selectAnswer(String option) {
    if (_isQuizSubmitted || _questions.isEmpty) return;
    _questions[_currentQuestionIndex].selectedAnswer = option;
    notifyListeners();
  }

  void nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      _currentQuestionIndex++;
      notifyListeners();
    }
  }

  void previousQuestion() {
    if (_currentQuestionIndex > 0) {
      _currentQuestionIndex--;
      notifyListeners();
    }
  }

  void goToQuestion(int index) {
    if (index >= 0 && index < _questions.length) {
      _currentQuestionIndex = index;
      notifyListeners();
    }
  }

  void submitQuiz() {
    if (_isQuizSubmitted) return;
    _timer?.cancel();
    _isQuizSubmitted = true;
    notifyListeners();
  }

  void resetQuiz() {
    _timer?.cancel();
    _questions = [];
    _currentQuestionIndex = 0;
    _isQuizSubmitted = false;
    _remainingSeconds = 1800;
    _errorMessage = null;
    // Keep domain and difficulty selected for easy retaking
    notifyListeners();
  }

  void fullReset() {
    _timer?.cancel();
    _selectedDomain = null;
    _selectedDifficulty = null;
    _questions = [];
    _currentQuestionIndex = 0;
    _isQuizSubmitted = false;
    _remainingSeconds = 1800;
    _errorMessage = null;
    notifyListeners();
  }

  // Statistics calculation for results
  int get correctAnswersCount {
    return _questions.where((q) => q.isCorrect).length;
  }

  int get wrongAnswersCount {
    return _questions.where((q) => q.isAnswered && !q.isCorrect).length;
  }

  int get unattemptedCount {
    return _questions.where((q) => !q.isAnswered).length;
  }

  double get scorePercentage {
    if (_questions.isEmpty) return 0.0;
    return (correctAnswersCount / _questions.length) * 100.0;
  }

  String get performanceMessage {
    final pct = scorePercentage;
    if (pct >= 90) return 'Excellent';
    if (pct >= 75) return 'Very Good';
    if (pct >= 60) return 'Good';
    if (pct >= 40) return 'Average';
    return 'Needs Improvement';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
