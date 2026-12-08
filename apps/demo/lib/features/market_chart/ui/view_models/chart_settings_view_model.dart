import 'package:flutter/foundation.dart';
import 'package:flutter_sml/flutter_sml.dart';

enum ChartNotifyMode {
  immediate('Every change', NotifyRate.everyChange()),
  perFrame('Per frame', PerFrameNotifyRate()),
  throttled(
    'Throttle 100 ms',
    NotifyRate.throttle(Duration(milliseconds: 100)),
  );

  new(this.label, this.rate);

  final String label;
  final NotifyRate rate;
}

@immutable
final class ChartSettings {
  const new({
    this.ticksPerSecond = 100,
    this.mode = ChartNotifyMode.perFrame,
    this.performanceOverlay = false,
  });

  static const List<int> rates = [10, 100, 1000];

  final int ticksPerSecond;
  final ChartNotifyMode mode;
  final bool performanceOverlay;

  ChartSettings copyWith({
    int? ticksPerSecond,
    ChartNotifyMode? mode,
    bool? performanceOverlay,
  }) => ChartSettings(
    ticksPerSecond: ticksPerSecond ?? this.ticksPerSecond,
    mode: mode ?? this.mode,
    performanceOverlay: performanceOverlay ?? this.performanceOverlay,
  );

  @override
  bool operator ==(Object other) =>
      other is ChartSettings &&
      other.ticksPerSecond == ticksPerSecond &&
      other.mode == mode &&
      other.performanceOverlay == performanceOverlay;

  @override
  int get hashCode => Object.hash(ticksPerSecond, mode, performanceOverlay);

  @override
  String toString() =>
      'ChartSettings($ticksPerSecond/s, ${mode.name}, '
      'overlay: $performanceOverlay)';
}

class ChartSettingsViewModel extends ViewModel<ChartSettings>
    with RestorableViewModel<ChartSettings> {
  new() : super(const ChartSettings());

  @override
  Object? encodeState(ChartSettings state) => <String, Object?>{
    'ticksPerSecond': state.ticksPerSecond,
    'mode': state.mode.name,
    'performanceOverlay': state.performanceOverlay,
  };

  @override
  ChartSettings decodeState(Object data) {
    final values = data as Map<Object?, Object?>;
    return ChartSettings(
      ticksPerSecond: values['ticksPerSecond']! as int,
      mode: ChartNotifyMode.values.byName(values['mode']! as String),
      performanceOverlay: values['performanceOverlay'] as bool? ?? false,
    );
  }

  void selectRate(int ticksPerSecond) => update(
    (state) => state.copyWith(ticksPerSecond: ticksPerSecond),
    cause: 'selectRate',
  );

  void selectMode(ChartNotifyMode mode) =>
      update((state) => state.copyWith(mode: mode), cause: 'selectMode');

  void showPerformanceOverlay({required bool show}) => update(
    (state) => state.copyWith(performanceOverlay: show),
    cause: 'showPerformanceOverlay',
  );
}
