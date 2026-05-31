import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/item_controller.dart';
import '../models/item.dart';

/// Form tambah / edit item. Jika [item] diisi, layar dalam mode edit.
class ItemFormScreen extends ConsumerStatefulWidget {
  const ItemFormScreen({super.key, required this.groupId, this.item});

  final String groupId;
  final Item? item;

  @override
  ConsumerState<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends ConsumerState<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _costController;

  DateTime? _dueDate;
  bool _remindH7 = false;
  bool _remindH3 = false;
  bool _remindH1 = false;
  bool _remindH0 = false;

  bool get _isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item?.name ?? '');
    _costController =
        TextEditingController(text: widget.item?.cost?.toString() ?? '');
    _dueDate = widget.item?.dueDate;
    _remindH7 = widget.item?.remindH7 ?? false;
    _remindH3 = widget.item?.remindH3 ?? false;
    _remindH1 = widget.item?.remindH1 ?? false;
    _remindH0 = widget.item?.remindH0 ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _costController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    // Izinkan tanggal lampau secukupnya supaya item lama tetap bisa dibuka.
    final earliest = DateTime(now.year - 5);
    final firstDate =
        (_dueDate != null && _dueDate!.isBefore(earliest)) ? _dueDate! : earliest;
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: firstDate,
      lastDate: DateTime(now.year + 10),
      helpText: 'Pilih tanggal jatuh tempo',
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  /// Menghapus tanggal sekaligus mematikan semua pengingat agar state
  /// tersimpan tetap konsisten (pengingat tak berarti tanpa tenggat).
  void _clearDueDate() {
    setState(() {
      _dueDate = null;
      _remindH7 = false;
      _remindH3 = false;
      _remindH1 = false;
      _remindH0 = false;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final name = _nameController.text.trim();
    final costText = _costController.text.trim();
    final cost = costText.isEmpty ? null : int.tryParse(costText);
    final hasDue = _dueDate != null;

    final notifier = ref.read(itemControllerProvider.notifier);
    if (_isEditing) {
      await notifier.edit(
        id: widget.item!.id,
        name: name,
        cost: cost,
        clearCost: cost == null,
        dueDate: _dueDate,
        clearDueDate: !hasDue,
        remindH7: hasDue && _remindH7,
        remindH3: hasDue && _remindH3,
        remindH1: hasDue && _remindH1,
        remindH0: hasDue && _remindH0,
      );
    } else {
      await notifier.add(
        groupId: widget.groupId,
        name: name,
        cost: cost,
        dueDate: _dueDate,
        remindH7: hasDue && _remindH7,
        remindH3: hasDue && _remindH3,
        remindH1: hasDue && _remindH1,
        remindH0: hasDue && _remindH0,
      );
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Item' : 'Item Baru'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('SIMPAN'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Nama item',
                hintText: 'mis. Beras 5kg',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama item wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _costController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Biaya (opsional)',
                prefixText: 'Rp ',
                helperText: 'Kosongkan jika biaya belum diketahui',
                border: OutlineInputBorder(),
              ),
              onFieldSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 24),
            _buildReminderSection(context),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReminderSection(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Pengingat', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        // Field tanggal jatuh tempo (opsional).
        InkWell(
          onTap: _pickDueDate,
          borderRadius: BorderRadius.circular(4),
          child: InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Tanggal jatuh tempo (opsional)',
              prefixIcon: Icon(Icons.event),
              border: OutlineInputBorder(),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _dueDate == null ? 'Tidak diatur' : _formatDate(_dueDate!),
                    style: _dueDate == null
                        ? TextStyle(color: theme.hintColor)
                        : null,
                  ),
                ),
                if (_dueDate != null)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    iconSize: 20,
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    tooltip: 'Hapus tanggal',
                    onPressed: _clearDueDate,
                  ),
              ],
            ),
          ),
        ),
        // Checkbox hanya tampil jika tenggat sudah diisi.
        if (_dueDate != null) ...[
          const SizedBox(height: 8),
          _reminderCheckbox(
            value: _remindH7,
            title: 'Ingatkan H-7',
            subtitle: '7 hari sebelum',
            onChanged: (v) => setState(() => _remindH7 = v),
          ),
          _reminderCheckbox(
            value: _remindH3,
            title: 'Ingatkan H-3',
            subtitle: '3 hari sebelum',
            onChanged: (v) => setState(() => _remindH3 = v),
          ),
          _reminderCheckbox(
            value: _remindH1,
            title: 'Ingatkan H-1',
            subtitle: 'Sehari sebelum',
            onChanged: (v) => setState(() => _remindH1 = v),
          ),
          _reminderCheckbox(
            value: _remindH0,
            title: 'Ingatkan hari H',
            subtitle: 'Pada tanggal jatuh tempo',
            onChanged: (v) => setState(() => _remindH0 = v),
          ),
        ],
      ],
    );
  }

  Widget _reminderCheckbox({
    required bool value,
    required String title,
    required String subtitle,
    required ValueChanged<bool> onChanged,
  }) {
    return CheckboxListTile(
      value: value,
      onChanged: (v) => onChanged(v ?? false),
      title: Text(title),
      subtitle: Text(subtitle),
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
      dense: true,
    );
  }

  /// Format tanggal ringkas dalam Bahasa Indonesia tanpa bergantung pada
  /// inisialisasi locale intl (mis. "15 Jun 2026").
  static String _formatDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}
