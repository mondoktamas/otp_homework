import 'package:demo/app/dependencies.dart';
import 'package:demo/core/routing/routes.dart';
import 'package:demo/features/home/ui/widgets/home_screen.dart';
import 'package:demo/features/instruments/ui/view_models/instrument_detail_view_model.dart';
import 'package:demo/features/instruments/ui/view_models/instruments_view_model.dart';
import 'package:demo/features/instruments/ui/widgets/instrument_detail_screen.dart';
import 'package:demo/features/instruments/ui/widgets/instruments_screen.dart';
import 'package:demo/features/market_chart/ui/view_models/chart_settings_view_model.dart';
import 'package:demo/features/market_chart/ui/widgets/market_chart_screen.dart';
import 'package:demo/features/transactions/ui/view_models/transactions_view_model.dart';
import 'package:demo/features/transactions/ui/widgets/transactions_screen.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:go_router/go_router.dart';

GoRouter buildRouter() => GoRouter(
  restorationScopeId: 'router',
  routes: [
    GoRoute(
      path: Routes.home,
      builder: (context, state) => const HomeScreen(),
      routes: [
        GoRoute(
          path: Routes.instruments.substring(1),
          builder: (context, state) => ViewModelScope<InstrumentsViewModel>(
            create: (context) =>
                InstrumentsViewModel(context.dependencies.instruments),
            child: const InstrumentsScreen(),
          ),
          routes: [
            GoRoute(
              path: ':symbol',
              builder: (context, state) =>
                  ViewModelScope<InstrumentDetailViewModel>(
                    create: (context) => InstrumentDetailViewModel(
                      symbol: state.pathParameters['symbol']!,
                      instruments: context.dependencies.instruments,
                      market: context.dependencies.market,
                    ),
                    child: const InstrumentDetailScreen(),
                  ),
            ),
          ],
        ),
        GoRoute(
          path: Routes.transactions.substring(1),
          builder: (context, state) => ViewModelScope<TransactionsViewModel>(
            create: (context) =>
                TransactionsViewModel(context.dependencies.transactions),
            child: const TransactionsScreen(),
          ),
        ),
        GoRoute(
          path: Routes.chart.substring(1),
          builder: (context, state) => ViewModelScope<ChartSettingsViewModel>(
            restorationId: 'chartSettings',
            create: (_) => ChartSettingsViewModel(),
            child: MarketChartScreen(market: context.dependencies.market),
          ),
        ),
      ],
    ),
  ],
);
