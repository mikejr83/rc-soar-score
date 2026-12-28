import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../api_client_provider.dart';
import 'contest_scope.dart';
import 'sync/reload_on_sync.dart';

/// Loads the selected contest through the app's API client and hands it to
/// [builder], so the shell header, status panel and window title share one
/// load.
///
/// The contest is `null` when none is selected ([contestId] is `null`),
/// while loading, when no client is available, or when the contest cannot
/// be loaded; the routed page reports those errors. A [ContestScope] below
/// this widget lets a page ask for a reload.
///
/// Pages change the contest without saying so (a matrix draw moves it to
/// Ready), and so does a sync, so the contest is also loaded again when
/// [location] changes within the same contest and after a sync. Those reloads
/// are quiet: a failed one keeps the contest already on screen.
class ContestNameLoader extends StatefulWidget {
  const ContestNameLoader({
    super.key,
    required this.contestId,
    this.location,
    required this.builder,
  });

  final String? contestId;

  /// The path of the page on show.
  final String? location;
  final Widget Function(BuildContext context, Contest? contest) builder;

  @override
  State<ContestNameLoader> createState() => _ContestNameLoaderState();
}

class _ContestNameLoaderState extends State<ContestNameLoader> {
  Future<Contest>? _contest;
  bool _loaded = false;
  // Counts the loads started, so a slow quiet reload cannot replace a newer
  // answer.
  int _generation = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      _contest = _load();
    }
  }

  @override
  void didUpdateWidget(ContestNameLoader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.contestId != widget.contestId) {
      _contest = _load();
    } else if (oldWidget.location != widget.location) {
      _reloadQuietly();
    }
  }

  Future<void> _reloadQuietly() async {
    final contestId = widget.contestId;
    final client = apiClientOf(context);
    if (contestId == null || client == null) {
      return;
    }
    final generation = ++_generation;
    final Contest contest;
    try {
      contest = await client.contest(Id.parse(contestId));
    } on Object {
      return;
    }
    if (mounted && generation == _generation) {
      setState(() {
        _contest = Future.value(contest);
      });
    }
  }

  Future<bool> _reload() async {
    final contest = _load();
    setState(() {
      _contest = contest;
    });
    if (contest == null) {
      return false;
    }
    try {
      await contest;
      return true;
    } on Object {
      return false;
    }
  }

  Future<Contest>? _load() {
    _generation++;
    final contestId = widget.contestId;
    final client = apiClientOf(context);
    if (contestId == null || client == null) {
      return null;
    }
    final Id id;
    try {
      id = Id.parse(contestId);
    } on ArgumentError {
      return null;
    }
    final contest = client.contest(id);
    // The builder subscribes on the next frame; a failure that arrives
    // sooner would otherwise be reported as unhandled.
    contest.ignore();
    return contest;
  }

  @override
  // Every scope, so the tree keeps its shape in and out of a contest.
  Widget build(BuildContext context) => ReloadOnSync.contests(
    onSynced: _reloadQuietly,
    child: FutureBuilder<Contest>(
      future: _contest,
      builder: (context, snapshot) {
        final contest = widget.contestId == null ? null : snapshot.data;
        return ContestScope(
          contest: contest,
          error: widget.contestId == null ? null : snapshot.error,
          reload: _reload,
          child: Builder(
            builder: (context) => widget.builder(context, contest),
          ),
        );
      },
    ),
  );
}
