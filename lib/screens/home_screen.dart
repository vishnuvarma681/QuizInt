import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/quiz_provider.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/custom_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final quizProvider = Provider.of<QuizProvider>(context);
    final userEmail = authProvider.user?.email ?? 'Developer';
    final userGreeting = userEmail.split('@')[0];

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('TechQuiz AI'),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle_outlined, size: 28),
            onPressed: () {
              Navigator.of(context).pushNamed('/profile');
            },
            tooltip: 'View Profile',
          ),
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            onPressed: () async {
              // Confirm logout
              final shouldLogout = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Log Out'),
                  content: const Text('Are you sure you want to log out?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text('Log Out', style: TextStyle(color: AppTheme.accentColor)),
                    ),
                  ],
                ),
              );

              if (shouldLogout == true && context.mounted) {
                await authProvider.logout();
                if (context.mounted) {
                  Navigator.of(context).pushReplacementNamed('/auth');
                }
              }
            },
            tooltip: 'Log Out',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Header
              Text(
                'Hello, ${userGreeting.toUpperCase()} 👋',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppTheme.textPrimaryColor,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                'Select a Computer Science domain to begin your quiz!',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondaryColor,
                    ),
              ),
              const SizedBox(height: 24),
              
              // Domains Responsive Grid
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // Responsive column counts
                    int columns = 1;
                    if (constraints.maxWidth > 850) {
                      columns = 3;
                    } else if (constraints.maxWidth > 550) {
                      columns = 2;
                    }

                    return GridView.builder(
                      physics: const BouncingScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: columns == 1 ? 2.0 : 0.95,
                      ),
                      itemCount: AppConstants.domains.length,
                      itemBuilder: (context, index) {
                        final domain = AppConstants.domains[index];
                        final domainName = domain['name'] as String;
                        final isSelected = quizProvider.selectedDomain == domainName;

                        return CustomSelectionCard(
                          title: domainName,
                          description: domain['description'] as String,
                          icon: domain['icon'] as IconData,
                          isSelected: isSelected,
                          onTap: () {
                            quizProvider.selectDomain(domainName);
                            Navigator.of(context).pushNamed('/difficulty');
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
