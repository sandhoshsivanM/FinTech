import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../split_providers.dart';

/// Asks for a name and returns the person's account id, or null if cancelled.
Future<String?> showAddPerson(BuildContext context, WidgetRef ref) async {
  final name = await showPersonName(
    context,
    title: 'Add a person',
    action: 'Add',
  );
  if (name == null) return null;
  return ref.read(splitActionsProvider).addPerson(name);
}

/// The name dialog, for adding and renaming. Null when cancelled.
Future<String?> showPersonName(
  BuildContext context, {
  required String title,
  required String action,
  String initial = '',
}) {
  // Otherwise closing the dialog hands focus back to the form's last field, and
  // the keyboard reopens over the people just added.
  FocusManager.instance.primaryFocus?.unfocus();
  return showDialog<String>(
    context: context,
    builder: (_) => _NameDialog(title: title, action: action, initial: initial),
  );
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({
    required this.title,
    required this.action,
    required this.initial,
  });
  final String title;
  final String action;
  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _done() {
    final name = _name.text.trim();
    if (name.isNotEmpty) Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(widget.title),
    content: TextField(
      key: const ValueKey('person-name'),
      controller: _name,
      autofocus: true,
      textCapitalization: TextCapitalization.words,
      decoration: const InputDecoration(labelText: 'Name'),
      onSubmitted: (_) => _done(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _done, child: Text(widget.action)),
    ],
  );
}
