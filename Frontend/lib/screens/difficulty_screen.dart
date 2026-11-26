import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quiz_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_button.dart';

class DifficultyScreen extends StatelessWidget {
  const DifficultyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final quizProvider = Provider.of<QuizProvider>(context);
    final selectedDomain = quizProvider.selectedDomain ?? 'Technology';

    final List<Map<String, dynamic>> difficulties = [
      {
        'level': 'Easy',
        'icon': Icons.sentiment_satisfied_alt_outlined,
        'color': const Color(0xFF10B981), // Emerald
        'description': 'Ideal for beginners. Focuses on fundamental concepts and core syntax.',
      },
      {
        'level': 'Medium',
        'icon': Icons.sentiment_neutral_outlined,
        'color': const Color(0xFFF59E0B), // Amber
        'description': 'Intermediate level. Tests practical problem solving and standard practices.',
      },
      {
        'level': 'Hard',
        'icon': Icons.sentiment_very_dissatisfied_outlined,
        'color': const Color(0xFFEF4444), // Red
        'description': 'Challenging scenarios. Deep-dive architectural, security, and optimization questions.',
      },
    ];

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Select Difficulty'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Domain Info Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.primaryColor.withOpacity(0.15)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: AppTheme.primaryColor),
                    const SizedBox(width: 12),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style: const TextStyle(color: AppTheme.textPrimaryColor, fontSize: 15),
                          children: [
                            const TextSpan(text: 'Selected Domain: '),
                            TextSpan(
                              text: selectedDomain,
                              style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'How challenging do you want it to be?',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.textPrimaryColor,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              
              // Difficulty Grid/List
              Expanded(
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  itemCount: difficulties.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final item = difficulties[index];
                    final level = item['level'] as String;
                    final isSelected = quizProvider.selectedDifficulty == level;
                    final color = item['color'] as Color;

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected ? AppTheme.primaryColor : const Color(0xFFE2E8F0),
                          width: isSelected ? 2.5 : 1.0,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isSelected
                                ? AppTheme.primaryColor.withOpacity(0.08)
                                : const Color(0x06000000),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            quizProvider.selectDifficulty(level);
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: isSelected 
                                        ? AppTheme.primaryColor.withOpacity(0.12)
                                        : color.withOpacity(0.12),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    item['icon'] as IconData,
                                    color: isSelected ? AppTheme.primaryColor : color,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        level,
                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                              color: AppTheme.textPrimaryColor,
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        item['description'] as String,
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: AppTheme.textSecondaryColor,
                                              height: 1.4,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isSelected)
                                  const Icon(
                                    Icons.check_circle,
                                    color: AppTheme.primaryColor,
                                    size: 24,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              
              // Start Button (Visually hidden/disabled unless selected)
              if (quizProvider.selectedDifficulty != null) ...[
                const SizedBox(height: 16),
                CustomButton(
                  text: 'Start Quiz',
                  icon: Icons.play_arrow_rounded,
                  onPressed: () {
                    // Navigate to Quiz Screen (which handles load)
                    Navigator.of(context).pushNamed('/quiz');
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
