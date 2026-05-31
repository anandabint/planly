import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controllers/settings_controller.dart';
import '../providers/repository_providers.dart';
import '../utils/excel_export.dart';

/// Halaman pengaturan: tampilan, notifikasi, data, tentang, dan lainnya.
class SettingScreen extends ConsumerWidget {
  const SettingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          // ── TAMPILAN ──────────────────────────────────────────────
          _SectionHeader('Tampilan'),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Mode gelap'),
            value: settings.darkMode,
            onChanged: controller.setDarkMode,
          ),
          ListTile(
            leading: const Icon(Icons.language_outlined),
            title: const Text('Bahasa'),
            subtitle: Text(_languageLabel(settings.language)),
            onTap: () async {
              final picked = await _pickLanguage(context, settings.language);
              if (picked != null) {
                await controller.setLanguage(picked);
              }
            },
          ),

          // ── NOTIFIKASI ────────────────────────────────────────────
          _SectionHeader('Notifikasi'),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: const Text('Aktifkan notifikasi'),
            value: settings.notifEnabled,
            onChanged: controller.setNotifEnabled,
          ),
          ListTile(
            leading: const Icon(Icons.schedule_outlined),
            title: const Text('Jam pengingat hari-H'),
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
          _SectionHeader('Data'),
          ListTile(
            leading: const Icon(Icons.file_download_outlined),
            title: const Text('Export semua grup ke Excel'),
            onTap: () => _exportAllGroups(context, ref),
          ),
          ListTile(
            leading: Icon(Icons.delete_forever_outlined,
                color: Theme.of(context).colorScheme.error),
            title: Text(
              'Hapus semua data',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            onTap: () => _confirmDeleteAll(context, ref),
          ),

          // ── TENTANG ───────────────────────────────────────────────
          _SectionHeader('Tentang'),
          const ListTile(
            leading: Icon(Icons.apps_outlined),
            title: Text('Nama aplikasi'),
            subtitle: Text('Planly'),
          ),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Versi'),
            subtitle: Text('1.0.0'),
          ),
          const ListTile(
            leading: Icon(Icons.person_outline),
            title: Text('Developer'),
            subtitle: Text('Ananda Bintang R.'),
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
            title: const Text('Lisensi'),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'Planly',
              applicationVersion: '1.0.0',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Kebijakan privasi'),
            onTap: () => _showPrivacyDialog(context),
          ),

          // ── LAINNYA ───────────────────────────────────────────────
          _SectionHeader('Lainnya'),
          ListTile(
            leading: const Icon(Icons.bug_report_outlined),
            title: const Text('Laporkan bug'),
            onTap: () => _openExternalUrl(
              context,
              Uri(scheme: 'mailto', path: 'anandabramadhan@gmail.com'),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.star_outline),
            title: const Text('Beri rating aplikasi'),
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Segera hadir di Play Store')),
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
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Bahasa'),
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
  const hours = [6, 7, 8, 9];
  return showDialog<int>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Jam pengingat hari-H'),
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
  final messenger = ScaffoldMessenger.of(context);
  final groupRepo = ref.read(groupRepositoryProvider);
  final itemRepo = ref.read(itemRepositoryProvider);

  final groups = groupRepo.getAll();
  if (groups.isEmpty) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Belum ada data untuk diexport')),
    );
    return;
  }

  final entries = [
    for (final g in groups) (group: g, items: itemRepo.getByGroup(g.id)),
  ];

  try {
    final path = await exportAllGroupsToExcel(entries);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(path)], text: 'Export semua grup Planly'),
    );
  } catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text('Gagal export Excel: $e')),
    );
  }
}

/// Konfirmasi ganda lalu hapus semua grup (cascade ke item, foto, pengingat).
Future<void> _confirmDeleteAll(BuildContext context, WidgetRef ref) async {
  final first = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Hapus semua data?'),
      content: const Text('Yakin ingin menghapus semua grup dan item?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, true),
          child: const Text('Ya'),
        ),
      ],
    ),
  );
  if (first != true || !context.mounted) return;

  final second = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Tidak bisa dibatalkan'),
      content: const Text(
        'Semua data akan dihapus permanen dan tidak bisa dibatalkan. Lanjutkan?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(c).colorScheme.error,
          ),
          onPressed: () => Navigator.pop(c, true),
          child: const Text('Hapus semua'),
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
    const SnackBar(content: Text('Semua data telah dihapus')),
  );
}

/// Buka URL eksternal (browser/email); tampilkan snackbar bila gagal.
Future<void> _openExternalUrl(BuildContext context, Uri uri) async {
  final messenger = ScaffoldMessenger.of(context);
  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!ok) {
    messenger.showSnackBar(
      SnackBar(content: Text('Tidak bisa membuka $uri')),
    );
  }
}

void _showPrivacyDialog(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Kebijakan privasi'),
      content: const Text(
        'Semua data tersimpan lokal di perangkat Anda. '
        'Tidak ada data yang dikirim ke server.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c),
          child: const Text('Tutup'),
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
