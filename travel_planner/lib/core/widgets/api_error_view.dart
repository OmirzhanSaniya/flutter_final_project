import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import 'message_view.dart';

// R6 + R21: one shared error view for every list. Exhaustive switch on
// the sealed ApiException — no default. A new subclass (pool task 2:
// 429) does not compile until it has an arm here.
class ApiErrorView extends StatelessWidget {
  const ApiErrorView(this.error, {super.key, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (error) {
      NoConnectionException() => MessageView(
        icon: Icons.wifi_off,
        title: 'No connection',
        detail: 'Check the internet and try again.',
        actionLabel: 'Retry',
        onAction: onRetry,
      ),
      ServerException(:final status) => MessageView(
        icon: Icons.dns,
        title: 'Server error ($status)',
        detail: 'The server is having trouble. Try again later.',
        actionLabel: 'Retry',
        onAction: onRetry,
      ),
      // F3: ApiClient has already signed out; the login screen is next.
      UnauthorizedException() => const MessageView(
        icon: Icons.lock,
        title: 'Please sign in again',
      ),
      // F10: 404 = the thing is gone; Retry would not help.
      NotFoundException() => MessageView(
        icon: Icons.search_off,
        title: 'This is gone',
        detail: 'It was removed on the server.',
        actionLabel: 'Go back',
        onAction: () => Navigator.of(context).maybePop(),
      ),
      RequestException(:final status) => MessageView(
        icon: Icons.report_problem,
        title: 'Request failed ($status)',
        actionLabel: 'Retry',
        onAction: onRetry,
      ),
      // A bug report, not a Retry.
      BadResponseException() => const MessageView(
        icon: Icons.error_outline,
        title: 'Something went wrong',
        detail: 'The server sent data we could not read.',
      ),
    };
  }
}
