import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/portrait.dart';
import '../../domain/stack.dart';
import '../../state/looks_controller.dart';
import '../../widgets/common.dart';

/// Asks for a name and saves the stack.
Future<void> saveLook(
    BuildContext context, EarStack stack, Portrait portrait) async {
  final looks = context.read<LooksController>();
  final name = await showDialog<String>(
      context: context, builder: (_) => const _NameDialog());
  if (name == null) return;
  final look = looks.save(name, stack, portrait);
  if (context.mounted) showNote(context, 'Saved “${look.name}” to your looks.');
}

class _NameDialog extends StatefulWidget {
  const _NameDialog();

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() => Navigator.of(context).pop(_name.text);

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Name this look'),
        content: TextField(
          controller: _name,
          autofocus: true,
          maxLength: 24,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Look name'),
          onSubmitted: (_) => _save(),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel')),
          FilledButton(onPressed: _save, child: const Text('Save look')),
        ],
      );
}
