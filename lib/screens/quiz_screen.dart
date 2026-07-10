import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quiz_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/loading_view.dart';
import '../widgets/error_view.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}



class _QuizScreenState extends State<QuizScreen> {
  @override
  void initState() {
    super.initState();
    // Start loading the quiz once the screen is opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<QuizProvider>(context, listen: false).loadQuiz();
    });
  }

  // Handle confirmation dialog on manually submitting the quiz
  Future<void> _confirmSubmission(QuizProvider provider) async {
    final unanswered = provider.questions.length - provider.answeredCount;
    final message = unanswered > 0
        ? 'You have left $unanswered questions unanswered. Are you sure you want to submit?'
        : 'Are you sure you want to submit your quiz and view your results?';

    final shouldSubmit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Submit Quiz'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Submit', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
          ),
        ],
      ),
    );

    if (shouldSubmit == true) {
      provider.submitQuiz();
    }
  }

  @override
  Widget build(BuildContext context) {
    final quizProvider = Provider.of<QuizProvider>(context);

    // Watch for automatic timer submission and push to results
    if (quizProvider.isQuizSubmitted && quizProvider.questions.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.of(context).pushReplacementNamed('/result');
        }
      });
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text('${quizProvider.selectedDomain ?? 'Quiz'} - ${quizProvider.selectedDifficulty ?? 'Medium'}'),
        automaticallyImplyLeading: false, // Prevent accidental back button press during active quiz
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () async {
            // Confirm exiting
            final shouldExit = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Exit Quiz'),
                content: const Text('Are you sure you want to exit? Your progress will be lost.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Exit', style: TextStyle(color: AppTheme.accentColor)),
                  ),
                ],
              ),
            );

            if (shouldExit == true && context.mounted) {
              quizProvider.resetQuiz();
              Navigator.of(context).pop();
            }
          },
          tooltip: 'Exit Quiz',
        ),
        actions: [
          if (!quizProvider.isLoading && quizProvider.errorMessage == null && quizProvider.questions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 12.0),
              child: TextButton.icon(
                onPressed: () => _confirmSubmission(quizProvider),
                icon: const Icon(Icons.done_all, color: AppTheme.primaryColor),
                label: const Text('Submit', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Builder(
          builder: (context) {
            if (quizProvider.isLoading) {
              return const LoadingView();
            }

            if (quizProvider.errorMessage != null) {
              return ErrorView(
                message: quizProvider.errorMessage!,
                onRetry: () => quizProvider.loadQuiz(),
              );
            }

            if (quizProvider.questions.isEmpty) {
              return const Center(child: Text('No questions loaded.'));
            }

            final currentQuestion = quizProvider.questions[quizProvider.currentQuestionIndex];
            final timerUrgent = quizProvider.remainingSeconds < 180; // less than 3 minutes (red alert)

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Timer & Counter Progress Header Row
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Question Count Label
                      Text(
                        'Question ${quizProvider.currentQuestionIndex + 1} of ${quizProvider.questions.length}',
                        style: const TextStyle(
                          color: AppTheme.textPrimaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      
                      // Remaining Timer Label
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: timerUrgent 
                              ? AppTheme.accentColor.withOpacity(0.12)
                              : AppTheme.primaryColor.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: timerUrgent ? AppTheme.accentColor : AppTheme.primaryColor.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.timer_outlined,
                              size: 18,
                              color: timerUrgent ? AppTheme.accentColor : AppTheme.primaryColor,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              quizProvider.formattedRemainingTime,
                              style: TextStyle(
                                color: timerUrgent ? AppTheme.accentColor : AppTheme.primaryColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Linear Quiz Progress Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 4.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: quizProvider.quizProgress,
                      minHeight: 8,
                      backgroundColor: const Color(0xFFE2E8F0),
                      valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                    ),
                  ),
                ),
                
                // Question text and option details
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Question Card
                          Card(
                            color: Colors.white,
                            elevation: 1.5,
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    currentQuestion.question,
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                          color: AppTheme.textPrimaryColor,
                                          fontWeight: FontWeight.bold,
                                          height: 1.4,
                                          fontSize: 18,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          
                          // Options selection
                          ...currentQuestion.options.map((option) {
                            final isSelected = currentQuestion.selectedAnswer == option;

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                decoration: BoxDecoration(
                                  color: isSelected ? const Color(0xFFEEF2FF) : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected ? AppTheme.primaryColor : const Color(0xFFE2E8F0),
                                    width: isSelected ? 2.0 : 1.0,
                                  ),
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () {
                                      quizProvider.selectAnswer(option);
                                    },
                                    borderRadius: BorderRadius.circular(12),
                                    child: Padding(
                                      padding: const EdgeInsets.all(16.0),
                                      child: Row(
                                        children: [
                                          // Radio selection representation
                                          Icon(
                                            isSelected 
                                                ? Icons.radio_button_checked 
                                                : Icons.radio_button_off,
                                            color: isSelected ? AppTheme.primaryColor : AppTheme.textSecondaryColor,
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Text(
                                              option,
                                              style: TextStyle(
                                                color: AppTheme.textPrimaryColor,
                                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                                fontSize: 15,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ),

                // Navigation Footer
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                  ),
                  child: Row(
                    children: [
                      // Previous Button
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: quizProvider.currentQuestionIndex > 0
                              ? () => quizProvider.previousQuestion()
                              : null,
                          icon: const Icon(Icons.arrow_back, size: 18),
                          label: const Text('Previous'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Next Button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            if (quizProvider.currentQuestionIndex < quizProvider.questions.length - 1) {
                              quizProvider.nextQuestion();
                            } else {
                              _confirmSubmission(quizProvider);
                            }
                          },
                          icon: Icon(
                            quizProvider.currentQuestionIndex < quizProvider.questions.length - 1
                                ? Icons.arrow_forward
                                : Icons.check_circle_outline,
                            size: 18,
                          ),
                          label: Text(
                            quizProvider.currentQuestionIndex < quizProvider.questions.length - 1
                                ? 'Next'
                                : 'Submit',
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
