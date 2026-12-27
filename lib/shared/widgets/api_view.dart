import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/error_text.dart';
import '../bidi.dart';
import '../data/api_data.dart';
import '../l10n.dart';
import 'state_views.dart';

/// Loads [path] and renders it, with loading, retry and pull-to-refresh.
/// [builder] returns the children of a scrolling list.
class ApiView extends ConsumerWidget {
  const ApiView({super.key, required this.path, required this.builder});

  final String path;
  final List<Widget> Function(BuildContext context, Object? data) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(apiGetProvider(path)).when(
          skipLoadingOnRefresh: true,
          loading: () => const LoadingView(),
          error: (e, _) => ErrorView(
            message: errorText(context.l, e),
            onRetry: () => ref.invalidate(apiGetProvider(path)),
          ),
          data: (data) => RefreshIndicator(
            onRefresh: () => ref.refresh(apiGetProvider(path).future),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
              children: builder(context, data),
            ),
          ),
        );
  }
}

/// A list endpoint rendered as one card per row.
class ApiList extends StatelessWidget {
  const ApiList({
    super.key,
    required this.path,
    required this.item,
    this.header = const [],
    this.where,
    this.select,
  });

  final String path;
  final Widget Function(BuildContext context, Json row) item;
  final List<Widget> header;
  final bool Function(Json row)? where;

  /// Picks the list out of a wrapping object, e.g. `d['records']`.
  final Object? Function(Json data)? select;

  @override
  Widget build(BuildContext context) => ApiView(
        path: path,
        builder: (context, data) {
          var rows = asList(select == null ? data : select!(asMap(data)));
          if (where != null) rows = rows.where(where!).toList();
          return [
            ...header,
            if (rows.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 48),
                child: EmptyView(message: context.l.emptyList),
              ),
            for (final row in rows) item(context, row),
          ];
        },
      );
}

/// Title, optional subtitle and trailing widget inside a card.
class RowCard extends StatelessWidget {
  const RowCard({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: icon == null ? null : Icon(icon),
          title: BidiText(title),
          subtitle: (subtitle ?? '').isEmpty ? null : Text(subtitle!),
          trailing: trailing,
          onTap: onTap,
        ),
      );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
        child: BidiText(text, style: Theme.of(context).textTheme.titleMedium),
      );
}

/// Small number tiles, two or three per row.
class StatGrid extends StatelessWidget {
  const StatGrid(this.stats, {super.key});

  final Map<String, Object?> stats;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final columns = box.maxWidth > 520 ? 3 : 2;
          return Wrap(
            children: [
              for (final entry in stats.entries)
                SizedBox(
                  width: box.maxWidth / columns,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          Text('${entry.value ?? 0}',
                              style:
                                  Theme.of(context).textTheme.headlineSmall),
                          Text(entry.key, textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      );
}

/// A screen with an app bar, pushed above the tabs.
Future<T?> openPage<T>(
  BuildContext context,
  String title,
  Widget body, {
  Widget? fab,
}) =>
    Navigator.of(context).push<T>(MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: SafeArea(child: body),
        floatingActionButton: fab,
      ),
    ));

/// A section body with an optional "add" button.
///
/// Its own [ScaffoldMessenger] keeps the results of actions taken here in
/// this page, above its button. Otherwise they show in the shell, over the
/// bottom of the body, and stay there after moving to another section,
/// covering that section's "add" button.
class SectionScaffold extends StatelessWidget {
  const SectionScaffold({super.key, required this.child, this.onAdd});

  final Widget child;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) => ScaffoldMessenger(
        child: Scaffold(
          body: child,
          floatingActionButton: onAdd == null
              ? null
              : FloatingActionButton(
                  tooltip: context.l.add,
                  onPressed: onAdd,
                  child: const Icon(Icons.add),
                ),
        ),
      );
}

/// An inline block of a larger page that loads [path] on its own.
class ApiBlock extends ConsumerWidget {
  const ApiBlock({super.key, required this.path, required this.builder});

  final String path;
  final Widget Function(BuildContext context, Object? data) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(apiGetProvider(path)).when(
            skipLoadingOnRefresh: true,
            loading: () => const Padding(
              padding: EdgeInsets.all(24),
              child: LoadingView(),
            ),
            error: (e, _) => Card(
              child: ListTile(
                title: Text(errorText(context.l, e)),
                trailing: IconButton(
                  tooltip: context.l.retry,
                  icon: const Icon(Icons.refresh),
                  onPressed: () => ref.invalidate(apiGetProvider(path)),
                ),
              ),
            ),
            data: (data) => builder(context, data),
          );
}
