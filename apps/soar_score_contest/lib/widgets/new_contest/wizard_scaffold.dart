import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'wizard_dot_stepper.dart';
import 'wizard_step_list.dart';
import 'wizard_step_status.dart';

/// The layout every wizard shares: the step list beside the content on wide
/// windows or the step markers above it on narrow ones, the step's header and
/// banners, its scrolling content, and the footer.
class WizardScaffold extends StatelessWidget {
  const WizardScaffold({
    super.key,
    required this.steps,
    required this.step,
    required this.onSelect,
    required this.wide,
    required this.intro,
    required this.child,
    required this.footer,
    this.banners = const [],
    this.scroll,
    this.pinned,
    this.navigationLocked = false,
    this.headingFocus,
    this.listTitle,
    this.listSubtitle,
    this.listSubtitleIcon,
    this.listNote,
    this.dotCaption,
    this.maxContentWidth = 900,
    this.maxIntroWidth = 640,
    this.contentPadding = const EdgeInsets.fromLTRB(32, 24, 32, 40),
  });

  final List<WizardStepEntry> steps;

  /// The number of the step shown.
  final int step;

  /// Called with the step number when a reachable step is chosen.
  final ValueChanged<int> onSelect;

  /// Whether the step list sits beside the content.
  final bool wide;

  /// What the step is for, under its title.
  final String intro;
  final Widget child;
  final Widget footer;
  final List<Widget> banners;
  final ScrollController? scroll;

  /// Shown above [child], and kept at the top once it has scrolled there.
  final Widget? pinned;

  /// While the wizard writes: the step navigation does not react.
  final bool navigationLocked;

  /// Focuses the step's title, so a screen reader starts there after a move.
  final FocusNode? headingFocus;

  /// The title, file line and note of the step list; those of the New Contest
  /// wizard when not given.
  final String? listTitle;
  final String? listSubtitle;
  final IconData? listSubtitleIcon;
  final String? listNote;

  /// Words under the step markers on narrow windows.
  final String? dotCaption;

  final double maxContentWidth;
  final double maxIntroWidth;
  final EdgeInsets contentPadding;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Scrollbar(controller: scroll, child: _scrolling(context)),
        ),
        footer,
      ],
    );
    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AbsorbPointer(
            absorbing: navigationLocked,
            child: WizardStepList(
              steps: steps,
              onSelect: onSelect,
              title: listTitle,
              subtitle: listSubtitle,
              subtitleIcon: listSubtitleIcon,
              note: listNote,
            ),
          ),
          Expanded(child: content),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AbsorbPointer(
          absorbing: navigationLocked,
          child: WizardDotStepper(
            steps: steps,
            onSelect: onSelect,
            caption: dotCaption,
          ),
        ),
        Expanded(child: content),
      ],
    );
  }

  Widget _scrolling(BuildContext context) {
    final pinned = this.pinned;
    if (pinned == null) {
      return SingleChildScrollView(
        controller: scroll,
        child: _column(contentPadding, [
          ..._header(context),
          const SizedBox(height: 20),
          child,
        ]),
      );
    }
    final sides = EdgeInsets.only(
      left: contentPadding.left,
      right: contentPadding.right,
    );
    return CustomScrollView(
      controller: scroll,
      slivers: [
        SliverToBoxAdapter(
          child: _column(
            sides.copyWith(top: contentPadding.top, bottom: 12),
            _header(context),
          ),
        ),
        PinnedHeaderSliver(
          child: ColoredBox(
            color: Theme.of(context).colorScheme.surface,
            child: _column(sides, [pinned]),
          ),
        ),
        SliverToBoxAdapter(
          child: _column(
            sides.copyWith(top: 20, bottom: contentPadding.bottom),
            [child],
          ),
        ),
      ],
    );
  }

  Widget _column(EdgeInsets padding, List<Widget> children) => Center(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxContentWidth),
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: children,
        ),
      ),
    ),
  );

  List<Widget> _header(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final title = Semantics(
      header: true,
      child: Text(
        steps[step - 1].title,
        key: const ValueKey('wizard-step-title'),
        style: theme.textTheme.headlineMedium,
      ),
    );
    return [
      Text(
        l10n.wizardStepHeader(step, steps.length),
        style: theme.textTheme.labelSmall?.copyWith(
          color: scheme.primary,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.5,
        ),
      ),
      const SizedBox(height: 4),
      if (headingFocus == null)
        title
      else
        Focus(focusNode: headingFocus, skipTraversal: true, child: title),
      const SizedBox(height: 4),
      ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxIntroWidth),
        child: Text(
          intro,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
      for (final banner in banners) ...[const SizedBox(height: 20), banner],
    ];
  }
}
