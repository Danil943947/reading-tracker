import 'package:flutter/material.dart';

import '../api/api_error_message.dart';
import '../api/api_exception.dart';

class AsyncStateView extends StatelessWidget {
  const AsyncStateView({
    super.key,
    required this.onRetry,
    this.error,
    this.loading = false,
  });
  final VoidCallback onRetry;
  final Object? error;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    final problem = error;
    final message = problem is ApiException
        ? apiErrorMessage(problem)
        : 'Something went wrong. Please retry.';
    final gone = problem is NotFoundException;
    final canGoBack = gone && Navigator.of(context).canPop();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              problem is NoConnectionException
                  ? Icons.wifi_off_outlined
                  : Icons.error_outline,
              size: 46,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: canGoBack ? () => Navigator.pop(context) : onRetry,
              icon: Icon(canGoBack ? Icons.arrow_back : Icons.refresh),
              label: Text(canGoBack ? 'Go back' : 'Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
