import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/health_provider.dart';
import '../../utils/theme.dart';
import '../voice_logging/voice_logging_screen.dart';
import '../triggers/trigger_graph_screen.dart';
import '../cycle/cycle_screen.dart';
import '../hydration/hydration_screen.dart';
import '../profile/profile_screen.dart';
import 'widgets/dashboard_card.dart';
import 'widgets/health_insight_card.dart';
import 'widgets/cycle_phase_indicator.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.grey,
      appBar: _buildAppBar(),
      body: _buildBody(),
      bottomNavigationBar: _buildBottomNav(),
      floatingActionButton: _buildFAB(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '🌸 PCOS Insight AI',
            style: AppTextStyles.heading3(),
          ),
          Consumer<HealthProvider>(
            builder: (context, provider, _) {
              return Text(
                provider.currentUser?.name ?? 'Welcome',
                style: AppTextStyles.caption(),
              );
            },
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.person_outline, color: AppColors.primaryPurple),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            );
          },
        ),
      ],
    );
  }

  Widget _buildBody() {
    return Consumer<HealthProvider>(
      builder: (context, provider, _) {
        if (_selectedIndex == 0) {
          return _buildDashboardView(provider);
        } else if (_selectedIndex == 1) {
          return const TriggerGraphScreen();
        } else if (_selectedIndex == 2) {
          return const CycleScreen();
        } else {
          return const HydrationScreen();
        }
      },
    );
  }

  Widget _buildDashboardView(HealthProvider provider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cycle Phase Indicator
          if (provider.currentUser != null)
            CyclePhaseIndicator(user: provider.currentUser!),
          const SizedBox(height: AppSpacing.lg),

          // Health Insight Card
          HealthInsightCard(insight: provider.getHealthInsight()),
          const SizedBox(height: AppSpacing.lg),

          // Quick Stats
          Text(
            'Your Stats',
            style: AppTextStyles.heading3(),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: DashboardCard(
                  emoji: '📊',
                  title: 'Total Logs',
                  value: '${provider.getTotalLogsCount()}',
                  color: AppColors.lightPurple,
                  onTap: () {
                    setState(() => _selectedIndex = 0);
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: DashboardCard(
                  emoji: '💧',
                  title: 'Hydration',
                  value: '${provider.analyzeHydration().intakePercentage.toStringAsFixed(0)}%',
                  color: AppColors.lightOrange,
                  onTap: () {
                    setState(() => _selectedIndex = 3);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: DashboardCard(
                  emoji: '🩸',
                  title: 'Cycle Day',
                  value: '${provider.currentUser?.cycleDay ?? '?'}',
                  color: AppColors.lightPink,
                  onTap: () {
                    setState(() => _selectedIndex = 2);
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: DashboardCard(
                  emoji: '🎯',
                  title: 'Symptom Trend',
                  value: '${provider.getSymptomTrendForLast7Days().toStringAsFixed(0)}',
                  color: AppColors.lightOrange,
                  onTap: () {
                    setState(() => _selectedIndex = 1);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          // Top Triggers
          if (provider.triggerAssociations.isNotEmpty) ...[
            Text(
              'Top Triggers',
              style: AppTextStyles.heading3(),
            ),
            const SizedBox(height: AppSpacing.md),
            ...provider.triggerAssociations.take(3).map((trigger) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.greyBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${trigger.emoji} ${trigger.triggerName}',
                              style: AppTextStyles.subtitle1(),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              gradient: AppColors.purplePinkGradient,
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                            child: Text(
                              '${trigger.confidence.toStringAsFixed(0)}%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Triggers: ${trigger.symptomName}',
                        style: AppTextStyles.caption(),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        trigger.delayLabel,
                        style: AppTextStyles.body2().copyWith(
                          color: AppColors.primaryOrange,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ],
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primaryPurple,
        unselectedItemColor: AppColors.greyText,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.share_outlined),
            label: 'Triggers',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            label: 'Cycle',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.water_drop_outlined),
            label: 'Water',
          ),
        ],
      ),
    );
  }

  Widget _buildFAB() {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const VoiceLoggingScreen(),
                ),
              );
            },
            icon: const Icon(Icons.mic),
            label: const Text('Voice Log'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryPurple,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.circle),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const VoiceLoggingScreen(isManualEntry: true),
                ),
              );
            },
            icon: const Icon(Icons.edit),
            label: const Text('Add Entry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryPink,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.circle),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
