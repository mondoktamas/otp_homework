import 'package:demo/core/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

class LoadingView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

class ErrorView extends StatelessWidget {
  const new({required this.message, required this.onRetry, super.key});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off, size: 48, color: theme.colorScheme.error),
            const SizedBox(height: Spacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: Spacing.md),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class PriceChangeText extends StatelessWidget {
  const new({required this.percent, this.style, super.key});

  final double percent;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final color = percent > 0
        ? AppColors.up
        : percent < 0
        ? AppColors.down
        : Theme.of(context).colorScheme.onSurfaceVariant;
    return Text(
      '${percent >= 0 ? '+' : ''}${percent.toStringAsFixed(2)}%',
      style: (style ?? const TextStyle()).copyWith(
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
