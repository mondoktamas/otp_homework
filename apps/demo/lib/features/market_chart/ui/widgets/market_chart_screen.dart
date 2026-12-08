import 'dart:async';

import 'package:demo/core/ui/async_states.dart';
import 'package:demo/core/ui/formatters.dart';
import 'package:demo/core/ui/theme.dart';
import 'package:demo/features/market/domain/repositories/market_repository.dart';
import 'package:demo/features/market_chart/ui/view_models/change_counter.dart';
import 'package:demo/features/market_chart/ui/view_models/chart_settings_view_model.dart';
import 'package:demo/features/market_chart/ui/view_models/market_chart_view_model.dart';
import 'package:demo/features/market_chart/ui/widgets/paint_counter.dart';
import 'package:demo/features/market_chart/ui/widgets/series_chart.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:material_ui/material_ui.dart';

class MarketChartScreen extends StatelessWidget {
  const new({required this.market, super.key});

  static const String _symbol = 'OTP';

  final MarketRepository market;

  @override
  Widget build(BuildContext context) =>
      ViewModelBuilder<ChartSettingsViewModel>(
        builder: (context, settingsViewModel) {
          final settings = settingsViewModel.state;
          return Stack(
            children: [
              Scaffold(
                appBar: AppBar(
                  title: const Text('Market chart'),
                  actions: [
                    PopupMenuButton<void>(
                      key: const Key('chart.menu'),
                      itemBuilder: (context) => [
                        CheckedPopupMenuItem(
                          key: const Key('chart.performanceOverlayItem'),
                          checked: settings.performanceOverlay,
                          onTap: () => settingsViewModel.showPerformanceOverlay(
                            show: !settings.performanceOverlay,
                          ),
                          child: const Text('Performance overlay'),
                        ),
                      ],
                    ),
                  ],
                ),
                body: Column(
                  children: [
                    _Controls(settings: settings, viewModel: settingsViewModel),
                    Expanded(
                      child: ViewModelScope<MarketChartViewModel>(
                        key: ValueKey((settings.ticksPerSecond, settings.mode)),
                        create: (context) => MarketChartViewModel(
                          market: market,
                          symbol: _symbol,
                          ticksPerSecond: settings.ticksPerSecond,
                          changes: ChangeCounter(),
                          notifyRate: settings.mode.rate,
                        ),
                        child: const _LiveChart(),
                      ),
                    ),
                  ],
                ),
              ),
              if (settings.performanceOverlay)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                    child: SafeArea(
                      bottom: false,
                      child: PerformanceOverlay.allEnabled(
                        key: const Key('chart.performanceOverlay'),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      );
}

class _Controls extends StatelessWidget {
  const new({required this.settings, required this.viewModel});

  final ChartSettings settings;
  final ChartSettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.labelMedium;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.sm, Spacing.md, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Feed rate (ticks per second)', style: labelStyle),
          const SizedBox(height: Spacing.xs),
          SegmentedButton<int>(
            key: const Key('chart.rate'),
            segments: [
              for (final rate in ChartSettings.rates)
                ButtonSegment(value: rate, label: Text('$rate')),
            ],
            selected: {settings.ticksPerSecond},
            onSelectionChanged: (selection) =>
                viewModel.selectRate(selection.single),
          ),
          const SizedBox(height: Spacing.sm),
          Text('Notify rate', style: labelStyle),
          const SizedBox(height: Spacing.xs),
          SegmentedButton<ChartNotifyMode>(
            key: const Key('chart.mode'),
            showSelectedIcon: false,
            segments: [
              for (final mode in ChartNotifyMode.values)
                ButtonSegment(value: mode, label: Text(mode.label)),
            ],
            selected: {settings.mode},
            onSelectionChanged: (selection) =>
                viewModel.selectMode(selection.single),
          ),
        ],
      ),
    );
  }
}

class _LiveChart extends StatefulWidget {
  const new();

  @override
  State<_LiveChart> createState() => _LiveChartState();
}

class _LiveChartState extends State<_LiveChart> {
  final PaintCounter _chartPaints = PaintCounter();

  Widget _chart() => ViewModelRepaint<MarketChartViewModel>(
    builder: (context, viewModel, repaint) => SeriesChart(
      series: viewModel.series,
      openPrice: viewModel.state.openPrice,
      repaint: repaint,
      paints: _chartPaints,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ViewModelBuilder<MarketChartViewModel>(
            builder: (context, viewModel) {
              final state = viewModel.state;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    MarketChartScreen._symbol,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(width: Spacing.sm),
                  Expanded(
                    child: Text(
                      Formatters.price(state.lastPrice),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  PriceChangeText(
                    percent: state.changePercent,
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: Spacing.sm),
          Expanded(child: _chart()),
          const SizedBox(height: Spacing.sm),
          _ThroughputPanel(chartPaints: _chartPaints),
        ],
      ),
    );
  }
}

class _ThroughputPanel extends StatefulWidget {
  const new({required this.chartPaints});

  final PaintCounter chartPaints;

  @override
  State<_ThroughputPanel> createState() => _ThroughputPanelState();
}

class _ThroughputPanelState extends State<_ThroughputPanel> {
  late final Timer _timer;
  late final MarketChartViewModel _viewModel = context
      .viewModel<MarketChartViewModel>();
  int _notifications = 0;
  int _lastChanges = 0;
  int _lastNotifications = 0;
  int _lastPaints = 0;
  int _changesPerSecond = 0;
  int _notificationsPerSecond = 0;
  int _paintsPerSecond = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _sample());
  }

  void _sample() {
    final changes = _viewModel.changes.changes;
    final paints = widget.chartPaints.count;
    setState(() {
      _changesPerSecond = changes - _lastChanges;
      _notificationsPerSecond = _notifications - _lastNotifications;
      _paintsPerSecond = paints - _lastPaints;
      _lastChanges = changes;
      _lastNotifications = _notifications;
      _lastPaints = paints;
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ViewModelListener<MarketChartViewModel, int>(
        select: (viewModel) => viewModel.state.ticks,
        listener: (_, _, _) => _notifications++,
        child: _metrics(),
      );

  Widget _metrics() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.md),
        child: Wrap(
          spacing: Spacing.lg,
          runSpacing: Spacing.sm,
          children: [
            _Metric(
              key: const Key('chart.changesPerSecond'),
              label: 'State changes / s',
              value: '$_changesPerSecond',
            ),
            _Metric(
              key: const Key('chart.notificationsPerSecond'),
              label: 'Notifications / s',
              value: '$_notificationsPerSecond',
            ),
            _Metric(
              key: const Key('chart.paintsPerSecond'),
              label: 'Chart repaints / s',
              value: '$_paintsPerSecond',
            ),
            _Metric(label: 'Rate', value: '${_viewModel.notifyRate}'),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const new({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelSmall),
        Text(value, style: theme.textTheme.titleMedium),
      ],
    );
  }
}
