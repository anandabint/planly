import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../controllers/item_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/group_totals.dart';
import '../models/item.dart';
import '../providers/group_providers.dart';
import '../providers/item_providers.dart';
import '../services/photo_service.dart';
import '../theme/app_colors.dart';
import '../utils/currency.dart';
import '../utils/excel_export.dart';
import '../utils/group_export.dart';
import '../utils/page_transitions.dart';
import '../widgets/skeleton_loader.dart';
import 'group_form_screen.dart';
import 'item_form_screen.dart';

/// Layar 2: detail satu grup — summary bar + daftar item.
class GroupDetailScreen extends ConsumerWidget {
  const GroupDetailScreen({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final group = ref.watch(groupByIdProvider(groupId));

    if (group == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.groupNotFound)),
      );
    }

    final totals = ref.watch(groupTotalsProvider(groupId));
    final itemsAsync = ref.watch(itemsStreamProvider(groupId));

    // Warna grup dipakai sebagai warna AppBar; foreground dihitung dari
    // luminance agar teks/ikon tetap terbaca. Null = warna default tema.
    final groupColor = group.color != null ? Color(group.color!) : null;
    final onGroupColor = groupColor != null
        ? (ThemeData.estimateBrightnessForColor(groupColor) == Brightness.dark
            ? Colors.white
            : Colors.black)
        : null;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: groupColor,
        foregroundColor: onGroupColor,
        title: Text(group.title),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            tooltip: l10n.exportGroupTooltip,
            onSelected: (value) async {
              final messenger = ScaffoldMessenger.of(context);
              final items =
                  ref.read(itemsStreamProvider(groupId)).valueOrNull ?? [];
              if (value == 'text') {
                final text = buildExportText(group, items);
                await SharePlus.instance.share(ShareParams(text: text));
              } else if (value == 'excel') {
                try {
                  final path = await exportGroupToExcel(group, items);
                  await SharePlus.instance.share(
                    ShareParams(
                      files: [XFile(path)],
                      text: l10n.exportShareSubject(group.title),
                    ),
                  );
                } catch (e) {
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(l10n.excelExportFailed(e.toString())),
                    ),
                  );
                }
              }
            },
            itemBuilder: (context) => <PopupMenuEntry<String>>[
              PopupMenuItem(
                value: 'text',
                child: ListTile(
                  leading: const Icon(Icons.text_snippet_outlined),
                  title: Text(l10n.exportText),
                ),
              ),
              PopupMenuItem(
                value: 'excel',
                child: ListTile(
                  leading: const Icon(Icons.table_chart_outlined),
                  title: Text(l10n.exportExcel),
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: l10n.editGroupTooltip,
            onPressed: () => Navigator.push(
              context,
              SlidePageRoute(
                page: GroupFormScreen(group: group),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _SummaryBar(totals: totals),
          const Divider(height: 1),
          Expanded(
            child: itemsAsync.when(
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
              data: (items) {
                if (items.isEmpty) {
                  return _EmptyItems();
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(top: 4, bottom: 16),
                  itemCount: items.length,

                  itemBuilder: (context, index) =>
                      _ItemTile(item: items[index]),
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
            SlidePageRoute(page: ItemFormScreen(groupId: groupId)),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _SummaryBar extends StatelessWidget {
  const _SummaryBar({required this.totals});

  final GroupTotals totals;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Row(
        children: [
          _SummaryCell(label: l10n.unpaid, value: totals.unpaid),
          _SummaryCell(label: l10n.paid, value: totals.paid),
          _SummaryCell(label: l10n.total, value: totals.total, emphasize: true),
        ],
      ),
    );
  }
}

class _SummaryCell extends StatelessWidget {
  const _SummaryCell({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final int value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium
                ?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            formatRupiah(value),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: emphasize ? FontWeight.w800 : FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Warna strip prioritas di kiri kartu item, atau transparan jika tak perlu.
/// Merah untuk item mendesak ([Item.isUrgent], termasuk tenggat <= 3 hari yang
/// belum lunas); kuning untuk prioritas normal; transparan untuk tidak mendesak.
Color _priorityStripColor(Item item) {
  if (item.isUrgent) return AppColors.error;
  if (item.priority == 1) return AppColors.warning;
  return Colors.transparent;
}

class _ItemTile extends ConsumerWidget {
  const _ItemTile({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final controller = ref.read(itemControllerProvider.notifier);
    final paidStyle = item.isPaid
        ? const TextStyle(
            decoration: TextDecoration.lineThrough,
            color: AppColors.textSecondary,
          )
        : null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Dismissible(
        key: ValueKey(item.id),
        direction: DismissDirection.endToStart,
        background: Container(
          decoration: BoxDecoration(
            color: AppColors.error,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: const Icon(Icons.delete, color: Colors.white),
        ),
        confirmDismiss: (_) async {
          HapticFeedback.lightImpact();
          final messenger = ScaffoldMessenger.of(context);
          await controller.delete(item.id);
          final snackBar = messenger.showSnackBar(
            SnackBar(
              content: Text(l10n.itemDeleted(item.name)),
              action: SnackBarAction(
                label: l10n.undo,
                onPressed: () => controller.restore(item),
              ),
            ),
          );
          // Buang file foto hanya jika penghapusan tidak diurungkan, supaya undo
          // tetap mengembalikan item lengkap dengan fotonya.
          final photoPath = item.photoPath;
          if (photoPath != null) {
            snackBar.closed.then((reason) {
              if (reason != SnackBarClosedReason.action) {
                PhotoService.deletePhoto(photoPath);
              }
            });
          }
          return false;
        },
        child: Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: AppColors.border, width: 1),
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                // Strip prioritas 4px di kiri kartu (merah/kuning/transparan).
                Container(width: 4, color: _priorityStripColor(item)),
                Expanded(
                  child: ListTile(
                    leading: Checkbox(
                      value: item.isPaid,
                      onChanged: (value) {
                        HapticFeedback.lightImpact();
                        controller.setPaid(item.id, value ?? false);
                      },
                    ),
                    title: Text(item.name, style: paidStyle),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (item.photoPath != null) ...[
                          const Icon(
                            Icons.photo_camera_outlined,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          formatRupiah(item.cost),
                          style: paidStyle ??
                              Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                    onTap: () => Navigator.push(
                      context,
                      SlidePageRoute(
                        page:
                            ItemFormScreen(groupId: item.groupId, item: item),
                      ),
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
}

class _EmptyItems extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.checklist_outlined, size: 64, color: color),
            const SizedBox(height: 16),
            Text(
              l10n.itemsEmpty,
              textAlign: TextAlign.center,
              style: TextStyle(color: color),
            ),
          ],
        ),
      ),
    );
  }
}