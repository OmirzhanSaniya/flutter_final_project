import 'package:flutter/material.dart';

/// F7: every destructive action asks first.
/// true = go ahead; false or tapped outside = keep.
Future<bool> confirmDestructive(
  BuildContext context, {
  required String title,
  required String message,
  String confirm = 'Delete',
  String cancel = 'Keep',
}) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirm),
        ),
      ],
    ),
  );
  return yes ?? false;
}
