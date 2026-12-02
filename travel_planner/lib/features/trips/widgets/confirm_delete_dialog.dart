import 'package:flutter/material.dart';

import '../../../core/widgets/confirm_dialog.dart';

/// R23: delete asks first. true = delete, false / null = keep.
Future<bool> confirmDelete(BuildContext context, String name) =>
    confirmDestructive(
      context,
      title: 'Delete this trip?',
      message: 'The trip to $name will be removed from the server.',
    );
