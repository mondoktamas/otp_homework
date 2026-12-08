import 'package:demo/core/routing/routes.dart';
import 'package:demo/core/ui/theme.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends StatelessWidget {
  const new({super.key});

  static const List<(String, String, IconData, String)> _demos = [
    (
      'Instruments',
      'Static catalog with loading, loaded and failed states.',
      Icons.list_alt,
      Routes.instruments,
    ),
    (
      'List Of Transactions',
      'Infinite scrolling with droppable paging and pull-to-refresh.',
      Icons.receipt_long,
      Routes.transactions,
    ),
    (
      'Market chart',
      'Up to 1000 ticks per second, coalesced by a NotifyRate.',
      Icons.candlestick_chart,
      Routes.chart,
    ),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Demo')),
    body: ListView.separated(
      padding: const EdgeInsets.all(Spacing.md),
      itemCount: _demos.length,
      separatorBuilder: (_, _) => const SizedBox(height: Spacing.sm),
      itemBuilder: (context, index) {
        final (title, subtitle, icon, route) = _demos[index];
        return Card(
          child: ListTile(
            leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
            title: Text(title),
            subtitle: Text(subtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(route),
          ),
        );
      },
    ),
  );
}
