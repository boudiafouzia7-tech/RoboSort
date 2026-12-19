import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AccentOption {
  final String name;
  final Color color;
  const AccentOption(this.name, this.color);
}

class SettingsProvider extends ChangeNotifier {
  static const accents = [
    AccentOption('Bleu', Color(0xFF4C9BD6)),
    AccentOption('Violet', Color(0xFF8E6BD8)),
    AccentOption('Turquoise', Color(0xFF2BB5A0)),
    AccentOption('Orange', Color(0xFFE8893A)),
    AccentOption('Gris bleu', Color(0xFF6F8497)),
  ];
  static const backgroundNames = ['Engrenages', 'Circuits', 'Abstrait', 'Uni'];

  static const _defaultDark = true;
  static const _defaultAccent = 0;
  static const _defaultBackground = 0;
  static const _defaultConfirmation = true;

  bool _isDark = _defaultDark;
  int _accentIndex = _defaultAccent;
  int _backgroundIndex = _defaultBackground;
  bool _confirmationEnabled = _defaultConfirmation;

  bool get isDark => _isDark;
  int get accentIndex => _accentIndex;
  int get backgroundIndex => _backgroundIndex;
  bool get confirmationEnabled => _confirmationEnabled;
  Color get accent => accents[_accentIndex].color;

  /// Vrai si le fond affiché est sombre (le texte doit alors être clair).
  bool get backgroundIsDark => _isDark || _backgroundIndex == 0;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _isDark = prefs.getBool('isDark') ?? _defaultDark;
    _accentIndex = (prefs.getInt('accent') ?? _defaultAccent)
        .clamp(0, accents.length - 1);
    _backgroundIndex = (prefs.getInt('background') ?? _defaultBackground)
        .clamp(0, backgroundNames.length - 1);
    _confirmationEnabled =
        prefs.getBool('confirmation') ?? _defaultConfirmation;
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDark', _isDark);
    await prefs.setInt('accent', _accentIndex);
    await prefs.setInt('background', _backgroundIndex);
    await prefs.setBool('confirmation', _confirmationEnabled);
  }

  void setDark(bool value) {
    _isDark = value;
    notifyListeners();
    _save();
  }

  void setAccent(int index) {
    _accentIndex = index;
    notifyListeners();
    _save();
  }

  void setBackground(int index) {
    _backgroundIndex = index;
    notifyListeners();
    _save();
  }

  void setConfirmation(bool value) {
    _confirmationEnabled = value;
    notifyListeners();
    _save();
  }

  void restoreDefaults() {
    _isDark = _defaultDark;
    _accentIndex = _defaultAccent;
    _backgroundIndex = _defaultBackground;
    _confirmationEnabled = _defaultConfirmation;
    notifyListeners();
    _save();
  }
}