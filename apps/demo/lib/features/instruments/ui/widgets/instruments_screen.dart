import 'package:demo/core/routing/routes.dart';
import 'package:demo/core/ui/async_states.dart';
import 'package:demo/core/ui/formatters.dart';
import 'package:demo/core/ui/theme.dart';
import 'package:demo/features/instruments/domain/models/instrument.dart';
import 'package:demo/features/instruments/ui/view_models/instruments_view_model.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class InstrumentsScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Instruments')),
    body: ViewModelBuilder<InstrumentsViewModel>(
      builder: (context, viewModel) => switch (viewModel.state) {
        InstrumentsLoading() => const LoadingView(),
        InstrumentsFailed(:final error) => ErrorView(
          message: 'Could not load instruments.\n$error',
          onRetry: viewModel.retry,
        ),
        InstrumentsLoaded(:final instruments) => _InstrumentList(
          instruments: instruments,
        ),
      },
    ),
  );
}

class _InstrumentList extends StatelessWidget {
  const new({required this.instruments});

  final List<Instrument> instruments;

  static String _sectionTitle(InstrumentType type) => switch (type) {
    InstrumentType.stock => 'Stocks',
    InstrumentType.currency => 'Currencies',
    InstrumentType.commodity => 'Commodities',
    InstrumentType.marketIndex => 'Indices',
  };

  @override
  Widget build(BuildContext context) {
    if (instruments.isEmpty) {
      return const Center(child: Text('No instruments available.'));
    }
    final rows = <Widget>[];
    for (final type in InstrumentType.values) {
      final group = [
        for (final instrument in instruments)
          if (instrument.type == type) instrument,
      ];
      if (group.isEmpty) {
        continue;
      }
      rows.add(_SectionHeader(title: _sectionTitle(type)));
      for (final instrument in group) {
        rows.add(_InstrumentTile(instrument: instrument));
      }
    }
    return ListView(children: rows);
  }
}

class _SectionHeader extends StatelessWidget {
  const new({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      Spacing.md,
      Spacing.md,
      Spacing.md,
      Spacing.xs,
    ),
    child: Text(
      title,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(color: Theme.of(context).colorScheme.primary),
    ),
  );
}

class _InstrumentTile extends StatelessWidget {
  const new({required this.instrument});

  final Instrument instrument;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(instrument.symbol),
    subtitle: Text(instrument.name),
    trailing: Text(
      '${Formatters.price(instrument.referencePrice)} ${instrument.currency}',
      style: Theme.of(context).textTheme.bodyLarge,
    ),
    onTap: () => context.push(Routes.instrument(instrument.symbol)),
  );
}
