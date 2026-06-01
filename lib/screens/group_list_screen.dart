import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../controllers/group_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/group.dart';
import '../providers/group_providers.dart';
import '../providers/summary_providers.dart';
import '../theme/app_colors.dart';
import '../utils/currency.dart';
import '../utils/page_transitions.dart';
import '../widgets/skeleton_loader.dart';
import 'group_detail_screen.dart';
import 'group_form_screen.dart';

/// Layar 1: daftar semua grup beserta total belum bayar per grup.
class GroupListScreen extends ConsumerWidget {
  const GroupListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final groupsAsync = ref.watch(groupsStreamProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appName)),
      body: Column(
        children: [
          const _HeaderCard(),
          Expanded(
            child: groupsAsync.when(
              loading: () => ListView(
                padding: const EdgeInsets.only(top: 4, bottom: 16),
                children: const [
                  SkeletonGroupCard(),
                  SkeletonGroupCard(),
                  SkeletonGroupCard(),
                  SkeletonGroupCard(),
                ],
              ),
              error: (error, _) =>
                  Center(child: Text(l10n.loadFailed(error.toString()))),
              data: (groups) {
                if (groups.isEmpty) {
                  return _EmptyState(
                    icon: Icons.inbox_outlined,
                    message: l10n.groupsEmpty,
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(top: 4, bottom: 16),
                  itemCount: groups.length,
                  itemBuilder: (context, index) =>
                      _GroupTile(group: groups[index]),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          HapticFeedback.lightImpact();
          Navigator.push(
            context,
            SlidePageRoute(page: const GroupFormScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

/// Header real time di atas daftar grup: tanggal + greeting (diperbarui tiap
/// menit) serta ringkasan total belum bayar dan jumlah item mendesak.
class _HeaderCard extends ConsumerStatefulWidget {
  const _HeaderCard();

  @override
  ConsumerState<_HeaderCard> createState() => _HeaderCardState();
}

class _HeaderCardState extends ConsumerState<_HeaderCard> {
  late DateTime _now;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    // Tanggal & greeting ikut berubah saat jam/hari berganti.
    _timer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => setState(() => _now = DateTime.now()),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final totalUnpaid = ref.watch(totalUnpaidAllGroupsProvider);
    final urgentCount = ref.watch(urgentItemCountAllGroupsProvider);

    return Card(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat.yMMMMEEEEd(locale).format(_now),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _greetingText(l10n, _now.hour),
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _HeaderMetric(
                    label: l10n.unpaid,
                    value: formatRupiah(totalUnpaid),
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                Expanded(
                  child: _HeaderMetric(
                    label: l10n.urgent,
                    value: l10n.urgentItemsCount(urgentCount),
                    color: urgentCount > 0
                        ? theme.colorScheme.error
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Satu metric (label kecil + nilai tebal) di dalam [_HeaderCard].
class _HeaderMetric extends StatelessWidget {
  const _HeaderMetric({
    required this.label,
    required this.value,
    this.color,
  });

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color ?? theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

/// Sapaan otomatis berdasarkan jam (24 jam), mengikuti bahasa aktif.
String _greetingText(AppLocalizations l10n, int hour) {
  if (hour >= 4 && hour < 11) return l10n.greetingMorning;
  if (hour >= 11 && hour < 15) return l10n.greetingAfternoon;
  if (hour >= 15 && hour < 18) return l10n.greetingEvening;
  return l10n.greetingNight;
}

class _GroupTile extends ConsumerWidget {
  const _GroupTile({required this.group});

  final Group group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final totals = ref.watch(groupTotalsProvider(group.id));
    final urgentCount = ref.watch(urgentItemCountProvider(group.id));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Dismissible(
        key: ValueKey(group.id),
        direction: DismissDirection.endToStart,
        background: const _DeleteBackground(),
        confirmDismiss: (_) async {
          final confirmed = await _confirmDeleteGroup(context, group.title);
          if (confirmed) {
            await ref.read(groupControllerProvider.notifier).delete(group.id);
          }
          // Selalu false: biarkan stream yang menghapus baris dari list.
          return false;
        },
        child: Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            leading: _GroupLeadingIcon(colorValue: group.color),
            title: Row(
              children: [
                Expanded(child: Text(group.title)),
                if (urgentCount > 0) ...[
                  const SizedBox(width: 8),
                  _UrgentBadge(count: urgentCount),
                ],
              ],
            ),
            subtitle: Text(l10n.unpaidColon(formatRupiah(totals.unpaid))),
            trailing: PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (value) async {
                final notifier = ref.read(groupControllerProvider.notifier);
                if (value == 'duplicate') {
                  final messenger = ScaffoldMessenger.of(context);
                  await notifier.duplicate(group.id);
                  messenger.showSnackBar(
                    SnackBar(content: Text(l10n.groupDuplicated)),
                  );
                } else if (value == 'delete') {
                  final confirmed =
                      await _confirmDeleteGroup(context, group.title);
                  if (confirmed) await notifier.delete(group.id);
                }
              },
              itemBuilder: (context) => <PopupMenuEntry<String>>[
                PopupMenuItem(value: 'duplicate', child: Text(l10n.duplicate)),
                PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
              ],
            ),
            onTap: () => Navigator.push(
              context,
              SlidePageRoute(
                page: GroupDetailScreen(groupId: group.id),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<bool> _confirmDeleteGroup(BuildContext context, String title) async {
  final l10n = AppLocalizations.of(context)!;
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.deleteGroupTitle),
      content: Text(l10n.deleteGroupMessage(title)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Badge merah kecil berisi jumlah item mendesak pada sebuah grup.
class _UrgentBadge extends StatelessWidget {
  const _UrgentBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: const BoxDecoration(
        color: AppColors.error,
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      child: Text(
        '$count',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// Ikon grup di kiri baris: kotak membulat dengan latar tinted sesuai warna
/// label (atau navy jika grup tanpa warna).
class _GroupLeadingIcon extends StatelessWidget {
  const _GroupLeadingIcon({required this.colorValue});

  final int? colorValue;

  @override
  Widget build(BuildContext context) {
    final base = colorValue != null ? Color(colorValue!) : AppColors.primary;
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: base.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(Icons.folder_rounded, color: base, size: 22),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.error,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: const Icon(Icons.delete, color: Colors.white),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: color),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
