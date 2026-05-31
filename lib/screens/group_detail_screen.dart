import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../controllers/item_controller.dart';
import '../models/group_totals.dart';
import '../models/item.dart';
import '../providers/group_providers.dart';
import '../providers/item_providers.dart';
import '../services/photo_service.dart';
import '../utils/currency.dart';
import '../utils/excel_export.dart';
import '../utils/group_export.dart';
import 'group_form_screen.dart';
import 'item_form_screen.dart';

/// Layar 2: detail satu grup — summary bar + daftar item.
class GroupDetailScreen extends ConsumerWidget {
  const GroupDetailScreen({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final group = ref.watch(groupByIdProvider(groupId));

    if (group == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Grup tidak ditemukan.')),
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
            tooltip: 'Export grup',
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
                      text: 'Export ${group.title}',
                    ),
                  );
                } catch (e) {
                  messenger.showSnackBar(
                    SnackBar(content: Text('Gagal export Excel: $e')),
                  );
                }
              }
            },
            itemBuilder: (context) => const <PopupMenuEntry<String>>[
              PopupMenuItem(
                value: 'text',
                child: ListTile(
                  leading: Icon(Icons.text_snippet_outlined),
                  title: Text('Export teks'),
                ),
              ),
              PopupMenuItem(
                value: 'excel',
                child: ListTile(
                  leading: Icon(Icons.table_chart_outlined),
                  title: Text('Export Excel'),
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit grup',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => GroupFormScreen(group: group),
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
              loading: () =>
              const Center(child: CircularProgressIndicator()),
              error: (error, _) =>
                  Center(child: Text('Gagal memuat: $error')),
              data: (items) {
                if (items.isEmpty) {
                  return _EmptyItems();
                }
                return ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),

                  itemBuilder: (context, index) =>
                      _ItemTile(item: items[index]),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ItemFormScreen(groupId: groupId),
          ),
        ),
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
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Row(
        children: [
          _SummaryCell(label: 'Belum bayar', value: totals.unpaid),
          _SummaryCell(label: 'Sudah bayar', value: totals.paid),
          _SummaryCell(label: 'Total', value: totals.total, emphasize: true),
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
          Text(label, style: theme.textTheme.labelMedium),
          const SizedBox(height: 4),
          Text(
            formatRupiah(value),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight:
              emphasize ? FontWeight.bold : FontWeight.w500,
              color: emphasize ? theme.colorScheme.primary : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// Warna dot prioritas di kiri nama item, atau null jika tak perlu dot.
/// Merah untuk item mendesak ([Item.isUrgent], termasuk tenggat <= 3 hari yang
/// belum lunas); kuning untuk prioritas normal; null untuk tidak mendesak.
Color? _priorityDotColor(Item item) {
  if (item.isUrgent) return Colors.red;
  if (item.priority == 1) return Colors.amber;
  return null;
}

class _ItemTile extends ConsumerWidget {
  const _ItemTile({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(itemControllerProvider.notifier);
    final paidStyle = item.isPaid
        ? TextStyle(
      decoration: TextDecoration.lineThrough,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    )
        : null;

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        final messenger = ScaffoldMessenger.of(context);
        await controller.delete(item.id);
        final snackBar = messenger.showSnackBar(
          SnackBar(
            content: Text('"${item.name}" dihapus'),
            action: SnackBarAction(
              label: 'Urungkan',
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
      child: ListTile(
        leading: Checkbox(
          value: item.isPaid,
          onChanged: (value) =>
              controller.setPaid(item.id, value ?? false),
        ),
        title: Row(
          children: [
            if (_priorityDotColor(item) case final dotColor?) ...[
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(child: Text(item.name, style: paidStyle)),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (item.photoPath != null) ...[
              Icon(
                Icons.photo_camera_outlined,
                size: 18,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
            ],
            Text(
              formatRupiah(item.cost),
              style: paidStyle ?? Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                ItemFormScreen(groupId: item.groupId, item: item),
          ),
        ),
      ),
    );
  }
}

class _EmptyItems extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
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
              'Belum ada item.\nTekan + untuk menambah item.',
              textAlign: TextAlign.center,
              style: TextStyle(color: color),
            ),
          ],
        ),
      ),
    );
  }
}