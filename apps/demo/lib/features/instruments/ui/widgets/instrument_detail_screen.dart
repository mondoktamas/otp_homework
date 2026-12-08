import 'package:demo/core/ui/async_states.dart';
import 'package:demo/core/ui/formatters.dart';
import 'package:demo/core/ui/theme.dart';
import 'package:demo/features/instruments/domain/models/instrument.dart';
import 'package:demo/features/instruments/ui/view_models/instrument_detail_view_model.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:material_ui/material_ui.dart';

class InstrumentDetailScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.viewModel<InstrumentDetailViewModel>();
    return Scaffold(
      appBar: AppBar(title: Text(viewModel.symbol)),
      body: ViewModelBuilder<InstrumentDetailViewModel>(
        builder: (context, viewModel) => switch (viewModel.state) {
          InstrumentDetailLoading() => const LoadingView(),
          InstrumentDetailFailed(:final error) => ErrorView(
            message: '$error',
            onRetry: viewModel.retry,
          ),
          InstrumentDetailLoaded(:final instrument, :final livePrice) =>
            _Details(instrument: instrument, livePrice: livePrice),
        },
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const new({required this.instrument, required this.livePrice});

  final Instrument instrument;
  final double? livePrice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final price = livePrice;
    return ListView(
      padding: const EdgeInsets.all(Spacing.md),
      children: [
        Text(instrument.name, style: theme.textTheme.headlineSmall),
        const SizedBox(height: Spacing.xs),
        Text(
          instrument.type.name.toUpperCase(),
          style: theme.textTheme.labelMedium,
        ),
        const SizedBox(height: Spacing.lg),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(Spacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Live price', style: theme.textTheme.labelMedium),
                      Text(
                        price == null
                            ? '—'
                            : '${Formatters.price(price)} '
                                  '${instrument.currency}',
                        key: const Key('detail.livePrice'),
                        style: theme.textTheme.headlineMedium,
                      ),
                    ],
                  ),
                ),
                if (price != null)
                  PriceChangeText(
                    percent:
                        (price - instrument.referencePrice) /
                        instrument.referencePrice *
                        100,
                    style: theme.textTheme.titleMedium,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Spacing.md),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Reference price'),
          trailing: Text(
            '${Formatters.price(instrument.referencePrice)} '
            '${instrument.currency}',
          ),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Currency'),
          trailing: Text(instrument.currency),
        ),
        const SizedBox(height: Spacing.md),
        Text(instrument.description, style: theme.textTheme.bodyLarge),
      ],
    );
  }
}
