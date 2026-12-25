import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart' hide ListenerId;

import '../l10n/app_strings.dart';
import '../state/settings_controller.dart';

/// 桌面端系统托盘：提供显示主窗口、外观主题、界面语言与退出入口。
///
/// 关闭主窗口时最小化到托盘，点击托盘图标或菜单「显示主窗口」恢复。
class SystemTrayService {
  TrayIcon? _trayIcon;
  Image? _trayImage;
  Window? _window;
  SettingsController? _settings;

  MenuItem? _showItem;
  MenuItem? _appearanceItem;
  MenuItem? _languageItem;
  MenuItem? _quitItem;
  final Map<AppThemeMode, MenuItem> _themeItems = <AppThemeMode, MenuItem>{};
  final Map<AppLanguage, MenuItem> _languageItems = <AppLanguage, MenuItem>{};
  final List<Menu> _ownedMenus = <Menu>[];

  ListenerId? _trayListenerId;
  ListenerId? _windowListenerId;
  bool _initialized = false;
  bool _quitting = false;

  bool get _isDesktop =>
      !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

  bool get _isTest => Platform.environment['FLUTTER_TEST'] == 'true';

  void init(SettingsController settings) {
    if (_initialized || !_isDesktop || _isTest) return;
    _settings = settings;
    settings.addListener(_onSettingsChanged);

    final tray = TrayIcon.create();
    if (tray == null) return;
    _trayIcon = tray;

    final icon = ImageAsset.fromAsset('assets/icons/tray_icon.png');
    if (icon != null) {
      _trayImage = icon;
      tray.icon = icon;
    }
    tray.setTooltip(t.appTitle);

    final menu = _buildMenu();
    if (menu != null) {
      _ownedMenus.add(menu);
      tray.setContextMenu(menu);
      tray.setContextMenuTrigger(ContextMenuTrigger.rightClicked);
    }
    _trayListenerId = tray.addListener(_onTrayEvent);
    tray.setVisible(true);

    final window = WindowManager.instance.getCurrent();
    if (window != null) {
      _window = window;
      _windowListenerId = window.addListener(_onWindowEvent);
    }

    _applySettings();
    _initialized = true;
  }

  void dispose() {
    if (!_initialized) return;
    _initialized = false;
    _settings?.removeListener(_onSettingsChanged);

    final tray = _trayIcon;
    if (tray != null) {
      if (_trayListenerId != null) tray.removeListener(_trayListenerId!);
      tray.setVisible(false);
      tray.dispose();
    }
    _trayIcon = null;
    _trayListenerId = null;

    final window = _window;
    if (window != null && _windowListenerId != null) {
      window.removeListener(_windowListenerId!);
    }
    _window = null;
    _windowListenerId = null;

    _trayImage?.dispose();
    _trayImage = null;

    for (final menu in _ownedMenus) {
      menu.dispose();
    }
    _ownedMenus.clear();
    _showItem = null;
    _appearanceItem = null;
    _languageItem = null;
    _quitItem = null;
    _themeItems.clear();
    _languageItems.clear();
    _settings = null;
  }

  Menu? _buildMenu() {
    final menu = Menu.create();
    if (menu == null) return null;

    _showItem = _createItem(t.trayShowWindow, MenuItemType.normal);
    if (_showItem != null) {
      _showItem!.addListener((event) {
        if (event is MenuItemClickedEvent) _showWindow();
      });
      menu.addItem(_showItem);
    }

    final appearanceMenu = Menu.create();
    _appearanceItem = _createItem(t.trayAppearance, MenuItemType.submenu);
    if (appearanceMenu != null && _appearanceItem != null) {
      _ownedMenus.add(appearanceMenu);
      for (final mode in AppThemeMode.values) {
        final item = _createItem(_themeLabel(mode), MenuItemType.checkbox);
        if (item == null) continue;
        item.addListener((event) {
          if (event is MenuItemClickedEvent) _settings?.setThemeMode(mode);
        });
        _themeItems[mode] = item;
        appearanceMenu.addItem(item);
      }
      _appearanceItem!.submenu = appearanceMenu;
      menu.addItem(_appearanceItem);
    }

    final languageMenu = Menu.create();
    _languageItem = _createItem(t.trayLanguage, MenuItemType.submenu);
    if (languageMenu != null && _languageItem != null) {
      _ownedMenus.add(languageMenu);
      for (final language in AppLanguage.values) {
        final item = _createItem(
          _languageLabel(language),
          MenuItemType.checkbox,
        );
        if (item == null) continue;
        item.addListener((event) {
          if (event is MenuItemClickedEvent) _settings?.setLanguage(language);
        });
        _languageItems[language] = item;
        languageMenu.addItem(item);
      }
      _languageItem!.submenu = languageMenu;
      menu.addItem(_languageItem);
    }

    menu.addSeparator();
    _quitItem = _createItem(t.trayQuit, MenuItemType.normal);
    if (_quitItem != null) {
      _quitItem!.addListener((event) {
        if (event is MenuItemClickedEvent) _quit();
      });
      menu.addItem(_quitItem);
    }
    return menu;
  }

  MenuItem? _createItem(String label, MenuItemType type) =>
      MenuItem.createWithLabelAndType(label, type);

  String _themeLabel(AppThemeMode mode) => switch (mode) {
    AppThemeMode.system => t.themeSystem,
    AppThemeMode.light => t.themeLight,
    AppThemeMode.dark => t.themeDark,
  };

  String _languageLabel(AppLanguage language) => switch (language) {
    AppLanguage.zh => t.languageChinese,
    AppLanguage.en => t.languageEnglish,
  };

  /// 设置变化后同步菜单文字与勾选状态。
  void _applySettings() {
    final settings = _settings;
    if (settings == null) return;
    _showItem?.label = t.trayShowWindow;
    _appearanceItem?.label = t.trayAppearance;
    _languageItem?.label = t.trayLanguage;
    _quitItem?.label = t.trayQuit;
    _trayIcon?.setTooltip(t.appTitle);

    for (final entry in _themeItems.entries) {
      entry.value
        ..label = _themeLabel(entry.key)
        ..state = settings.themeMode == entry.key
            ? MenuItemState.checked
            : MenuItemState.unchecked;
    }
    for (final entry in _languageItems.entries) {
      entry.value
        ..label = _languageLabel(entry.key)
        ..state = settings.language == entry.key
            ? MenuItemState.checked
            : MenuItemState.unchecked;
    }
  }

  void _onSettingsChanged() => _applySettings();

  void _onTrayEvent(TrayIconEvent event) {
    if (event is TrayIconClickedEvent) _showWindow();
  }

  void _onWindowEvent(WindowEvent event) {
    if (event is WindowCloseRequestedEvent && !_quitting) {
      event.request.cancel();
      _window?.hide();
    }
  }

  void _showWindow() {
    final window = _window;
    if (window == null) return;
    if (window.isMinimized) window.restore();
    window.show();
    window.focus();
  }

  void _quit() {
    _quitting = true;
    dispose();
    exit(0);
  }
}
