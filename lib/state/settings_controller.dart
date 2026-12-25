import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../l10n/app_strings.dart';
import '../services/settings_store.dart';
import '../theme/app_theme.dart';

/// 当前生效的设置控制器（全局入口，方便深层页面读取）。
///
/// 与 free-clac 的做法一致：设置存储抽象成 [SettingsStore]，
/// 测试可以注入内存实现，避免读写开发机上的真实配置。
SettingsController? currentSettings;

/// 主题模式：跟随系统、浅色、深色。
enum AppThemeMode {
  system('system'),
  light('light'),
  dark('dark');

  const AppThemeMode(this.code);

  /// 持久化用的稳定标识。
  final String code;

  static AppThemeMode? fromCode(String? code) {
    if (code == null) return null;
    for (final mode in AppThemeMode.values) {
      if (mode.code == code) return mode;
    }
    return null;
  }
}

/// 应用设置、收藏与最近使用记录，改动后立即生效并写回本地。
class SettingsController extends ChangeNotifier {
  SettingsController({
    SettingsStore? store,
    this.themeMode = AppThemeMode.system,
    this.language = AppLanguage.zh,
  }) : _store = store ?? defaultStore ?? const SettingsStore();

  /// 测试用：不显式传 `store` 时改用这个存储，免得读写开发机上的真实配置。
  @visibleForTesting
  static SettingsStore? defaultStore;

  static const String _themeKey = 'theme_mode';
  static const String _languageKey = 'language';
  static const String _favoritesKey = 'favorites';
  static const String _recentsKey = 'recents';

  /// 最近使用最多保留的条数。
  static const int recentLimit = 12;

  final SettingsStore _store;

  /// 当前主题模式，默认跟随系统。
  AppThemeMode themeMode;

  /// 当前界面语言，默认简体中文。
  AppLanguage language;

  /// 收藏的实验 id，最新收藏的排在最前。
  final List<String> favorites = <String>[];

  /// 最近使用的实验 id，最新使用的排在最前。
  final List<String> recents = <String>[];

  /// 读取本地设置；没有存过或读取失败时保持构造时的默认值。
  Future<void> load() async {
    final values = await _store.readAll();
    var changed = false;

    final storedMode = AppThemeMode.fromCode(values[_themeKey]);
    if (storedMode != null && storedMode != themeMode) {
      themeMode = storedMode;
      changed = true;
    }

    final storedLanguage = AppLanguage.fromCode(values[_languageKey]);
    if (storedLanguage != null && storedLanguage != language) {
      language = storedLanguage;
      changed = true;
    }

    final storedFavorites = _decodeIdList(values[_favoritesKey]);
    if (storedFavorites.isNotEmpty) {
      favorites
        ..clear()
        ..addAll(storedFavorites);
      changed = true;
    }

    final storedRecents = _decodeIdList(values[_recentsKey]);
    if (storedRecents.isNotEmpty) {
      recents
        ..clear()
        ..addAll(storedRecents.take(recentLimit));
      changed = true;
    }

    if (changed) notifyListeners();
  }

  /// 按当前主题模式与系统明暗解析配色。
  AppPalette paletteFor(Brightness platformBrightness) {
    final dark = switch (themeMode) {
      AppThemeMode.system => platformBrightness == Brightness.dark,
      AppThemeMode.light => false,
      AppThemeMode.dark => true,
    };
    return dark ? kDarkPalette : kLightPalette;
  }

  void setLanguage(AppLanguage value) {
    if (language == value) return;
    language = value;
    notifyListeners();
    unawaited(_store.write(_languageKey, value.code));
  }

  /// 深链指定的主题优先显示，但不写回本地设置。
  void overrideThemeMode(AppThemeMode mode) {
    if (themeMode == mode) return;
    themeMode = mode;
    notifyListeners();
  }

  void setThemeMode(AppThemeMode mode) {
    if (themeMode == mode) return;
    themeMode = mode;
    notifyListeners();
    unawaited(_store.write(_themeKey, mode.code));
  }

  bool isFavorite(String toolId) => favorites.contains(toolId);

  /// 切换收藏状态，返回切换后是否为已收藏。
  bool toggleFavorite(String toolId) {
    final nowFavorite = !favorites.remove(toolId);
    if (nowFavorite) favorites.insert(0, toolId);
    notifyListeners();
    unawaited(_writeList(_favoritesKey, favorites));
    return nowFavorite;
  }

  /// 记录一次使用；同一实验重复打开会移到最前，最多保留 [recentLimit] 条。
  void recordRecent(String toolId) {
    if (recents.isNotEmpty && recents.first == toolId) return;
    recents.remove(toolId);
    recents.insert(0, toolId);
    if (recents.length > recentLimit) {
      recents.removeRange(recentLimit, recents.length);
    }
    notifyListeners();
    unawaited(_writeList(_recentsKey, recents));
  }

  void clearRecents() {
    if (recents.isEmpty) return;
    recents.clear();
    notifyListeners();
    unawaited(_writeList(_recentsKey, recents));
  }

  void clearFavorites() {
    if (favorites.isEmpty) return;
    favorites.clear();
    notifyListeners();
    unawaited(_writeList(_favoritesKey, favorites));
  }

  /// 重置收藏、最近使用记录、主题与界面语言。
  void resetAll() {
    favorites.clear();
    recents.clear();
    themeMode = AppThemeMode.system;
    language = AppLanguage.zh;
    notifyListeners();
    unawaited(_writeList(_favoritesKey, favorites));
    unawaited(_writeList(_recentsKey, recents));
    unawaited(_store.write(_themeKey, themeMode.code));
    unawaited(_store.write(_languageKey, language.code));
  }

  Future<void> _writeList(String key, List<String> ids) =>
      _store.write(key, jsonEncode(ids));

  static List<String> _decodeIdList(String? raw) {
    if (raw == null || raw.isEmpty) return const <String>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const <String>[];
      final result = <String>[];
      for (final item in decoded) {
        if (item is String && item.isNotEmpty && !result.contains(item)) {
          result.add(item);
        }
      }
      return result;
    } on Object {
      return const <String>[];
    }
  }
}
