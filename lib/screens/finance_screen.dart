import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/group.dart';
import '../providers/group_providers.dart';
import '../providers/item_providers.dart';
import '../providers/summary_providers.dart';
import '../utils/currency.dart';
import 'group_detail_screen.dart';

/// Tab Finance: ringkasan keuangan seluruh grup — total belum/sudah bayar
/// dan progres pelunasan per grup.
class FinanceScreen extends ConsumerWidget {
  const FinanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(groupsStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Keuangan')),
      body: groupsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Gagal memuat: $error')),
        data: (groups) {
          if (groups.isEmpty) return const _EmptyState();
          return ListView(
            padding: const EdgeInsets.only(top: 4, bottom: 16),
            children: [
              const _SummaryCard(),
              const _SectionLabel('Ringkasan per grup'),
              for (final group in groups) _GroupSummaryTile(group: group),
            ],
          );
        },
      ),
    );
  }
}

/// Kartu ringkasan besar: total belum bayar, sudah bayar, dan keseluruhan
/// dari semua grup.
class _SummaryCard extends ConsumerWidget {
  const _SummaryCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final unpaid = ref.watch(totalUnpaidAllGroupsProvider);
    final urgentCount = ref.watch(urgentItemCountAllGroupsProvider);

    // Tidak ada provider khusus untuk total sudah bayar, jadi dijumlahkan dari
    // tiap grup (pola yang sama dipakai totalUnpaidAllGroupsProvider).
    final paid = ref.watch(groupsStreamProvider).maybeWhen(
          data: (groups) {
            var sum = 0;
            for (final group in groups) {
              sum += ref.watch(groupTotalsProvider(group.id)).paid;
            }
            return sum;
          },
          orElse: () => 0,
        );
    final total = unpaid + paid;

    return Card(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _SummaryMetric(
                    label: 'Belum bayar',
                    value: formatRupiah(unpaid),
                    color: theme.colorScheme.primary,
                  ),
                ),
                Expanded(
                  child: _SummaryMetric(
                    label: 'Sudah bayar',
                    value: formatRupiah(paid),
                    color: theme.colorScheme.secondary,
                  ),
                ),
              ],
            ),
            const Divider(height: 28),
            Text(
              'Total keseluruhan',
              style: theme.textTheme.labelMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 2),
            Text(
              formatRupiah(total),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            if (urgentCount > 0) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.warning_amber_rounded,
                      size: 18, color: theme.colorScheme.error),
                  const SizedBox(width: 6),
                  Text(
                    '$urgentCount item mendesak',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.error),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Satu angka ringkasan (label kecil + nilai tebal berwarna).
class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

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
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }
}

/// Baris ringkasan satu grup: nama + warna label, progress pelunasan, dan
/// nominal belum bayar. Tap membuka detail grup.
class _GroupSummaryTile extends ConsumerWidget {
  const _GroupSummaryTile({required this.group});

  final Group group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final totals = ref.watch(groupTotalsProvider(group.id));

    // Progres = item lunas / total item. Hitung dari stream item grup ini.
    final (paidCount, totalCount) =
        ref.watch(itemsStreamProvider(group.id)).maybeWhen(
              data: (items) =>
                  (items.where((i) => i.isPaid).length, items.length),
              orElse: () => (0, 0),
            );
    final progress = totalCount == 0 ? 0.0 : paidCount / totalCount;

    // Warna label grup; fallback ke warna primer tema agar bar tetap terbaca
    // di mode terang maupun gelap.
    final base =
        group.color != null ? Color(group.color!) : theme.colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => GroupDetailScreen(groupId: group.id),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration:
                          BoxDecoration(color: base, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        group.title,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: base.withValues(alpha: 0.15),
                          valueColor: AlwaysStoppedAnimation<Color>(base),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${(progress * 100).round()}%',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$paidCount/$totalCount item lunas',
                      style: theme.textTheme.labelMedium
                          ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    Text(
                      'Belum bayar ${formatRupiah(totals.unpaid)}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Judul kecil pemisah section.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.title);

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

/// Tampilan saat belum ada grup sama sekali.
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.account_balance_wallet_outlined, size: 64, color: color),
            const SizedBox(height: 16),
            Text(
              'Belum ada grup.\nBuat grup untuk melihat ringkasan keuangan.',
              textAlign: TextAlign.center,
              style: TextStyle(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
