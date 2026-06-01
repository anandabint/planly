import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../controllers/item_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/item.dart';
import '../providers/group_providers.dart';
import '../providers/item_providers.dart';
import '../theme/app_colors.dart';
import '../utils/currency.dart';
import '../utils/page_transitions.dart';
import '../widgets/skeleton_loader.dart';
import 'group_detail_screen.dart';

/// Filter yang tersedia di tab Tugas.
enum _TaskFilter { all, urgent, dueSoon, unpaid }

/// Label filter mengikuti bahasa aktif.
String _filterLabel(AppLocalizations l10n, _TaskFilter f) {
  switch (f) {
    case _TaskFilter.all:
      return l10n.filterAll;
    case _TaskFilter.urgent:
      return l10n.filterUrgent;
    case _TaskFilter.dueSoon:
      return l10n.filterDueSoon;
    case _TaskFilter.unpaid:
      return l10n.filterUnpaid;
  }
}

/// Tab Tasks: seluruh item belum lunas dari semua grup dalam satu daftar,
/// dengan filter dan urutan mendesak → tenggat terdekat → sisanya.
class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  _TaskFilter _filter = _TaskFilter.all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final groupsAsync = ref.watch(groupsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tasksTitle),
        bottom: _buildFilterBar(context),
      ),
      body: groupsAsync.when(
        loading: () => ListView(
          padding: const EdgeInsets.only(top: 4, bottom: 16),
          children: const [
            SkeletonItemCard(),
            SkeletonItemCard(),
            SkeletonItemCard(),
            SkeletonItemCard(),
          ],
        ),
        error: (error, _) =>
            Center(child: Text(l10n.loadFailed(error.toString()))),
        data: (groups) {
          // Nama grup untuk subtitle tiap item.
          final groupNameById = {for (final g in groups) g.id: g.title};

          // Kumpulkan semua item BELUM lunas dari tiap grup (reaktif terhadap
          // perubahan item mana pun). Grup yang stream-nya belum termuat
          // dianggap kosong sementara.
          final base = <Item>[];
          for (final g in groups) {
            final items = ref.watch(itemsStreamProvider(g.id)).valueOrNull;
            if (items != null) {
              base.addAll(items.where((i) => !i.isPaid));
            }
          }

          final visible = _applyFilter(base);
          if (visible.isEmpty) {
            return _EmptyState(message: _emptyMessage(l10n, _filter));
          }

          final showTotal = _filter == _TaskFilter.unpaid;
          return ListView(
            padding: const EdgeInsets.only(top: 4, bottom: 16),
            children: [
              if (showTotal) _TotalHeader(items: visible),
              for (final item in visible)
                _TaskCard(
                  item: item,
                  groupName: groupNameById[item.groupId] ?? '',
                ),
            ],
          );
        },
      ),
    );
  }

  /// Terapkan filter aktif lalu urutkan sesuai aturannya.
  List<Item> _applyFilter(List<Item> base) {
    switch (_filter) {
      case _TaskFilter.all:
      case _TaskFilter.unpaid:
        return [...base]..sort(_compareDefault);
      case _TaskFilter.urgent:
        return base.where((i) => i.isUrgent).toList()..sort(_compareDefault);
      case _TaskFilter.dueSoon:
        return base.where((i) => i.dueDate != null).toList()
          ..sort((a, b) => a.dueDate!.compareTo(b.dueDate!));
    }
  }

  /// Barisan filter chip di bawah judul AppBar.
  PreferredSizeWidget _buildFilterBar(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PreferredSize(
      preferredSize: const Size.fromHeight(56),
      child: SizedBox(
        height: 56,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          children: [
            for (final f in _TaskFilter.values)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(_filterLabel(l10n, f)),
                  selected: _filter == f,
                  onSelected: (_) => setState(() => _filter = f),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Urutan default: item mendesak di atas, lalu tenggat terdekat, lalu yang
/// tanpa tenggat (dengan nama sebagai pemecah seri agar stabil).
int _compareDefault(Item a, Item b) {
  if (a.isUrgent != b.isUrgent) return a.isUrgent ? -1 : 1;
  final ad = a.dueDate;
  final bd = b.dueDate;
  if (ad != null && bd != null) {
    final c = ad.compareTo(bd);
    if (c != 0) return c;
  } else if (ad != null) {
    return -1;
  } else if (bd != null) {
    return 1;
  }
  return a.name.toLowerCase().compareTo(b.name.toLowerCase());
}

String _emptyMessage(AppLocalizations l10n, _TaskFilter filter) {
  switch (filter) {
    case _TaskFilter.all:
      return l10n.tasksEmptyAll;
    case _TaskFilter.urgent:
      return l10n.tasksEmptyUrgent;
    case _TaskFilter.dueSoon:
      return l10n.tasksEmptyDueSoon;
    case _TaskFilter.unpaid:
      return l10n.tasksEmptyUnpaid;
  }
}

/// Warna priority strip: mendesak (2) merah, normal (1) kuning, sisanya kosong.
Color _stripColor(int priority) {
  switch (priority) {
    case 2:
      return AppColors.error;
    case 1:
      return AppColors.warning;
    default:
      return Colors.transparent;
  }
}

/// Header total nominal untuk filter "Belum Bayar".
class _TotalHeader extends StatelessWidget {
  const _TotalHeader({required this.items});

  final List<Item> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final total = items.fold<int>(0, (sum, i) => sum + (i.cost ?? 0));
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            l10n.totalUnpaid,
            style: theme.textTheme.labelLarge
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          Text(
            formatRupiah(total),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Satu kartu tugas: priority strip, nama + grup + tenggat, nominal, checkbox.
class _TaskCard extends ConsumerWidget {
  const _TaskCard({required this.item, required this.groupName});

  final Item item;
  final String groupName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final days = item.daysUntilDue;
    // Tenggat dekat (<= 3 hari) atau terlewat ditandai merah.
    final dueColor = (days != null && days <= 3)
        ? theme.colorScheme.error
        : theme.colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            SlidePageRoute(
              page: GroupDetailScreen(groupId: item.groupId),
            ),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Priority strip 4px setinggi kartu.
                Container(width: 4, color: _stripColor(item.priority)),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Row(
                      children: [
                        Checkbox(
                          value: item.isPaid,
                          onChanged: (v) =>
                              _markPaid(context, ref, v ?? false),
                        ),
                        Expanded(
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(vertical: 10),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  groupName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                if (item.dueDate != null) ...[
                                  const SizedBox(height: 4),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.event,
                                          size: 14, color: dueColor),
                                      const SizedBox(width: 4),
                                      Text(
                                        DateFormat.yMMMd(locale)
                                            .format(item.dueDate!),
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(color: dueColor),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          formatRupiah(item.cost),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Tandai lunas dari daftar tugas; tampilkan snackbar dengan opsi urungkan.
  void _markPaid(BuildContext context, WidgetRef ref, bool paid) {
    HapticFeedback.lightImpact();
    final l10n = AppLocalizations.of(context)!;
    final notifier = ref.read(itemControllerProvider.notifier);
    notifier.setPaid(item.id, paid);
    if (paid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.itemMarkedPaid(item.name)),
          action: SnackBarAction(
            label: l10n.undo.toUpperCase(),
            onPressed: () => notifier.setPaid(item.id, false),
          ),
        ),
      );
    }
  }
}

/// Tampilan kosong (pesan menyesuaikan filter aktif).
class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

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
            Icon(Icons.task_alt_outlined, size: 64, color: color),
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

// Format tanggal mengikuti locale aktif lewat DateFormat (paket intl).
