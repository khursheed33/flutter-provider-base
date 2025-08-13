// ignore_for_file: unused_field

import 'package:flutter_provider_base/index.dart';

class AppPreferencesViewModel extends BaseModel {
  final GetUserPreferencesUsecase _getUserPreferencesUsecase;
  final CreateUserPreferencesUsecase _createUserPreferencesUsecase;
  final UpdateUserPreferencesUsecase _updateUserPreferencesUsecase;
  final GetUserPreferencesStreamUsecase _getUserPreferencesStreamUsecase;

  AppPreferencesViewModel({
    required GetUserPreferencesUsecase getUserPreferencesUsecase,
    required CreateUserPreferencesUsecase createUserPreferencesUsecase,
    required UpdateUserPreferencesUsecase updateUserPreferencesUsecase,
    required GetUserPreferencesStreamUsecase getUserPreferencesStreamUsecase,
  })  : _getUserPreferencesUsecase = getUserPreferencesUsecase,
        _createUserPreferencesUsecase = createUserPreferencesUsecase,
        _updateUserPreferencesUsecase = updateUserPreferencesUsecase,
        _getUserPreferencesStreamUsecase = getUserPreferencesStreamUsecase;

  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;

  UserPreferencesEntity _userPreferences = const UserPreferencesEntity(
    username: "1",
    name: "Khursheed",
    surename: "Gaddi",
    themeType: ThemeType.dark,
    languageType: LanguageType.english,
    currency: "inr",
    themeColor: "red",
  );
  UserPreferencesEntity get userPreferences => _userPreferences;

  void setUserPreferences(UserPreferencesEntity userPrefs) {
    _userPreferences = userPrefs;
    notifyListeners();
  }

  void login() {
    _isLoggedIn = true;
    notifyListeners();
  }

  void logout() {
    _isLoggedIn = false;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    final themeType = _userPreferences.themeType == ThemeType.light
        ? ThemeType.dark
        : ThemeType.light;
    
    final newPrefs = UserPreferencesEntity(
      username: _userPreferences.username,
      name: _userPreferences.name,
      surename: _userPreferences.surename,
      themeType: themeType,
      languageType: _userPreferences.languageType,
      currency: _userPreferences.currency,
      themeColor: _userPreferences.themeColor,
    );

    "Current: ${_userPreferences.themeType} | $themeType".log();
    
    // Actually call the usecase to persist the changes
    final result = await _updateUserPreferencesUsecase.call(newPrefs);
    result.fold(
      (failure) {
        "Failed to update preferences: $failure".log();
      },
      (updatedPrefs) {
        "Successfully updated preferences".log();
        setUserPreferences(updatedPrefs);
      },
    );
  }

  Stream<ThemeData> getPreferencesStream() async* {
    ThemeData theme = ThemeData();
    final prefRes = await _getUserPreferencesUsecase.call("1");
    if (prefRes.isLeft()) {
      yield theme;
    }
    final userPrefs = FunctionalResponse.success(prefRes);
    "_createUserPreferencesUsecase: $_createUserPreferencesUsecase".log();
    "Prefs: $userPrefs".log();
    if (userPrefs != null) {
      theme = userPrefs.themeType == ThemeType.dark
          ? ThemeData.dark()
          : ThemeData.light();
    }
    yield theme;
  }

  Future<void> getPreferences() async {
    final prefRes = await _getUserPreferencesUsecase.call("1");

    final userPrefs = FunctionalResponse.success(prefRes);
    "Future:Prefs: $userPrefs".log();
    if (userPrefs != null) {
      setUserPreferences(userPrefs);
    }
  }

  @override
  void disposeModel() {}

  /// Initialize the preferences when the app starts
  Future<void> init() async {
    setViewState(ViewState.Loading);
    await getPreferences();
    setViewState(ViewState.Done);
  }
}
