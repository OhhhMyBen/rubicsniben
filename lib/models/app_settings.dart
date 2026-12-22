import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum CubeBaseColor {
  white(
    label: 'White',
    color: AppTheme.stickerWhite,
    oppositeLabel: 'Yellow',
    oppositeColor: AppTheme.stickerYellow,
  ),
  yellow(
    label: 'Yellow',
    color: AppTheme.stickerYellow,
    oppositeLabel: 'White',
    oppositeColor: AppTheme.stickerWhite,
  ),
  green(
    label: 'Green',
    color: AppTheme.stickerGreen,
    oppositeLabel: 'Blue',
    oppositeColor: AppTheme.stickerBlue,
  ),
  blue(
    label: 'Blue',
    color: AppTheme.stickerBlue,
    oppositeLabel: 'Green',
    oppositeColor: AppTheme.stickerGreen,
  ),
  red(
    label: 'Red',
    color: AppTheme.stickerRed,
    oppositeLabel: 'Orange',
    oppositeColor: AppTheme.stickerOrange,
  ),
  orange(
    label: 'Orange',
    color: AppTheme.stickerOrange,
    oppositeLabel: 'Red',
    oppositeColor: AppTheme.stickerRed,
  );

  final String label;
  final Color color;
  final String oppositeLabel;
  final Color oppositeColor;

  const CubeBaseColor({
    required this.label,
    required this.color,
    required this.oppositeLabel,
    required this.oppositeColor,
  });
}

class AppSettings extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;
  CubeBaseColor _baseColor = CubeBaseColor.white;
  bool _showBeginnerHints = true;
  bool _hapticsEnabled = true;
  bool _use3dView = true;
  double _turnSpeed = 1.0;

  ThemeMode get themeMode => _themeMode;
  CubeBaseColor get baseColor => _baseColor;
  bool get showBeginnerHints => _showBeginnerHints;
  bool get hapticsEnabled => _hapticsEnabled;
  bool get use3dView => _use3dView;
  double get turnSpeed => _turnSpeed;

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  void setBaseColor(CubeBaseColor color) {
    if (_baseColor == color) return;
    _baseColor = color;
    notifyListeners();
  }

  void resetBaseToWhite() {
    setBaseColor(CubeBaseColor.white);
  }

  void setShowBeginnerHints(bool value) {
    if (_showBeginnerHints == value) return;
    _showBeginnerHints = value;
    notifyListeners();
  }

  void setHapticsEnabled(bool value) {
    if (_hapticsEnabled == value) return;
    _hapticsEnabled = value;
    notifyListeners();
  }

  void setUse3dView(bool value) {
    if (_use3dView == value) return;
    _use3dView = value;
    notifyListeners();
  }

  void setTurnSpeed(double value) {
    if (_turnSpeed == value) return;
    _turnSpeed = value;
    notifyListeners();
  }

  /// Maps default White (base) and Yellow (top) sticker colors to the user's
  /// chosen base/top colors while keeping other stickers intact.
  Color mapStickerColor(Color rawColor) {
    if (_baseColor == CubeBaseColor.white) return rawColor;
    if (rawColor == AppTheme.stickerWhite) return _baseColor.color;
    if (rawColor == AppTheme.stickerYellow) return _baseColor.oppositeColor;
    if (rawColor == _baseColor.color) return AppTheme.stickerWhite;
    if (rawColor == _baseColor.oppositeColor) return AppTheme.stickerYellow;
    return rawColor;
  }

  /// Replaces "White" / "Yellow" in beginner copy when a custom base is active.
  String adaptColorText(String text) {
    if (_baseColor == CubeBaseColor.white) return text;
    return text
        .replaceAll('White', _baseColor.label)
        .replaceAll('white', _baseColor.label.toLowerCase())
        .replaceAll('Yellow', _baseColor.oppositeLabel)
        .replaceAll('yellow', _baseColor.oppositeLabel.toLowerCase());
  }
}
