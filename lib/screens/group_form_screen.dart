import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/group_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/group.dart';
import '../widgets/primary_button.dart';

/// Pilihan warna label grup. Disimpan sebagai nilai ARGB32 di [Group.color].
const _groupColors = <Color>[
  Colors.red,
  Colors.orange,
  Colors.amber,
  Colors.green,
  Colors.blue,
  Colors.purple,
  Colors.pink,
  Colors.grey,
];

/// Form tambah / edit grup. Jika [group] diisi, layar dalam mode edit.
class GroupFormScreen extends ConsumerStatefulWidget {
  const GroupFormScreen({super.key, this.group});

  final Group? group;

  @override
  ConsumerState<GroupFormScreen> createState() => _GroupFormScreenState();
}

class _GroupFormScreenState extends ConsumerState<GroupFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;

  /// Warna terpilih sebagai nilai ARGB32, atau null jika tanpa warna.
  int? _selectedColor;

  bool get _isEditing => widget.group != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.group?.title ?? '');
    _selectedColor = widget.group?.color;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final title = _titleController.text.trim();
    final notifier = ref.read(groupControllerProvider.notifier);
    if (_isEditing) {
      await notifier.edit(widget.group!.id, title: title, color: _selectedColor);
    } else {
      await notifier.add(title, color: _selectedColor);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editGroup : l10n.newGroup),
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
              controller: _titleController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: l10n.groupNameLabel,
                hintText: l10n.groupNameHint,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.groupNameRequired;
                }
                return null;
              },
              onFieldSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 24),
            Text(l10n.labelColor,
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final color in _groupColors)
                  _ColorDot(
                    color: color,
                    selected: _selectedColor == color.toARGB32(),
                    onTap: () => setState(() {
                      final value = color.toARGB32();
                      // Tap ulang warna yang sama untuk mengosongkan.
                      _selectedColor = _selectedColor == value ? null : value;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            PrimaryButton(label: l10n.save, onPressed: _save),
          ],
        ),
      ),
    );
  }
}

/// Satu lingkaran warna yang bisa ditap pada color picker.
/// Saat [selected], diberi border tebal dan ikon centang.
class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final checkColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
            ? Colors.white
            : Colors.black;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: selected
              ? Border.all(
                  color: Theme.of(context).colorScheme.onSurface,
                  width: 3,
                )
              : null,
        ),
        child: selected ? Icon(Icons.check, size: 20, color: checkColor) : null,
      ),
    );
  }
}
