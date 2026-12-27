import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/task/task.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sub/flutter_sub.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this)
    ..addListener(_rebuildForTab);

  void _rebuildForTab() {
    if (!_tabs.indexIsChanging) {
      // the bar animates between tabs; only the settled index decides
      // which app bar actions make sense
      setState(() {});
    }
  }

  @override
  void dispose() {
    _tabs.removeListener(_rebuildForTab);
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TasksController controller = context.read<TasksController>();
    final AppLocalizations l10n = AppLocalizations.of(context);
    return TasksListProvider(
      child: Consumer<TasksListController>(
        builder: (context, listController, _) {
          final List<Task> items = listController.items ?? const [];
          final bool hasActive = items.any((task) => task.status.isActive);
          final bool hasLocal = items.any(
            (task) => task.status == TaskStatus.completed,
          );
          return _SuppressBubbleWhileMounted(
            controller: controller,
            child: SelectionLayout<Task>(
              items: items,
              keyOf: (task) => task.id,
              child: AdaptiveScaffold(
                appBar: SelectionAppBar<Task>(
                  titleBuilder: (context, layoutData) => Text(
                    AppLocalizations.of(
                      context,
                    ).taskSelectionCount(layoutData.selections.length),
                  ),
                  actionBuilder: (context, layoutData) =>
                      taskBulkActions(context, controller, layoutData),
                  child: DefaultAppBar(
                    title: Text(l10n.navTasks),
                    actions: [
                      if (_tabs.index == 0 && hasActive)
                        IconButton(
                          tooltip: AppLocalizations.of(context).taskCancelAll,
                          icon: const Icon(Icons.block),
                          onPressed: controller.cancelAll,
                        ),
                      if (_tabs.index == 1 && hasLocal)
                        IconButton(
                          tooltip: l10n.taskClearLocal,
                          icon: const Icon(Icons.delete_sweep),
                          onPressed: controller.clearLocalCache,
                        ),
                    ],
                  ),
                ),
                drawer: const RouterDrawer(),
                body: Column(
                  children: [
                    Material(
                      color: Theme.of(context).colorScheme.surface,
                      child: TabBar(
                        controller: _tabs,
                        labelColor: Theme.of(context).iconTheme.color,
                        indicatorColor: Theme.of(context).iconTheme.color,
                        tabs: [
                          Tab(text: l10n.taskTabDownloading),
                          Tab(text: l10n.taskTabLocal),
                        ],
                      ),
                    ),
                    Expanded(
                      child: TabBarView(
                        controller: _tabs,
                        children: const [
                          CustomScrollView(
                            primary: true,
                            slivers: [SliverTasksList()],
                          ),
                          CustomScrollView(
                            primary: false,
                            slivers: [SliverLocalCacheList()],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SuppressBubbleWhileMounted extends StatelessWidget {
  const _SuppressBubbleWhileMounted({
    required this.controller,
    required this.child,
  });

  final TasksController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SubEffect(
      effect: () {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => controller.suppressBubble.value = true,
        );
        return () => WidgetsBinding.instance.addPostFrameCallback(
          (_) => controller.suppressBubble.value = false,
        );
      },
      keys: [controller],
      child: child,
    );
  }
}
