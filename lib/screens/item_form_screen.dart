import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../controllers/item_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/item.dart';
import '../services/photo_service.dart';
import '../theme/app_colors.dart';
import '../widgets/primary_button.dart';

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

  /// Foto yang akan disimpan (path di app directory), null = tanpa foto.
  String? _photoPath;

  /// Foto milik item saat form dibuka; dipakai untuk tahu file mana yang
  /// boleh dibuang (yang lama saat diganti, atau yang baru saat batal).
  String? _initialPhotoPath;

  /// True setelah berhasil disimpan, agar dispose tidak ikut menghapus foto.
  bool _saved = false;

  /// Prioritas: 0 = tidak mendesak, 1 = normal, 2 = mendesak.
  int _priority = 0;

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
    _photoPath = widget.item?.photoPath;
    _initialPhotoPath = widget.item?.photoPath;
    _priority = widget.item?.priority ?? 0;
  }

  @override
  void dispose() {
    // Keluar tanpa menyimpan: buang foto baru yang sudah terlanjur dicopy
    // ke app directory tapi belum jadi milik item mana pun.
    if (!_saved &&
        _photoPath != null &&
        _photoPath != _initialPhotoPath) {
      PhotoService.deletePhoto(_photoPath!);
    }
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
      helpText: AppLocalizations.of(context)!.pickDueDateHelp,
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

  /// Pilih sumber foto (kamera/galeri) lewat bottom sheet.
  Future<void> _showPhotoSourceSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(AppLocalizations.of(context)!.camera),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickPhoto(fromCamera: true);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(AppLocalizations.of(context)!.gallery),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickPhoto(fromCamera: false);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickPhoto({required bool fromCamera}) async {
    final path = fromCamera
        ? await PhotoService.pickFromCamera()
        : await PhotoService.pickFromGallery();
    if (path == null) return; // Dibatalkan pengguna.
    await _setPhoto(path);
  }

  /// Setel foto terpilih ke [newPath] (null untuk menghapus). File baru yang
  /// belum tersimpan dan kini ditinggalkan langsung dibuang agar tak menumpuk.
  Future<void> _setPhoto(String? newPath) async {
    final current = _photoPath;
    if (current != null &&
        current != _initialPhotoPath &&
        current != newPath) {
      await PhotoService.deletePhoto(current);
    }
    if (mounted) setState(() => _photoPath = newPath);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final name = _nameController.text.trim();
    final costText = _costController.text.trim();
    final cost = costText.isEmpty ? null : int.tryParse(costText);
    final hasDue = _dueDate != null;
    final hasPhoto = _photoPath != null;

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
        photoPath: _photoPath,
        clearPhoto: !hasPhoto,
        priority: _priority,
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
        photoPath: _photoPath,
        priority: _priority,
      );
    }
    // Foto lama yang sudah diganti/dihapus dibuang setelah perubahan tersimpan.
    final initial = _initialPhotoPath;
    if (initial != null && initial != _photoPath) {
      await PhotoService.deletePhoto(initial);
    }
    _saved = true;
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editItem : l10n.newItem),
        actions: [
          TextButton(
            onPressed: _save,
            child: Text(l10n.save.toUpperCase()),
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
              decoration: InputDecoration(
                labelText: l10n.itemNameLabel,
                hintText: l10n.itemNameHint,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.itemNameRequired;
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
              decoration: InputDecoration(
                labelText: l10n.costLabel,
                prefixText: 'Rp ',
                helperText: l10n.costHelper,
              ),
              onFieldSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 24),
            _buildPrioritySection(context),
            const SizedBox(height: 24),
            _buildReminderSection(context),
            const SizedBox(height: 24),
            _buildPhotoSection(context),
            const SizedBox(height: 24),
            PrimaryButton(label: l10n.save, onPressed: _save),
          ],
        ),
      ),
    );
  }

  Widget _buildReminderSection(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.reminder, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        // Field tanggal jatuh tempo (opsional).
        InkWell(
          onTap: _pickDueDate,
          borderRadius: BorderRadius.circular(4),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: l10n.dueDateLabel,
              prefixIcon: const Icon(Icons.event),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _dueDate == null
                        ? l10n.notSet
                        : DateFormat.yMMMd(locale).format(_dueDate!),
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
                    tooltip: l10n.clearDateTooltip,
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
            title: l10n.remindH7Title,
            subtitle: l10n.remindH7Subtitle,
            onChanged: (v) => setState(() => _remindH7 = v),
          ),
          _reminderCheckbox(
            value: _remindH3,
            title: l10n.remindH3Title,
            subtitle: l10n.remindH3Subtitle,
            onChanged: (v) => setState(() => _remindH3 = v),
          ),
          _reminderCheckbox(
            value: _remindH1,
            title: l10n.remindH1Title,
            subtitle: l10n.remindH1Subtitle,
            onChanged: (v) => setState(() => _remindH1 = v),
          ),
          _reminderCheckbox(
            value: _remindH0,
            title: l10n.remindH0Title,
            subtitle: l10n.remindH0Subtitle,
            onChanged: (v) => setState(() => _remindH0 = v),
          ),
        ],
      ],
    );
  }

  Widget _buildPrioritySection(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.priority, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            _priorityChip(0, l10n.priorityNone, Colors.grey),
            _priorityChip(1, l10n.priorityNormal, AppColors.warning),
            _priorityChip(2, l10n.priorityUrgent, AppColors.error),
          ],
        ),
      ],
    );
  }

  Widget _priorityChip(int value, String label, Color color) {
    final scheme = Theme.of(context).colorScheme;
    final selected = _priority == value;
    // Pakai warna dari colorScheme agar kontras teks tetap terbaca di tema
    // terang maupun gelap (onSurface gelap di light mode, terang di dark mode).
    return ChoiceChip(
      avatar: CircleAvatar(backgroundColor: color, radius: 6),
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      backgroundColor: scheme.surface,
      selectedColor: color.withValues(alpha: 0.18),
      shape: StadiumBorder(
        side: BorderSide(color: selected ? color : scheme.outlineVariant),
      ),
      labelStyle: TextStyle(
        color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
      ),
      onSelected: (_) => setState(() => _priority = value),
    );
  }

  Widget _buildPhotoSection(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.paymentProofPhoto, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        if (_photoPath == null)
          OutlinedButton.icon(
            onPressed: _showPhotoSourceSheet,
            icon: const Icon(Icons.add_a_photo_outlined),
            label: Text(l10n.addPhoto),
          )
        else
          _buildPhotoPreview(context),
      ],
    );
  }

  Widget _buildPhotoPreview(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            File(_photoPath!),
            width: double.infinity,
            height: 220,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) => Container(
              width: double.infinity,
              height: 220,
              color: scheme.surfaceContainerHighest,
              alignment: Alignment.center,
              child: Icon(
                Icons.broken_image_outlined,
                size: 48,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: Material(
            color: Colors.black54,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              tooltip: AppLocalizations.of(context)!.removePhotoTooltip,
              onPressed: () => _setPhoto(null),
            ),
          ),
        ),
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

}
