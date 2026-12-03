import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppTextSize {
  small('Pequeno', 0.9),
  standard('Padrão', 1),
  large('Grande', 1.15);

  const AppTextSize(this.label, this.scale);

  final String label;
  final double scale;

  static AppTextSize fromName(String? name) {
    for (final size in values) {
      if (size.name == name) return size;
    }
    return AppTextSize.standard;
  }
}

class AppSettingsController extends ChangeNotifier {
  AppSettingsController(SharedPreferences preferences)
    : _preferences = preferences,
      _isDarkMode = preferences.getBool(_darkModeKey) ?? true,
      _textSize = AppTextSize.fromName(preferences.getString(_textSizeKey)),
      _quizSoundsEnabled = preferences.getBool(_quizSoundsKey) ?? false,
      _completedLessons =
          preferences.getStringList(_completedLessonsKey)?.toSet() ?? {},
      _favoriteLessons =
          preferences.getStringList(_favoriteLessonsKey)?.toSet() ?? {},
      _completedActivities =
          preferences.getStringList(_completedActivitiesKey)?.toSet() ?? {},
      _lastOpenedLessonKey = preferences.getString(_lastOpenedLessonKeyName),
      _studentName = preferences.getString(_studentNameKey),
      _profilePhotoBase64 = preferences.getString(_profilePhotoKey);

  static const _darkModeKey = 'settings.darkMode';
  static const _textSizeKey = 'settings.textSize';
  static const _quizSoundsKey = 'settings.quizSounds';
  static const _completedLessonsKey = 'progress.completedLessons';
  static const _favoriteLessonsKey = 'progress.favoriteLessons';
  static const _completedActivitiesKey = 'progress.completedActivities';
  static const _lastOpenedLessonKeyName = 'progress.lastOpenedLesson';
  static const _studentNameKey = 'profile.studentName';
  static const _profilePhotoKey = 'profile.photoBase64';

  final SharedPreferences _preferences;
  bool _isDarkMode;
  AppTextSize _textSize;
  bool _quizSoundsEnabled;
  final Set<String> _completedLessons;
  final Set<String> _favoriteLessons;
  final Set<String> _completedActivities;
  String? _lastOpenedLessonKey;
  String? _studentName;
  String? _profilePhotoBase64;

  bool get isDarkMode => _isDarkMode;
  AppTextSize get textSize => _textSize;
  double get textScale => _textSize.scale;
  bool get quizSoundsEnabled => _quizSoundsEnabled;
  Set<String> get completedLessonKeys => Set.unmodifiable(_completedLessons);
  Set<String> get favoriteLessonKeys => Set.unmodifiable(_favoriteLessons);
  Set<String> get completedActivityKeys =>
      Set.unmodifiable(_completedActivities);
  String? get lastOpenedLessonKey => _lastOpenedLessonKey;
  String? get studentName => _studentName;
  String? get profilePhotoBase64 => _profilePhotoBase64;
  int get completedLessonCount => _completedLessons.length;
  int get completedActivityCount => _completedActivities.length;

  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  Future<void> setDarkMode(bool enabled) async {
    _isDarkMode = enabled;
    notifyListeners();
    await _save(_preferences.setBool(_darkModeKey, enabled));
  }

  Future<void> setTextSize(AppTextSize size) async {
    _textSize = size;
    notifyListeners();
    await _save(_preferences.setString(_textSizeKey, size.name));
  }

  Future<void> setQuizSoundsEnabled(bool enabled) async {
    _quizSoundsEnabled = enabled;
    notifyListeners();
    await _save(_preferences.setBool(_quizSoundsKey, enabled));
  }

  Future<void> setStudentName(String name) async {
    _studentName = name;
    notifyListeners();
    await _save(_preferences.setString(_studentNameKey, name));
  }

  Future<void> setProfilePhoto(String? base64Image) async {
    _profilePhotoBase64 = base64Image;
    notifyListeners();
    final saved = base64Image == null
        ? _preferences.remove(_profilePhotoKey)
        : _preferences.setString(_profilePhotoKey, base64Image);
    await _save(saved);
  }

  Future<void> recordLessonOpened(String key) async {
    if (_lastOpenedLessonKey == key) return;
    _lastOpenedLessonKey = key;
    notifyListeners();
    await _save(_preferences.setString(_lastOpenedLessonKeyName, key));
  }

  Future<void> toggleLessonCompleted(String key) async {
    if (!_completedLessons.add(key)) _completedLessons.remove(key);
    notifyListeners();
    await _save(
      _preferences.setStringList(
        _completedLessonsKey,
        _completedLessons.toList(),
      ),
    );
  }

  Future<void> markLessonCompleted(String key) async {
    if (!_completedLessons.add(key)) return;
    notifyListeners();
    await _save(
      _preferences.setStringList(
        _completedLessonsKey,
        _completedLessons.toList(),
      ),
    );
  }

  Future<void> toggleFavoriteLesson(String key) async {
    if (!_favoriteLessons.add(key)) _favoriteLessons.remove(key);
    notifyListeners();
    await _save(
      _preferences.setStringList(
        _favoriteLessonsKey,
        _favoriteLessons.toList(),
      ),
    );
  }

  Future<void> markActivityCompleted(String key) async {
    if (!_completedActivities.add(key)) return;
    notifyListeners();
    await _save(
      _preferences.setStringList(
        _completedActivitiesKey,
        _completedActivities.toList(),
      ),
    );
  }

  Future<void> clearLearningProgress() async {
    _completedLessons.clear();
    _completedActivities.clear();
    _lastOpenedLessonKey = null;
    notifyListeners();
    await Future.wait([
      _save(_preferences.remove(_completedLessonsKey)),
      _save(_preferences.remove(_completedActivitiesKey)),
      _save(_preferences.remove(_lastOpenedLessonKeyName)),
    ]);
  }

  Future<void> _save(Future<bool> save) async {
    if (!await save) {
      throw const PreferenceSaveException();
    }
  }
}

class PreferenceSaveException implements Exception {
  const PreferenceSaveException();

  @override
  String toString() => 'A preferência não pôde ser salva neste dispositivo.';
}
