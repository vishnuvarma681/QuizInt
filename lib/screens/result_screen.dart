import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quiz_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_button.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final quizProvider = Provider.of<QuizProvider>(context);
    final score = quizProvider.correctAnswersCount;
    final total = quizProvider.questions.length;
    final percentage = quizProvider.scorePercentage;
    final performance = quizProvider.performanceMessage;
    
    // Determine color based on score
    Color performanceColor;
    IconData performanceIcon;
    if (percentage >= 75) {
      performanceColor = AppTheme.successColor;
      performanceIcon = Icons.military_tech_outlined;
    } else if (percentage >= 50) {
      performanceColor = AppTheme.secondaryColor;
      performanceIcon = Icons.thumb_up_alt_outlined;
    } else {
      performanceColor = AppTheme.accentColor;
      performanceIcon = Icons.trending_down_outlined;
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Quiz Results'),
        automaticallyImplyLeading: false, // Disallow sliding back to active quiz
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Performance Card
                Card(
                  color: Colors.white,
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 24.0),
                    child: Column(
                      children: [
                        // Circle score view
                        Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: performanceColor.withOpacity(0.3),
                              width: 8,
                            ),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${percentage.toStringAsFixed(0)}%',
                                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                        color: AppTheme.textPrimaryColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Score',
                                  style: TextStyle(
                                    color: AppTheme.textSecondaryColor,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        
                        // Performance Banner/Badge
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(performanceIcon, color: performanceColor, size: 28),
                            const SizedBox(width: 8),
                            Text(
                              performance.toUpperCase(),
                              style: TextStyle(
                                color: performanceColor,
                                fontWeight: FontWeight.w800,
                                fontSize: 20,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'You got $score out of $total questions correct.',
                          style: TextStyle(
                            color: AppTheme.textSecondaryColor,
                            fontSize: 15,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                
                // Detailed Stats Grid
                Row(
                  children: [
                    // Correct Count Card
                    Expanded(
                      child: Card(
                        color: Colors.white,
                        elevation: 1,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              const Icon(Icons.check_circle_outline, color: AppTheme.successColor, size: 24),
                              const SizedBox(height: 8),
                              Text(
                                '$score',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.textPrimaryColor),
                              ),
                              const SizedBox(height: 2),
                              const Text('Correct', style: TextStyle(color: AppTheme.textSecondaryColor, fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Incorrect Count Card
                    Expanded(
                      child: Card(
                        color: Colors.white,
                        elevation: 1,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              const Icon(Icons.cancel_outlined, color: AppTheme.accentColor, size: 24),
                              const SizedBox(height: 8),
                              Text(
                                '${quizProvider.wrongAnswersCount}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.textPrimaryColor),
                              ),
                              const SizedBox(height: 2),
                              const Text('Incorrect', style: TextStyle(color: AppTheme.textSecondaryColor, fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Unattempted Count Card
                    Expanded(
                      child: Card(
                        color: Colors.white,
                        elevation: 1,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              const Icon(Icons.help_outline, color: AppTheme.textSecondaryColor, size: 24),
                              const SizedBox(height: 8),
                              Text(
                                '${quizProvider.unattemptedCount}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.textPrimaryColor),
                              ),
                              const SizedBox(height: 2),
                              const Text('Skipped', style: TextStyle(color: AppTheme.textSecondaryColor, fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 36),
                
                // Action Buttons
                CustomButton(
                  text: 'Retake Quiz (New AI Questions)',
                  icon: Icons.refresh,
                  onPressed: () {
                    // Reset quiz details (clearing previous questions/answers but retaining domain/difficulty)
                    quizProvider.resetQuiz();
                    // Navigate to Quiz Screen which triggers a new API request
                    Navigator.of(context).pushReplacementNamed('/quiz');
                  },
                ),
                const SizedBox(height: 16),
                CustomButton(
                  text: 'Back to Home',
                  icon: Icons.home_outlined,
                  isOutlined: true,
                  onPressed: () {
                    quizProvider.fullReset();
                    Navigator.of(context).pushNamedAndRemoveUntil('/home', (route) => false);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
