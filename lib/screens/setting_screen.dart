import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controllers/settings_controller.dart';
import '../l10n/app_localizations.dart';
import '../providers/repository_providers.dart';
import '../utils/excel_export.dart';

/// Halaman pengaturan: tampilan, notifikasi, data, tentang, dan lainnya.
class SettingScreen extends ConsumerWidget {
  const SettingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        children: [
          // ── TAMPILAN ──────────────────────────────────────────────
          _SectionHeader(l10n.sectionDisplay),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: Text(l10n.darkMode),
            value: settings.darkMode,
            onChanged: controller.setDarkMode,
          ),
          ListTile(
            leading: const Icon(Icons.language_outlined),
            title: Text(l10n.language),
            subtitle: Text(_languageLabel(settings.language)),
            onTap: () async {
              final picked = await _pickLanguage(context, settings.language);
              if (picked != null) {
                await controller.setLanguage(picked);
              }
            },
          ),

          // ── NOTIFIKASI ────────────────────────────────────────────
          _SectionHeader(l10n.sectionNotifications),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: Text(l10n.enableNotifications),
            value: settings.notifEnabled,
            onChanged: controller.setNotifEnabled,
          ),
          ListTile(
            leading: const Icon(Icons.schedule_outlined),
            title: Text(l10n.reminderHour),
            subtitle: Text(_formatHour(settings.remindHour)),
            enabled: settings.notifEnabled,
            onTap: () async {
              final picked =
                  await _pickRemindHour(context, settings.remindHour);
              if (picked != null) {
                await controller.setRemindHour(picked);
              }
            },
          ),

          // ── DATA ──────────────────────────────────────────────────
          _SectionHeader(l10n.sectionData),
          ListTile(
            leading: const Icon(Icons.file_download_outlined),
            title: Text(l10n.exportAllExcel),
            onTap: () => _exportAllGroups(context, ref),
          ),
          ListTile(
            leading: Icon(Icons.delete_forever_outlined,
                color: Theme.of(context).colorScheme.error),
            title: Text(
              l10n.deleteAllData,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            onTap: () => _confirmDeleteAll(context, ref),
          ),

          // ── TENTANG ───────────────────────────────────────────────
          _SectionHeader(l10n.sectionAbout),
          ListTile(
            leading: const Icon(Icons.apps_outlined),
            title: Text(l10n.appNameLabel),
            subtitle: const Text('Planly'),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.version),
            subtitle: const Text('1.0.0'),
          ),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text(l10n.developer),
            subtitle: const Text('Ananda Bintang R.'),
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt_outlined),
            title: const Text('Instagram'),
            subtitle: const Text('@anandabint'),
            onTap: () => _openExternalUrl(
              context,
              Uri.parse('https://instagram.com/anandabint'),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(l10n.license),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'Planly',
              applicationVersion: '1.0.0',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(l10n.privacyPolicy),
            onTap: () => _showPrivacyDialog(context),
          ),

          // ── LAINNYA ───────────────────────────────────────────────
          _SectionHeader(l10n.sectionOther),
          ListTile(
            leading: const Icon(Icons.bug_report_outlined),
            title: Text(l10n.reportBug),
            onTap: () => _openExternalUrl(
              context,
              Uri(scheme: 'mailto', path: 'anandabramadhan@gmail.com'),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.star_outline),
            title: Text(l10n.rateApp),
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.comingSoonPlayStore)),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

/// "HH.00" untuk jam pengingat, mis. 8 → "08.00".
String _formatHour(int hour) => '${hour.toString().padLeft(2, '0')}.00';

/// Pilihan bahasa antarmuka: kode tersimpan → label tampilan.
const _languages = {'id': 'Bahasa Indonesia', 'en': 'English'};

/// Label bahasa untuk kode tersimpan (default Bahasa Indonesia).
String _languageLabel(String code) => _languages[code] ?? _languages['id']!;

/// Dialog pilih bahasa antarmuka. Untuk sekarang hanya menyimpan preferensi;
/// terjemahan penuh menyusul.
Future<String?> _pickLanguage(BuildContext context, String current) {
  final l10n = AppLocalizations.of(context)!;
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.language),
      content: RadioGroup<String>(
        groupValue: current,
        onChanged: (value) => Navigator.pop(dialogContext, value),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final entry in _languages.entries)
              RadioListTile<String>(
                value: entry.key,
                title: Text(entry.value),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Dialog pilih jam pengingat (06.00 / 07.00 / 08.00 / 09.00).
Future<int?> _pickRemindHour(BuildContext context, int current) {
  final l10n = AppLocalizations.of(context)!;
  const hours = [6, 7, 8, 9];
  return showDialog<int>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.reminderHour),
      content: RadioGroup<int>(
        groupValue: current,
        onChanged: (value) => Navigator.pop(dialogContext, value),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final h in hours)
              RadioListTile<int>(
                value: h,
                title: Text(_formatHour(h)),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Export seluruh grup ke satu file Excel lalu buka share sheet.
Future<void> _exportAllGroups(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  final groupRepo = ref.read(groupRepositoryProvider);
  final itemRepo = ref.read(itemRepositoryProvider);

  final groups = groupRepo.getAll();
  if (groups.isEmpty) {
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.noDataToExport)),
    );
    return;
  }

  final entries = [
    for (final g in groups) (group: g, items: itemRepo.getByGroup(g.id)),
  ];

  try {
    final path = await exportAllGroupsToExcel(entries);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(path)], text: l10n.exportAllShareText),
    );
  } catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.excelExportFailed(e.toString()))),
    );
  }
}

/// Konfirmasi ganda lalu hapus semua grup (cascade ke item, foto, pengingat).
Future<void> _confirmDeleteAll(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final first = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(l10n.deleteAllTitle),
      content: Text(l10n.deleteAllMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, true),
          child: Text(l10n.yes),
        ),
      ],
    ),
  );
  if (first != true || !context.mounted) return;

  final second = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(l10n.cannotBeUndoneTitle),
      content: Text(l10n.deleteAllConfirmMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(c).colorScheme.error,
          ),
          onPressed: () => Navigator.pop(c, true),
          child: Text(l10n.deleteAll),
        ),
      ],
    ),
  );
  if (second != true || !context.mounted) return;

  final messenger = ScaffoldMessenger.of(context);
  final groupRepo = ref.read(groupRepositoryProvider);
  for (final group in groupRepo.getAll()) {
    await groupRepo.delete(group.id);
  }
  messenger.showSnackBar(
    SnackBar(content: Text(l10n.allDataDeleted)),
  );
}

/// Buka URL eksternal (browser/email); tampilkan snackbar bila gagal.
Future<void> _openExternalUrl(BuildContext context, Uri uri) async {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!ok) {
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.cannotOpenUrl(uri.toString()))),
    );
  }
}

void _showPrivacyDialog(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(l10n.privacyPolicy),
      content: Text(l10n.privacyPolicyBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c),
          child: Text(l10n.close),
        ),
      ],
    ),
  );
}

/// Judul section pengaturan (huruf kecil tebal berwarna aksen).
class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
