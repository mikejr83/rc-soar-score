import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import 'focus_step.dart';

/// The two penalties as two bordered cards, so the difference reads without
/// a tooltip: this flight and dropped, or the contest total and never dropped.
class ScorePenaltyCards extends StatelessWidget {
  const ScorePenaltyCards({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.errorText,
    required this.onChanged,
    required this.onSubmitted,
    required this.fieldKey,
    required this.cumulativeController,
    required this.cumulativeFocusNode,
    required this.cumulativeOnChanged,
    this.cumulativeErrorText,
    this.focusOrder = false,
    this.showFlight = true,
    this.guidance,
  });

  /// Whether a flight can have a penalty of its own. Without one only the
  /// cumulative penalty shows.
  final bool showFlight;

  /// A reference list of penalties under the cumulative one.
  final Widget? guidance;

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final String? errorText;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;
  final Key fieldKey;

  final TextEditingController cumulativeController;
  final FocusNode cumulativeFocusNode;
  final ValueChanged<String> cumulativeOnChanged;
  final String? cumulativeErrorText;

  final bool focusOrder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final words = AppLocalizations.of(context);
    Widget card({required Widget child}) => Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: child,
    );
    Widget title(IconData icon, String text) => Row(
      children: [
        Icon(icon, size: 18, color: scheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelLarge?.copyWith(fontSize: 14),
          ),
        ),
      ],
    );
    // The design's "pts" sits inside the field even while it is empty, which
    // `suffixText` does not do.
    final ptsSuffix = Padding(
      padding: const EdgeInsets.only(right: 10, left: 4),
      child: Text(
        'pts',
        style: TextStyle(fontSize: 14, color: scheme.onSurfaceVariant),
      ),
    );
    final helpStyle = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 13,
      height: 18 / 13,
      color: scheme.onSurface,
    );
    final helpBold = helpStyle?.copyWith(fontWeight: FontWeight.bold);
    OutlineInputBorder border([Color? color, double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: color ?? scheme.outline, width: width),
        );
    return LayoutBuilder(
      builder: (context, box) {
        final two = box.maxWidth >= 520;
        final flight = card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              title(Icons.remove, words.scoreFlightPenaltyTitle),
              const SizedBox(height: 6),
              SizedBox(
                width: 160,
                child: FocusStep(
                  order: 8,
                  badge: focusOrder ? '8↵' : null,
                  enterPath: true,
                  child: TextField(
                    key: fieldKey,
                    controller: controller,
                    focusNode: focusNode,
                    enabled: enabled,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: onChanged,
                    onSubmitted: (_) => onSubmitted(),
                    style: const TextStyle(fontSize: 18),
                    decoration: InputDecoration(
                      hintText: '0',
                      suffixIcon: ptsSuffix,
                      suffixIconConstraints: const BoxConstraints(),
                      errorText: errorText,
                      border: border(),
                      enabledBorder: border(),
                      focusedBorder: border(scheme.primary, 3),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: words.scorePenaltyFlightHelp1),
                    TextSpan(
                      text: words.scorePenaltyFlightThisFlight,
                      style: helpBold,
                    ),
                    TextSpan(text: words.scorePenaltyFlightHelp2),
                    TextSpan(
                      text: words.scorePenaltyFlightDropped,
                      style: helpBold,
                    ),
                    TextSpan(text: words.scorePenaltyFlightHelp3),
                  ],
                ),
                style: helpStyle,
              ),
            ],
          ),
        );
        // The three states of the field: empty = never applied, a number > 0
        // = applied, 0 = applied earlier and removed.
        final cumText = cumulativeController.text.trim();
        final cum = int.tryParse(cumText);
        String cumState;
        IconData cumStateIcon;
        var cumStateColor = scheme.onSurface;
        if (cumText.isEmpty) {
          cumState = words.scorePenaltyCumulativeNone;
          cumStateIcon = Icons.do_not_disturb_on;
        } else if (cum == null || cum < 0) {
          cumState = words.scorePenaltyCumulativeInvalid;
          cumStateIcon = Icons.error_outline;
          cumStateColor = scheme.error;
        } else if (cum == 0) {
          cumState = words.scorePenaltyCumulativeRemoved;
          cumStateIcon = Icons.remove_circle_outline;
        } else {
          cumState = words.scorePenaltyCumulativeApplied('−$cum');
          cumStateIcon = Icons.push_pin;
        }
        final cumulative = card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              title(Icons.push_pin, words.scoreCumulativePenaltyTitle),
              const SizedBox(height: 6),
              SizedBox(
                width: 160,
                child: FocusStep(
                  order: 9,
                  badge: focusOrder ? '9' : null,
                  child: TextField(
                    key: const ValueKey('cumulative-penalty'),
                    controller: cumulativeController,
                    focusNode: cumulativeFocusNode,
                    enabled: enabled,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: cumulativeOnChanged,
                    style: const TextStyle(fontSize: 18),
                    decoration: InputDecoration(
                      hintText: words.scorePenaltyNone,
                      suffixIcon: ptsSuffix,
                      suffixIconConstraints: const BoxConstraints(),
                      errorText: cumulativeErrorText,
                      border: border(),
                      enabledBorder: border(),
                      focusedBorder: border(scheme.primary, 3),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(cumStateIcon, size: 16, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      cumState,
                      style: helpStyle?.copyWith(color: cumStateColor),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (!showFlight)
                Text(words.scorePenaltyCumulativeOnly, style: helpStyle)
              else
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: words.scorePenaltyCumulativeHelp1),
                      TextSpan(
                        text: words.scorePenaltyCumulativeContestTotal,
                        style: helpBold,
                      ),
                      TextSpan(text: words.scorePenaltyCumulativeHelp2),
                      TextSpan(
                        text: words.scorePenaltyCumulativeNeverDropped,
                        style: helpBold,
                      ),
                      TextSpan(text: words.scorePenaltyCumulativeHelp3),
                    ],
                  ),
                  style: helpStyle,
                ),
              ?guidance,
            ],
          ),
        );
        if (!showFlight) return cumulative;
        return two
            ? IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: flight),
                    const SizedBox(width: 12),
                    Expanded(child: cumulative),
                  ],
                ),
              )
            : Column(
                children: [flight, const SizedBox(height: 12), cumulative],
              );
      },
    );
  }
}
