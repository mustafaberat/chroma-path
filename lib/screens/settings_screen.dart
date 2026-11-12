import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../analytics/analytics_events.dart';
import '../analytics/analytics_service.dart';
import '../app_scope.dart';
import '../config/app_config.dart';
import '../config/tokens.dart';
import '../l10n/app_localizations.dart';
import '../services/settings_service.dart';
import '../ui/cafe_assets.dart';
import '../ui/cafe_images.dart';
import '../ui/cafe_scaffold.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  @override
  void initState() {
    super.initState();
    AnalyticsService.instance.logScreen(AnalyticsValues.settings);
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppScope.of(context).settings;
    final l10n = AppLocalizations.of(context);
    final lang = settings.language;

    return CafeScaffold(
      body: Column(
        children: [
          CafeHeader(
            title: l10n.settings,
            onBack: () => Navigator.of(context).pop(),
            backTooltip: l10n.back,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
              children: [
                NineSlice(
                  asset: CafeAssets.panelCard,
                  center: CafeSlices.panelCard,
                  padding: const EdgeInsets.fromLTRB(10, 12, 10, 16),
                  child: Column(
                    children: [
                      _ToggleRow(
                        badge: CafeAssets.badge0,
                        icon: CafeAssets.iconSound,
                        title: l10n.settingsSound,
                        value: settings.sound,
                        onChanged: settings.setSound,
                      ),
                      _ToggleRow(
                        badge: CafeAssets.badge1,
                        icon: CafeAssets.iconMusic,
                        title: l10n.settingsMusic,
                        value: settings.music,
                        onChanged: settings.setMusic,
                      ),
                      _ToggleRow(
                        badge: CafeAssets.badge2,
                        icon: CafeAssets.iconVibe,
                        title: l10n.settingsHaptics,
                        value: settings.haptics,
                        onChanged: settings.setHaptics,
                      ),
                      _NavRow(
                        badge: CafeAssets.badge3,
                        icon: CafeAssets.iconGlobe,
                        title: l10n.settingsLanguage,
                        trailing: Text(
                          lang == null ? l10n.settingsLanguageSystem : SettingsService.languageNames[lang]!,
                          style: CafeFonts.baloo(size: 13, weight: FontWeight.w600, color: AppColors.muted),
                        ),
                        onTap: () => _pickLanguage(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                NineSlice(
                  asset: CafeAssets.panelCard,
                  center: CafeSlices.panelCard,
                  padding: const EdgeInsets.fromLTRB(10, 12, 10, 16),
                  child: Column(
                    children: [
                      _NavRow(
                        icon: CafeAssets.iconShield,
                        title: l10n.settingsPrivacy,
                        onTap: () => _openPrivacy(context),
                      ),
                      _NavRow(
                        icon: CafeAssets.iconTrash,
                        title: l10n.resetProgress,
                        titleColor: AppColors.berry,
                        onTap: () => _resetProgress(context),
                      ),
                      FutureBuilder<PackageInfo>(
                        future: _info,
                        builder: (context, snapshot) {
                          final version = snapshot.data?.version ?? '…';
                          return _NavRow(
                            icon: CafeAssets.iconInfo,
                            title: l10n.settingsVersion,
                            trailing: Text(version, style: CafeFonts.baloo(size: 14, color: AppColors.muted)),
                            showChevron: false,
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pushNamed(AppRoutes.howTo, arguments: false),
                    child: Text(l10n.howToPlay, style: CafeFonts.baloo(size: 14, color: AppColors.muted)),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ChefShadow(
              height: 120,
              child: Image.asset(CafeAssets.chefHome, height: 120, fit: BoxFit.contain),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openPrivacy(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final uri = Uri.parse(AppIdentity.privacyUrl);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.openFailed)));
    }
  }

  Future<void> _resetProgress(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final clear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(l10n.resetProgress, style: CafeFonts.paytone(size: 20)),
        content: Text(l10n.resetProgressBody, style: CafeFonts.baloo(size: 14, weight: FontWeight.w600, color: AppColors.muted)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.resetAction, style: const TextStyle(color: AppColors.berry))),
        ],
      ),
    );
    if (clear == true && context.mounted) {
      await AppScope.read(context).progress.resetAll();
    }
  }

  Future<void> _pickLanguage(BuildContext context) async {
    final settings = AppScope.read(context).settings;
    final l10n = AppLocalizations.of(context);
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.62,
            child: ListView(
              children: [
                ListTile(
                  title: Text(l10n.settingsLanguageSystem),
                  trailing: settings.language == null ? const Icon(Icons.check_rounded) : null,
                  onTap: () => Navigator.of(context).pop(''),
                ),
                for (final code in SettingsService.supportedLanguages)
                  ListTile(
                    title: Text(SettingsService.languageNames[code]!),
                    trailing: settings.language == code ? const Icon(Icons.check_rounded) : null,
                    onTap: () => Navigator.of(context).pop(code),
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (selected == null) return;
    await settings.setLanguage(selected.isEmpty ? null : selected);
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.badge,
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final String badge;
  final String icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      splashColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            _BadgeIcon(badge: badge, icon: icon),
            const SizedBox(width: 10),
            Expanded(child: Text(title, style: CafeFonts.baloo(size: 15))),
            Image.asset(value ? CafeAssets.toggleOn : CafeAssets.toggleOff, width: 42, height: 24),
          ],
        ),
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({
    required this.icon,
    required this.title,
    this.badge,
    this.trailing,
    this.onTap,
    this.titleColor,
    this.showChevron = true,
  });

  final String? badge;
  final String icon;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? titleColor;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Row(
          children: [
            if (badge != null) _BadgeIcon(badge: badge!, icon: icon) else Image.asset(icon, width: 22, height: 22),
            const SizedBox(width: 10),
            Expanded(child: Text(title, style: CafeFonts.baloo(size: 15, color: titleColor ?? AppColors.ink))),
            ?trailing,
            if (showChevron) ...[
              const SizedBox(width: 6),
              Image.asset(CafeAssets.iconChev, width: 10, height: 16),
            ],
          ],
        ),
      ),
    );
  }
}

class _BadgeIcon extends StatelessWidget {
  const _BadgeIcon({required this.badge, required this.icon});

  final String badge;
  final String icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      height: 36,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(badge, width: 36, height: 36),
          Image.asset(icon, width: 18, height: 18),
        ],
      ),
    );
  }
}
