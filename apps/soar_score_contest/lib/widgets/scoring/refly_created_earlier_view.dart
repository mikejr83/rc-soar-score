import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../page_states/page_states.dart';

/// What a re-flight page shows once an earlier try turns out to have created
/// the group. It offers to open that group only when it has been read, and to
/// read it again until then.
class ReFlightCreatedEarlierView extends StatefulWidget {
  const ReFlightCreatedEarlierView({
    super.key,
    required this.stored,
    required this.find,
    required this.onOpen,
    required this.keyPrefix,
  });

  /// The stored re-flight, or null when it could not be read yet.
  final ReFlight? stored;

  /// Reads it again.
  final Future<ReFlight?> Function() find;

  final ValueChanged<ReFlight> onOpen;

  /// Starts the keys of the actions.
  final String keyPrefix;

  @override
  State<ReFlightCreatedEarlierView> createState() =>
      _ReFlightCreatedEarlierViewState();
}

class _ReFlightCreatedEarlierViewState
    extends State<ReFlightCreatedEarlierView> {
  late ReFlight? _stored = widget.stored;
  bool _finding = false;

  Future<void> _find() async {
    setState(() => _finding = true);
    final found = await widget.find();
    if (!mounted) return;
    setState(() {
      _stored = found;
      _finding = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    if (_finding) return PageStateView.loading(label: words.reFlyLoading);
    final stored = _stored;
    return PageStateView.empty(
      title: words.reFlyEarlierTitle,
      body: stored == null
          ? words.reFlyEarlierUnreadBody
          : words.reFlyEarlierBody,
      primary: stored == null
          ? PageStateAction(
              key: ValueKey('${widget.keyPrefix}-find-created'),
              label: words.reFlyTryAgain,
              onPressed: () => unawaited(_find()),
            )
          : PageStateAction(
              key: ValueKey('${widget.keyPrefix}-open-created'),
              label: words.reFlyEarlierOpen,
              onPressed: () => widget.onOpen(stored),
            ),
    );
  }
}
