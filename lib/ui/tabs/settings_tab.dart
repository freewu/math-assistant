import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../../state/catalog_controller.dart';
import '../../state/settings_controller.dart';
import '../../theme/app_theme.dart';

/// 设置页：主题外观、本地数据管理与关于信息。
class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key, required this.catalog, required this.settings});

  final CatalogController catalog;
  final SettingsController settings;

  Future<void> _confirmAction(
    BuildContext context, {
    required String title,
    required String body,
    required String confirmLabel,
    required VoidCallback onConfirm,
    required String successMessage,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(t.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(confirmLabel),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) return;
    onConfirm();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(successMessage),
          duration: const Duration(milliseconds: 1400),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: Listenable.merge([catalog, settings]),
        builder: (context, _) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
                children: [
                  Text(
                    t.settingsTitle,
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 18),
                  _GroupLabel(
                    icon: Icons.palette_outlined,
                    title: t.appearanceSection,
                  ),
                  const SizedBox(height: 8),
                  _Card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ThemeSelector(
                          mode: settings.themeMode,
                          onChanged: settings.setThemeMode,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 15,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                t.appearanceHint,
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _GroupLabel(
                    icon: Icons.translate_rounded,
                    title: t.languageSection,
                  ),
                  const SizedBox(height: 8),
                  _Card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _LanguageSelector(
                          language: settings.language,
                          onChanged: settings.setLanguage,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 15,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                t.languageHint,
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _GroupLabel(
                    icon: Icons.storage_outlined,
                    title: t.dataSection,
                  ),
                  const SizedBox(height: 8),
                  _Card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _DataRow(
                          icon: Icons.star_outline_rounded,
                          label: t.dataFavoritesCount,
                          value: t.favoriteCountValue(
                            settings.favorites.length,
                          ),
                          color: const Color(0xFFF59E0B),
                        ),
                        Divider(height: 20, color: AppColors.outline),
                        _DataRow(
                          icon: Icons.history_rounded,
                          label: t.dataRecentsCount,
                          value: t.recentCountValue(settings.recents.length),
                          color: AppColors.primary,
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              key: const ValueKey('settings-clear-recents'),
                              onPressed: settings.recents.isEmpty
                                  ? null
                                  : () => _confirmAction(
                                      context,
                                      title: t.clearRecentsTitle,
                                      body: t.clearRecentsBody,
                                      confirmLabel: t.clearRecents,
                                      onConfirm: settings.clearRecents,
                                      successMessage: t.recentsCleared,
                                    ),
                              icon: const Icon(
                                Icons.delete_sweep_outlined,
                                size: 17,
                              ),
                              label: Text(t.clearRecents),
                            ),
                            OutlinedButton.icon(
                              key: const ValueKey('settings-clear-favorites'),
                              onPressed: settings.favorites.isEmpty
                                  ? null
                                  : () => _confirmAction(
                                      context,
                                      title: t.clearFavoritesTitle,
                                      body: t.clearFavoritesBody,
                                      confirmLabel: t.clearFavorites,
                                      onConfirm: settings.clearFavorites,
                                      successMessage: t.favoritesCleared,
                                    ),
                              icon: const Icon(
                                Icons.star_outline_rounded,
                                size: 17,
                              ),
                              label: Text(t.clearFavorites),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Divider(height: 16, color: AppColors.outline),
                        TextButton.icon(
                          key: const ValueKey('settings-reset-all'),
                          onPressed: () => _confirmAction(
                            context,
                            title: t.resetAllTitle,
                            body: t.resetAllBody,
                            confirmLabel: t.resetAll,
                            onConfirm: settings.resetAll,
                            successMessage: t.resetDone,
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.error,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 6,
                            ),
                          ),
                          icon: const Icon(Icons.restart_alt_rounded, size: 17),
                          label: Text(t.resetAll),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _GroupLabel(
                    icon: Icons.info_outline_rounded,
                    title: t.aboutSection,
                  ),
                  const SizedBox(height: 8),
                  _Card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(13),
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [AppColors.primary, AppColors.violet],
                                ),
                              ),
                              child: Icon(
                                Icons.functions_rounded,
                                size: 24,
                                color: AppColors.onPrimary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t.appTitle,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    t.aboutVersion(AppStrings.version),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          t.aboutDesc,
                          style: const TextStyle(fontSize: 13, height: 1.65),
                        ),
                        const SizedBox(height: 12),
                        _AboutLine(
                          icon: Icons.dataset_outlined,
                          text: t.aboutSource,
                        ),
                        const SizedBox(height: 8),
                        _AboutLine(
                          icon: Icons.cloud_off_outlined,
                          text: t.aboutOffline,
                        ),
                        const SizedBox(height: 8),
                        _AboutLine(
                          icon: Icons.phone_android_outlined,
                          text: t.aboutLocalData,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: AppColors.primary),
        const SizedBox(width: 7),
        Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: child,
    );
  }
}

class _ThemeSelector extends StatelessWidget {
  const _ThemeSelector({required this.mode, required this.onChanged});

  final AppThemeMode mode;
  final ValueChanged<AppThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final options = <(AppThemeMode, String, IconData)>[
      (AppThemeMode.system, t.themeSystem, Icons.brightness_auto_outlined),
      (AppThemeMode.light, t.themeLight, Icons.light_mode_outlined),
      (AppThemeMode.dark, t.themeDark, Icons.dark_mode_outlined),
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        children: [
          for (final option in options)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Material(
                  color: mode == option.$1
                      ? AppColors.surface
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: ValueKey('theme-${option.$1.code}'),
                    onTap: () => onChanged(option.$1),
                    child: Container(
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(9),
                        border: mode == option.$1
                            ? Border.all(
                                color: AppColors.primary.withValues(
                                  alpha: 0.45,
                                ),
                              )
                            : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            option.$3,
                            size: 16,
                            color: mode == option.$1
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              option.$2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: mode == option.$1
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: mode == option.$1
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LanguageSelector extends StatelessWidget {
  const _LanguageSelector({required this.language, required this.onChanged});

  final AppLanguage language;
  final ValueChanged<AppLanguage> onChanged;

  @override
  Widget build(BuildContext context) {
    final options = <(AppLanguage, String, IconData)>[
      (AppLanguage.zh, t.languageChinese, Icons.translate_rounded),
      (AppLanguage.en, t.languageEnglish, Icons.language_rounded),
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        children: [
          for (final option in options)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Material(
                  color: language == option.$1
                      ? AppColors.surface
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: ValueKey('language-${option.$1.code}'),
                    onTap: () => onChanged(option.$1),
                    child: Container(
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(9),
                        border: language == option.$1
                            ? Border.all(
                                color: AppColors.primary.withValues(
                                  alpha: 0.45,
                                ),
                              )
                            : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            option.$3,
                            size: 16,
                            color: language == option.$1
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              option.$2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: language == option.$1
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: language == option.$1
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DataRow extends StatelessWidget {
  const _DataRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _AboutLine extends StatelessWidget {
  const _AboutLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: AppColors.textSecondary),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
