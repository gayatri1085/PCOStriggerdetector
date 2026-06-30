import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/user_profile.dart';
import '../models/daily_log.dart';
import '../models/cycle_event.dart';
import '../models/trigger_analysis.dart';

class HealthProvider extends ChangeNotifier {
  late Box<UserProfile> _userBox;
  late Box<DailyLog> _logsBox;
  late Box<CycleEvent> _cycleBox;

  UserProfile? _currentUser;
  List<DailyLog> _dailyLogs = [];
  List<CycleEvent> _cycleEvents = [];
  List<TriggerAssociation> _triggerAssociations = [];

  UserProfile? get currentUser => _currentUser;
  List<DailyLog> get dailyLogs => _dailyLogs;
  List<CycleEvent> get cycleEvents => _cycleEvents;
  List<TriggerAssociation> get triggerAssociations => _triggerAssociations;

  HealthProvider() {
    _initializeBoxes();
  }

  Future<void> _initializeBoxes() async {
    try {
      _userBox = await Hive.openBox<UserProfile>('user_profile');
      _logsBox = await Hive.openBox<DailyLog>('daily_logs');
      _cycleBox = await Hive.openBox<CycleEvent>('cycle_events');

      _loadData();
    } catch (e) {
      debugPrint('Error initializing boxes: $e');
    }
  }

  void _loadData() {
    if (_userBox.isNotEmpty) {
      _currentUser = _userBox.getAt(0);
    }
    _dailyLogs = _logsBox.values.toList();
    _cycleEvents = _cycleBox.values.toList();
    _analyzeTriggers();
    notifyListeners();
  }

  Future<void> createUserProfile({
    required String name,
    required double height,
    required double weight,
    required int cycleLength,
    required DateTime lastPeriodDate,
    required double goalWeight,
    required double goalWaterIntake,
  }) async {
    final profile = UserProfile(
      id: const Uuid().v4(),
      name: name,
      height: height,
      weight: weight,
      cycleLength: cycleLength,
      lastPeriodDate: lastPeriodDate,
      goalWeight: goalWeight,
      goalWaterIntake: goalWaterIntake,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _userBox.clear();
    await _userBox.add(profile);
    _currentUser = profile;
    notifyListeners();
  }

  Future<void> updateUserProfile({
    required String name,
    required double height,
    required double weight,
    required double goalWeight,
    required double goalWaterIntake,
  }) async {
    if (_currentUser != null) {
      _currentUser!.name = name;
      _currentUser!.height = height;
      _currentUser!.weight = weight;
      _currentUser!.goalWeight = goalWeight;
      _currentUser!.goalWaterIntake = goalWaterIntake;
      _currentUser!.updatedAt = DateTime.now();

      await _currentUser!.save();
      notifyListeners();
    }
  }

  Future<void> addDailyLog(DailyLog log) async {
    log.id = const Uuid().v4();
    await _logsBox.add(log);
    _dailyLogs.add(log);
    _analyzeTriggers();
    notifyListeners();
  }

  Future<void> updateDailyLog(DailyLog log) async {
    final index = _dailyLogs.indexWhere((l) => l.id == log.id);
    if (index != -1) {
      await _logsBox.putAt(index, log);
      _dailyLogs[index] = log;
      _analyzeTriggers();
      notifyListeners();
    }
  }

  Future<void> addCycleEvent(CycleEvent event) async {
    event.id = const Uuid().v4();
    await _cycleBox.add(event);
    _cycleEvents.add(event);
    notifyListeners();
  }

  DailyLog? getDailyLogForDate(DateTime date) {
    try {
      return _dailyLogs.firstWhere(
        (log) =>
            log.date.year == date.year &&
            log.date.month == date.month &&
            log.date.day == date.day,
      );
    } catch (e) {
      return null;
    }
  }

  List<DailyLog> getLogsForDateRange(DateTime start, DateTime end) {
    return _dailyLogs.where((log) {
      return log.date.isAfter(start) && log.date.isBefore(end.add(Duration(days: 1)));
    }).toList();
  }

  void _analyzeTriggers() {
    if (_dailyLogs.isEmpty || _currentUser == null) return;

    _triggerAssociations.clear();

    // Analyze food triggers
    _analyzeFoodTriggers();
    
    // Analyze lifestyle triggers
    _analyzeLifestyleTriggers();
    
    // Sort by confidence
    _triggerAssociations.sort((a, b) => b.confidence.compareTo(a.confidence));
  }

  void _analyzeFoodTriggers() {
    final foodCounts = <String, int>{};
    final acneOccurrences = <String, int>{};
    final acneAfterFood = <String, List<int>>{};

    for (int i = 0; i < _dailyLogs.length; i++) {
      final log = _dailyLogs[i];

      // Count food occurrences
      for (final food in log.foodIntakes) {
        foodCounts[food.name] = (foodCounts[food.name] ?? 0) + 1;
      }

      // Check for acne symptoms
      final hasAcne = log.symptoms.any((s) => s.name.toLowerCase() == 'acne');

      // Check previous days for food triggers
      for (int delay in [0, 24, 48, 72, 168]) {
        final daysBack = delay ~/ 24;
        if (daysBack > 0 && i >= daysBack) {
          final previousLog = _dailyLogs[i - daysBack];
          if (hasAcne) {
            for (final food in previousLog.foodIntakes) {
              acneAfterFood.putIfAbsent(food.name, () => []);
              acneAfterFood[food.name]!.add(delay);
            }
          }
        }
      }
    }

    // Calculate confidence scores
    for (final entry in acneAfterFood.entries) {
      final foodName = entry.key;
      final occurrences = entry.value.length;
      final totalFoodOccurrences = foodCounts[foodName] ?? 1;
      final confidence = (occurrences / totalFoodOccurrences * 100).clamp(0.0, 100.0);

      if (occurrences >= 2 && confidence >= 40) {
        _triggerAssociations.add(
          TriggerAssociation(
            triggerName: foodName,
            triggerCategory: 'food',
            symptomName: 'Acne',
            confidence: confidence,
            occurrences: occurrences,
            delayHours: entry.value.isNotEmpty ? entry.value.first : 0,
            emoji: '🤨',
            evidence: [
              'Acne appeared ${occurrences} times after consuming $foodName',
              'Pattern observed in ${(confidence).toStringAsFixed(0)}% of cases',
            ],
          ),
        );
      }
    }
  }

  void _analyzeLifestyleTriggers() {
    int lowSleepAcneCount = 0;
    int lowSleepOccurrences = 0;
    int highStressAcneCount = 0;
    int highStressOccurrences = 0;
    int lowActivityEnergyCount = 0;
    int lowActivityOccurrences = 0;

    for (int i = 0; i < _dailyLogs.length; i++) {
      final log = _dailyLogs[i];
      final hasAcne = log.symptoms.any((s) => s.name.toLowerCase() == 'acne');
      final hasLowEnergy = log.symptoms.any((s) => s.name.toLowerCase().contains('energy'));

      // Sleep analysis
      if (log.lifestyle.isSleepInsufficient) {
        lowSleepOccurrences++;
        if (i + 1 < _dailyLogs.length) {
          final nextLog = _dailyLogs[i + 1];
          if (nextLog.symptoms.any((s) => s.name.toLowerCase() == 'acne')) {
            lowSleepAcneCount++;
          }
        }
      }

      // Stress analysis
      if (log.lifestyle.isHighStress) {
        highStressOccurrences++;
        if (hasAcne) {
          highStressAcneCount++;
        }
      }

      // Activity analysis
      if (log.lifestyle.exerciseDuration == 0 && hasLowEnergy) {
        lowActivityOccurrences++;
        lowActivityEnergyCount++;
      }
    }

    // Add lifestyle triggers
    if (lowSleepOccurrences > 0) {
      final confidence = (lowSleepAcneCount / lowSleepOccurrences * 100).clamp(0.0, 100.0);
      if (confidence >= 40) {
        _triggerAssociations.add(
          TriggerAssociation(
            triggerName: 'Insufficient Sleep',
            triggerCategory: 'sleep',
            symptomName: 'Acne',
            confidence: confidence,
            occurrences: lowSleepAcneCount,
            delayHours: 24,
            emoji: '😴',
            evidence: [
              'Acne appeared ${lowSleepAcneCount} times after < 6 hrs sleep',
              'Pattern observed in ${(confidence).toStringAsFixed(0)}% of cases',
            ],
          ),
        );
      }
    }

    if (highStressOccurrences > 0) {
      final confidence = (highStressAcneCount / highStressOccurrences * 100).clamp(0.0, 100.0);
      if (confidence >= 40) {
        _triggerAssociations.add(
          TriggerAssociation(
            triggerName: 'High Stress',
            triggerCategory: 'stress',
            symptomName: 'Acne',
            confidence: confidence,
            occurrences: highStressAcneCount,
            delayHours: 0,
            emoji: '😰',
            evidence: [
              'Acne appeared on days with high stress (≥7/10)',
              'Pattern observed in ${(confidence).toStringAsFixed(0)}% of cases',
            ],
          ),
        );
      }
    }

    if (lowActivityOccurrences > 0) {
      _triggerAssociations.add(
        TriggerAssociation(
          triggerName: 'Lack of Exercise',
          triggerCategory: 'exercise',
          symptomName: 'Low Energy',
          confidence: 75,
          occurrences: lowActivityEnergyCount,
          delayHours: 0,
          emoji: '💪',
          evidence: [
            'Low energy reported on days without exercise',
            'Regular movement appears to improve energy levels',
          ],
        ),
      );
    }
  }

  CycleAnalysis analyzeCycle() {
    if (_cycleEvents.isEmpty || _currentUser == null) {
      return CycleAnalysis(
        averageCycleLength: _currentUser?.cycleLength.toDouble() ?? 28,
        currentCycleDay: _currentUser?.cycleDay ?? 1,
        nextExpectedPeriod: _currentUser?.nextPeriodDate ?? DateTime.now(),
        isCycleRegular: true,
        potentialTriggers: [],
        confidenceScore: 50,
      );
    }

    // Calculate average cycle length
    double totalDays = 0;
    for (int i = 1; i < _cycleEvents.length; i++) {
      totalDays +=
          _cycleEvents[i].startDate.difference(_cycleEvents[i - 1].startDate).inDays.toDouble();
    }
    final avgCycleLength = totalDays / (_cycleEvents.length - 1);
    final isCycleRegular = (avgCycleLength - _currentUser!.cycleLength).abs() <= 3;

    // Identify potential triggers for cycle irregularity
    List<String> potentialTriggers = [];
    if (!isCycleRegular) {
      // Analyze logs for common patterns before irregular cycles
      potentialTriggers = [
        'High stress levels',
        'Excessive exercise',
        'Significant weight changes',
        'Irregular sleep patterns',
        'Dietary changes',
      ];
    }

    return CycleAnalysis(
      averageCycleLength: avgCycleLength,
      currentCycleDay: _currentUser!.cycleDay,
      nextExpectedPeriod: _currentUser!.nextPeriodDate,
      isCycleRegular: isCycleRegular,
      potentialTriggers: potentialTriggers,
      confidenceScore: isCycleRegular ? 95 : 60,
    );
  }

  HydrationAnalysis analyzeHydration() {
    if (_dailyLogs.isEmpty) {
      return HydrationAnalysis(
        dailyIntake: 0,
        goalIntake: _currentUser?.goalWaterIntake ?? 3.0,
        intakePercentage: 0,
        isDehydrated: true,
        dehydrationSymptoms: [],
        hydrationLevel: 'severe',
        recommendation: 'Start drinking water! Aim for ${_currentUser?.goalWaterIntake ?? 3.0}L daily.',
      );
    }

    // Get today's log
    final today = DateTime.now();
    final todayLog = getDailyLogForDate(today);

    double todayIntake = todayLog?.waterIntake ?? 0;
    final goalIntake = _currentUser?.goalWaterIntake ?? 3.0;
    final percentage = (todayIntake / goalIntake * 100);

    List<String> dehydrationSymptoms = [];
    if (todayLog != null) {
      if (todayLog.symptoms.any((s) => s.name.toLowerCase().contains('energy'))) {
        dehydrationSymptoms.add('Low energy');
      }
      if (todayLog.lifestyle.isHighStress) {
        dehydrationSymptoms.add('Increased stress');
      }
    }

    String hydrationLevel;
    if (percentage >= 100) hydrationLevel = 'optimal';
    else if (percentage >= 75) hydrationLevel = 'adequate';
    else if (percentage >= 50) hydrationLevel = 'insufficient';
    else hydrationLevel = 'severe';

    String recommendation = 'Drink ${(goalIntake - todayIntake).toStringAsFixed(1)}L more water today!';
    if (percentage >= 100) {
      recommendation = 'Great hydration! You\'ve met your daily goal. 💧✨';
    }

    return HydrationAnalysis(
      dailyIntake: todayIntake,
      goalIntake: goalIntake,
      intakePercentage: percentage,
      isDehydrated: percentage < 75,
      dehydrationSymptoms: dehydrationSymptoms,
      hydrationLevel: hydrationLevel,
      recommendation: recommendation,
    );
  }

  List<TriggerRecommendation> getRecommendations() {
    final recommendations = <TriggerRecommendation>[];

    // Get top triggers and create recommendations
    for (final trigger in _triggerAssociations.take(5)) {
      recommendations.add(
        TriggerRecommendation(
          title: 'Avoid ${trigger.triggerName}',
          description: 'Based on your data, ${trigger.triggerName} appears to trigger ${trigger.symptomName}.',
          category: trigger.triggerCategory,
          emoji: trigger.emoji,
          priorityScore: (trigger.confidence / 10).toInt().clamp(1, 10),
          recommendedDuration: const Duration(days: 28),
          expectedOutcome: 'Possible ${(trigger.confidence).toStringAsFixed(0)}% improvement in ${trigger.symptomName}',
        ),
      );
    }

    return recommendations;
  }

  String getHealthInsight() {
    if (_triggerAssociations.isEmpty) {
      return 'Start logging your symptoms, food, and lifestyle for personalized insights! 📊';
    }

    final topTrigger = _triggerAssociations.first;
    return '${topTrigger.emoji} Your #1 trigger: ${topTrigger.triggerName} (${topTrigger.confidence.toStringAsFixed(0)}% confidence)';
  }

  int getTotalLogsCount() => _dailyLogs.length;

  double getSymptomTrendForLast7Days() {
    final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
    final recentLogs = getLogsForDateRange(sevenDaysAgo, DateTime.now());

    if (recentLogs.isEmpty) return 0;
    
    double totalSeverity = 0;
    for (final log in recentLogs) {
      totalSeverity += log.symptomSeverity;
    }
    
    return totalSeverity / recentLogs.length;
  }
}
