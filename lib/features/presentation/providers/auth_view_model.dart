import 'package:flutter_provider_base/index.dart';

class AuthViewModel extends BaseModel {
  final GetUserPreferencesUsecase _getUserPreferencesUsecase;
  final CreateUserPreferencesUsecase _createUserPreferencesUsecase;
  // ignore: unused_field
  final UpdateUserPreferencesUsecase _updateUserPreferencesUsecase;

  AuthViewModel({
    required GetUserPreferencesUsecase getUserPreferencesUsecase,
    required CreateUserPreferencesUsecase createUserPreferencesUsecase,
    required UpdateUserPreferencesUsecase updateUserPreferencesUsecase,
  })  : _getUserPreferencesUsecase = getUserPreferencesUsecase,
        _createUserPreferencesUsecase = createUserPreferencesUsecase,
        _updateUserPreferencesUsecase = updateUserPreferencesUsecase;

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

  void toggleLoginStatus() {
    _isLoggedIn = !_isLoggedIn;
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

  Future<void> updatePreferences(UserPreferencesEntity newPrefs) async {
    setViewState(ViewState.Loading);
    setUserPreferences(newPrefs);
    setViewState(ViewState.Done);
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
    await updatePreferences(newPrefs);
  }

  ThemeData newAppTheme(Brightness brightness) {
    return ThemeData.dark();
  }

  @override
  void disposeModel() {}
}
