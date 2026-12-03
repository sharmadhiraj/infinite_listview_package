import "package:flutter/material.dart";

/// Full screen spinner shown while the first page loads.
class DefaultLoading extends StatelessWidget {
  const DefaultLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

/// Small spinner shown below the items while the next page loads.
class DefaultPageLoading extends StatelessWidget {
  const DefaultPageLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

/// Message shown when the first page has no items.
class DefaultEmpty extends StatelessWidget {
  const DefaultEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text("Nothing to show yet."));
  }
}

/// Message with a retry button, used for both full screen and inline errors.
class DefaultError extends StatelessWidget {
  const DefaultError({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            Semantics(
              button: true,
              label: "Retry",
              excludeSemantics: true,
              child: TextButton(onPressed: onRetry, child: const Text("Retry")),
            ),
          ],
        ),
      ),
    );
  }
}
