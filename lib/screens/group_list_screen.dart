import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/group_controller.dart';
import '../models/group.dart';
import '../providers/group_providers.dart';
import '../utils/currency.dart';
import 'group_detail_screen.dart';
import 'group_form_screen.dart';

/// Layar 1: daftar semua grup beserta total belum bayar per grup.
class GroupListScreen extends ConsumerWidget {
  const GroupListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(groupsStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Keperluan')),
      body: groupsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Gagal memuat: $error')),
        data: (groups) {
          if (groups.isEmpty) {
            return const _EmptyState(
              icon: Icons.inbox_outlined,
              message: 'Belum ada grup.\nTekan + untuk membuat grup baru.',
            );
          }
          return ListView.separated(
            itemCount: groups.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) => _GroupTile(group: groups[index]),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const GroupFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _GroupTile extends ConsumerWidget {
  const _GroupTile({required this.group});

  final Group group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totals = ref.watch(groupTotalsProvider(group.id));
    final urgentCount = ref.watch(urgentItemCountProvider(group.id));

    return Dismissible(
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
      child: ListTile(
        leading: _GroupColorDot(colorValue: group.color),
        title: Row(
          children: [
            Expanded(child: Text(group.title)),
            if (urgentCount > 0) ...[
              const SizedBox(width: 8),
              _UrgentBadge(count: urgentCount),
            ],
          ],
        ),
        subtitle: Text('Belum bayar: ${formatRupiah(totals.unpaid)}'),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (value) async {
            final notifier = ref.read(groupControllerProvider.notifier);
            if (value == 'duplicate') {
              final messenger = ScaffoldMessenger.of(context);
              await notifier.duplicate(group.id);
              messenger.showSnackBar(
                const SnackBar(content: Text('Grup diduplikat')),
              );
            } else if (value == 'delete') {
              final confirmed = await _confirmDeleteGroup(context, group.title);
              if (confirmed) await notifier.delete(group.id);
            }
          },
          itemBuilder: (context) => const <PopupMenuEntry<String>>[
            PopupMenuItem(value: 'duplicate', child: Text('Duplikat')),
            PopupMenuItem(value: 'delete', child: Text('Hapus')),
          ],
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => GroupDetailScreen(groupId: group.id),
          ),
        ),
      ),
    );
  }
}

Future<bool> _confirmDeleteGroup(BuildContext context, String title) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Hapus grup?'),
      content: Text(
        'Grup "$title" beserta semua item di dalamnya akan dihapus permanen.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Hapus'),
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
        color: Colors.red,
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

/// Dot warna label grup di kiri baris. Saat grup tanpa warna ([colorValue]
/// null) ditampilkan lingkaran outline netral agar layout tetap rapi.
class _GroupColorDot extends StatelessWidget {
  const _GroupColorDot({required this.colorValue});

  final int? colorValue;

  @override
  Widget build(BuildContext context) {
    final color = colorValue != null ? Color(colorValue!) : null;
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: color ?? Colors.transparent,
        shape: BoxShape.circle,
        border: color == null
            ? Border.all(color: Theme.of(context).colorScheme.outlineVariant)
            : null,
      ),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.red,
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
