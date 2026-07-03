import 'package:flutter/material.dart';

import 'member_identifier.dart';

/// Result of the editor: the entered name and chosen identifier.
typedef MemberDraft = ({String name, String identifier});

/// A modal bottom sheet for adding or editing a member. It captures a name and
/// a single identifier (a colour swatch or an emoji). Used for both "add" (no
/// [initialName]) and "edit" (pre-filled), keeping one editor for both paths.
///
/// Returns a [MemberDraft] on save, or null if dismissed.
Future<MemberDraft?> showMemberEditor(
  BuildContext context, {
  String? initialName,
  String? initialIdentifier,
}) {
  return showModalBottomSheet<MemberDraft>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _MemberEditorSheet(
      initialName: initialName,
      initialIdentifier: initialIdentifier,
    ),
  );
}

class _MemberEditorSheet extends StatefulWidget {
  const _MemberEditorSheet({this.initialName, this.initialIdentifier});

  final String? initialName;
  final String? initialIdentifier;

  @override
  State<_MemberEditorSheet> createState() => _MemberEditorSheetState();
}

class _MemberEditorSheetState extends State<_MemberEditorSheet> {
  late final TextEditingController _nameController;
  late String _identifier;

  bool get _isEditing => widget.initialName != null;
  bool get _canSave => _nameController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName ?? '');
    _identifier =
        widget.initialIdentifier ?? MemberIdentifier.defaultIdentifier;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_canSave) return;
    Navigator.of(context).pop(
      (name: _nameController.text.trim(), identifier: _identifier),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Padding grows with the keyboard so the fields stay visible.
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              MemberAvatar(
                identifier: _identifier,
                name: _nameController.text,
                radius: 22,
              ),
              const SizedBox(width: 12),
              Text(
                _isEditing ? 'Edit member' : 'Add member',
                style: theme.textTheme.titleLarge,
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Name',
              hintText: 'e.g. Alex',
              border: OutlineInputBorder(),
            ),
            // Rebuild so the avatar initial and Save-enabled state track input.
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 20),
          Text('Colour', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          _ColorPicker(
            selected: _identifier,
            onSelected: (value) => setState(() => _identifier = value),
          ),
          const SizedBox(height: 16),
          Text('or Emoji', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          _EmojiPicker(
            selected: _identifier,
            onSelected: (value) => setState(() => _identifier = value),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _canSave ? _save : null,
              child: Text(_isEditing ? 'Save' : 'Add'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal row of colour swatches; the selected one is ringed.
class _ColorPicker extends StatelessWidget {
  const _ColorPicker({required this.selected, required this.onSelected});

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final swatch in MemberIdentifier.colorSwatches)
          GestureDetector(
            onTap: () => onSelected(swatch),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: MemberIdentifier.colorOf(swatch),
                shape: BoxShape.circle,
                border: swatch == selected
                    ? Border.all(color: theme.colorScheme.onSurface, width: 3)
                    : null,
              ),
            ),
          ),
      ],
    );
  }
}

/// Horizontal wrap of emoji options; the selected one is highlighted.
class _EmojiPicker extends StatelessWidget {
  const _EmojiPicker({required this.selected, required this.onSelected});

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final emoji in MemberIdentifier.emojiOptions)
          GestureDetector(
            onTap: () => onSelected(emoji),
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: emoji == selected
                    ? theme.colorScheme.primaryContainer
                    : theme.colorScheme.surfaceContainerHighest,
                shape: BoxShape.circle,
                border: emoji == selected
                    ? Border.all(color: theme.colorScheme.primary, width: 2)
                    : null,
              ),
              child: Text(emoji, style: const TextStyle(fontSize: 20)),
            ),
          ),
      ],
    );
  }
}
