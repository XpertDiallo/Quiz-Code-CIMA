import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/game.dart';

class AppState extends ChangeNotifier {
  AppState._(this._prefs);

  static const _storageKey = 'quiz_code_cima_state_v1';
  final SharedPreferences _prefs;

  String guestName = 'Invité';
  int xp = 0;
  int coins = 0;
  int totalGames = 0;
  int totalCorrect = 0;
  int totalWrong = 0;
  int totalSkipped = 0;
  int bestJackpotLevel = 0;
  int totalJackpotWinnings = 0;
  int streak = 0;
  int dailyCorrect = 0;
  int perfectGames = 0;
  String lastPlayedDate = '';
  String themeKey = 'ocean';
  bool darkMode = false;
  bool soundEnabled = true;
  bool hapticsEnabled = true;
  final Set<String> unlockedThemes = {'ocean'};
  final Set<String> badges = {};
  final Map<String, QuestionProgress> questionProgress = {};
  final List<GameSummary> recentGames = [];

  static Future<AppState> create() async {
    final prefs = await SharedPreferences.getInstance();
    final state = AppState._(prefs);
    state._load();
    return state;
  }

  int get level => xp ~/ 250 + 1;
  double get levelProgress => (xp % 250) / 250;
  int get dailyGoal => 10;
  double get dailyProgress => (dailyCorrect / dailyGoal).clamp(0, 1);
  Set<String> get seenQuestionIds => questionProgress.keys.toSet();

  void _load() {
    final raw = _prefs.getString(_storageKey);
    if (raw == null) return;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      guestName = json['guestName'] as String? ?? 'Invité';
      xp = json['xp'] as int? ?? 0;
      coins = json['coins'] as int? ?? 0;
      totalGames = json['totalGames'] as int? ?? 0;
      totalCorrect = json['totalCorrect'] as int? ?? 0;
      totalWrong = json['totalWrong'] as int? ?? 0;
      totalSkipped = json['totalSkipped'] as int? ?? 0;
      bestJackpotLevel = json['bestJackpotLevel'] as int? ?? 0;
      totalJackpotWinnings = json['totalJackpotWinnings'] as int? ?? 0;
      streak = json['streak'] as int? ?? 0;
      dailyCorrect = json['dailyCorrect'] as int? ?? 0;
      perfectGames = json['perfectGames'] as int? ?? 0;
      lastPlayedDate = json['lastPlayedDate'] as String? ?? '';
      themeKey = json['themeKey'] as String? ?? 'ocean';
      darkMode = json['darkMode'] as bool? ?? false;
      soundEnabled = json['soundEnabled'] as bool? ?? true;
      hapticsEnabled = json['hapticsEnabled'] as bool? ?? true;
      unlockedThemes
        ..clear()
        ..addAll(
          (json['unlockedThemes'] as List<dynamic>? ?? const ['ocean'])
              .cast<String>(),
        );
      unlockedThemes.add('ocean');
      badges
        ..clear()
        ..addAll((json['badges'] as List<dynamic>? ?? const []).cast<String>());
      questionProgress
        ..clear()
        ..addAll(
          (json['questionProgress'] as Map<String, dynamic>? ?? const {}).map(
            (key, value) => MapEntry(
              key,
              QuestionProgress.fromJson(value as Map<String, dynamic>),
            ),
          ),
        );
      recentGames
        ..clear()
        ..addAll(
          (json['recentGames'] as List<dynamic>? ?? const []).map(
            (item) => GameSummary.fromJson(item as Map<String, dynamic>),
          ),
        );
      _refreshDailyState();
    } catch (_) {
      // A corrupted preference must never prevent the offline application from starting.
    }
  }

  Future<RewardReceipt> recordGame(GameResult result) async {
    _updateStreak();
    final gainedXp = result.correct * 10 + 20;
    var gainedCoins = result.correct * 2 + result.jackpotAward;
    final isPerfect =
        result.mode == GameMode.ordinary &&
        result.outcomes.isNotEmpty &&
        result.wrong == 0 &&
        result.skipped == 0;
    if (isPerfect) {
      gainedCoins += 50;
      perfectGames += 1;
    }

    xp += gainedXp;
    coins += gainedCoins;
    totalGames += 1;
    totalCorrect += result.correct;
    totalWrong += result.wrong;
    totalSkipped += result.skipped;
    dailyCorrect += result.correct;
    if (result.mode == GameMode.jackpot) {
      if (result.jackpotLevel > bestJackpotLevel) {
        bestJackpotLevel = result.jackpotLevel;
      }
      totalJackpotWinnings += result.jackpotAward;
    }

    for (final outcome in result.outcomes) {
      questionProgress[outcome.questionId] =
          (questionProgress[outcome.questionId] ?? const QuestionProgress())
              .add(outcome);
    }
    recentGames.insert(
      0,
      GameSummary(
        date: DateTime.now().toIso8601String(),
        mode: result.mode,
        correct: result.correct,
        total: result.outcomes.length,
        score: result.score,
      ),
    );
    if (recentGames.length > 20) {
      recentGames.removeRange(20, recentGames.length);
    }

    final before = {...badges};
    _unlockBadges();
    final newBadges = badges.difference(before).toList(growable: false);
    await _save();
    notifyListeners();
    return RewardReceipt(
      xp: gainedXp,
      coins: gainedCoins,
      newBadges: newBadges,
    );
  }

  Future<bool> purchaseTheme(String key, int price) async {
    if (unlockedThemes.contains(key)) {
      themeKey = key;
      await _saveAndNotify();
      return true;
    }
    if (coins < price) return false;
    coins -= price;
    unlockedThemes.add(key);
    themeKey = key;
    await _saveAndNotify();
    return true;
  }

  Future<void> updateGuestName(String value) async {
    final trimmed = value.trim();
    guestName = trimmed.isEmpty ? 'Invité' : trimmed;
    await _saveAndNotify();
  }

  Future<void> setDarkMode(bool value) async {
    darkMode = value;
    await _saveAndNotify();
  }

  Future<void> setSound(bool value) async {
    soundEnabled = value;
    await _saveAndNotify();
  }

  Future<void> setHaptics(bool value) async {
    hapticsEnabled = value;
    await _saveAndNotify();
  }

  Future<void> resetProgress() async {
    xp = 0;
    coins = 0;
    totalGames = 0;
    totalCorrect = 0;
    totalWrong = 0;
    totalSkipped = 0;
    bestJackpotLevel = 0;
    totalJackpotWinnings = 0;
    streak = 0;
    dailyCorrect = 0;
    perfectGames = 0;
    lastPlayedDate = '';
    themeKey = 'ocean';
    unlockedThemes
      ..clear()
      ..add('ocean');
    badges.clear();
    questionProgress.clear();
    recentGames.clear();
    await _saveAndNotify();
  }

  void _updateStreak() {
    final now = DateTime.now();
    final today = _dateKey(now);
    if (lastPlayedDate == today) return;
    if (lastPlayedDate.isEmpty) {
      streak = 1;
    } else {
      final previous = DateTime.tryParse(lastPlayedDate);
      final todayDate = DateTime(now.year, now.month, now.day);
      final difference = previous == null
          ? 99
          : todayDate.difference(previous).inDays;
      streak = difference == 1 ? streak + 1 : 1;
    }
    lastPlayedDate = today;
    dailyCorrect = 0;
  }

  void _refreshDailyState() {
    if (lastPlayedDate.isEmpty) return;
    final now = DateTime.now();
    final previous = DateTime.tryParse(lastPlayedDate);
    if (previous == null) return;
    final today = DateTime(now.year, now.month, now.day);
    final gap = today.difference(previous).inDays;
    if (gap > 1) streak = 0;
    if (gap > 0) dailyCorrect = 0;
  }

  void _unlockBadges() {
    if (totalGames >= 1) badges.add('first_game');
    if (totalCorrect >= 10) badges.add('correct_10');
    if (totalCorrect >= 50) badges.add('correct_50');
    if (totalCorrect >= 100) badges.add('correct_100');
    if (totalCorrect >= 500) badges.add('correct_500');
    if (streak >= 3) badges.add('streak_3');
    if (streak >= 7) badges.add('streak_7');
    if (perfectGames >= 1) badges.add('perfect');
    if (bestJackpotLevel >= 5) badges.add('jackpot_5');
    if (bestJackpotLevel >= 15) badges.add('millionaire');
  }

  Future<void> _saveAndNotify() async {
    await _save();
    notifyListeners();
  }

  Future<void> _save() {
    return _prefs.setString(
      _storageKey,
      jsonEncode({
        'guestName': guestName,
        'xp': xp,
        'coins': coins,
        'totalGames': totalGames,
        'totalCorrect': totalCorrect,
        'totalWrong': totalWrong,
        'totalSkipped': totalSkipped,
        'bestJackpotLevel': bestJackpotLevel,
        'totalJackpotWinnings': totalJackpotWinnings,
        'streak': streak,
        'dailyCorrect': dailyCorrect,
        'perfectGames': perfectGames,
        'lastPlayedDate': lastPlayedDate,
        'themeKey': themeKey,
        'darkMode': darkMode,
        'soundEnabled': soundEnabled,
        'hapticsEnabled': hapticsEnabled,
        'unlockedThemes': unlockedThemes.toList(),
        'badges': badges.toList(),
        'questionProgress': questionProgress.map(
          (key, value) => MapEntry(key, value.toJson()),
        ),
        'recentGames': recentGames.map((game) => game.toJson()).toList(),
      }),
    );
  }

  String _dateKey(DateTime date) =>
      DateTime(date.year, date.month, date.day).toIso8601String();
}
