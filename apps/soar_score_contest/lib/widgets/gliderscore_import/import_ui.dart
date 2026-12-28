import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../page_states/status_label.dart';

/// How much room the import wizard has. Text size counts as well as width, so
/// large text gets the narrow layout before it runs out of room.
enum ImportLayout {
  /// The step list sits beside the content.
  wide,
  medium,

  /// Rows are stacked.
  narrow;

  static const double wideWidth = 1100;
  static const double narrowWidth = 760;

  static ImportLayout of(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final width = MediaQuery.sizeOf(context).width / scale;
    return width >= wideWidth
        ? wide
        : width < narrowWidth
        ? narrow
        : medium;
  }

  bool get isNarrow => this == narrow;

  /// Tiles in a row.
  int get tileColumns => switch (this) {
    wide => 4,
    medium => 3,
    narrow => 2,
  };

  EdgeInsets get contentPadding => isNarrow
      ? const EdgeInsets.fromLTRB(16, 20, 16, 32)
      : const EdgeInsets.fromLTRB(32, 24, 32, 40);
}

/// Rows and controls a step can move the focus to, by name.
class ImportFocusTargets {
  final Map<Object, FocusNode> _nodes = {};

  FocusNode node(Object id) =>
      _nodes.putIfAbsent(id, () => FocusNode(debugLabel: 'import-$id'));

  /// Scrolls to [id] and focuses it, when it is on screen.
  void show(Object id) {
    final node = _nodes[id];
    final context = node?.context;
    if (node == null || context == null) return;
    node.requestFocus();
    Scrollable.ensureVisible(
      context,
      alignment: 0.4,
      duration: const Duration(milliseconds: 250),
    );
  }

  void dispose() {
    for (final node in _nodes.values) {
      node.dispose();
    }
  }
}

/// The card surface of the import wizard.
class ImportCard extends StatelessWidget {
  const ImportCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 16, 20, 20),
    this.label,
    this.errorEdge = false,
  });

  final Widget child;
  final EdgeInsets padding;

  /// Names the card for screen readers.
  final String? label;

  /// Draws a thick edge in the error colour, beside the words that say so.
  final bool errorEdge;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: label,
    child: Card(
      margin: EdgeInsets.zero,
      elevation: 1,
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: errorEdge
            ? BoxDecoration(
                border: BorderDirectional(
                  start: BorderSide(
                    color: Theme.of(context).colorScheme.error,
                    width: 4,
                  ),
                ),
              )
            : null,
        padding: padding,
        child: child,
      ),
    ),
  );
}

/// The heading above a group of rows: a title with its count, and what the
/// group means.
class ImportGroupHeading extends StatelessWidget {
  const ImportGroupHeading({
    super.key,
    required this.title,
    required this.count,
    required this.hint,
  });

  final String title;
  final int count;
  final String hint;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ImportCountTitle(title: title, count: count),
        const SizedBox(height: 2),
        Text(hint, style: importMuted(context)),
      ],
    ),
  );
}

/// `Title · 4`.
class ImportCountTitle extends StatelessWidget {
  const ImportCountTitle({super.key, required this.title, this.count});

  final String title;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      child: Text.rich(
        TextSpan(
          text: title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
          children: [
            if (count != null)
              TextSpan(
                text: ' · $count',
                style: TextStyle(
                  fontWeight: FontWeight.w400,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The quiet body style of the wizard.
TextStyle? importMuted(BuildContext context) {
  final theme = Theme.of(context);
  return theme.textTheme.bodyMedium?.copyWith(
    color: theme.colorScheme.onSurfaceVariant,
  );
}

/// The small label style above a value.
TextStyle? importLabel(BuildContext context) {
  final theme = Theme.of(context);
  return theme.textTheme.bodySmall?.copyWith(
    fontWeight: FontWeight.w500,
    color: theme.colorScheme.onSurfaceVariant,
  );
}

/// An icon beside wrapping text.
class ImportNote extends StatelessWidget {
  const ImportNote({
    super.key,
    required this.icon,
    required this.text,
    this.title,
    this.iconColor,
    this.style,
    this.iconSize = 18,
  });

  final IconData icon;

  /// A bold start of the line.
  final String? title;
  final String text;
  final Color? iconColor;
  final TextStyle? style;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = this.style ?? theme.textTheme.bodyMedium;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(
            icon,
            size: iconSize,
            color: iconColor ?? theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: title == null
              ? Text(text, style: style)
              : Text.rich(
                  TextSpan(
                    style: style,
                    children: [
                      TextSpan(
                        text: '$title. ',
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      TextSpan(text: text),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

/// A state as an outlined chip with an icon, spoken as `field: label`.
class ImportStatusChip extends StatelessWidget {
  const ImportStatusChip({
    super.key,
    required this.field,
    required this.icon,
    required this.label,
    this.error = false,
    this.errorBorder = false,
  });

  final String field;
  final IconData icon;
  final String label;

  /// Draws the icon in the error colour.
  final bool error;
  final bool errorBorder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return StatusLabel(
      field: field,
      value: label,
      child: Container(
        constraints: const BoxConstraints(minHeight: 28),
        padding: const EdgeInsets.fromLTRB(6, 2, 10, 2),
        decoration: BoxDecoration(
          border: Border.all(
            color: errorBorder ? scheme.error : scheme.outlineVariant,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: error ? scheme.error : scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One number of a review or summary.
class ImportTile {
  const ImportTile(
    this.icon,
    this.label,
    this.value, {
    this.hint,
    this.error = false,
    this.id,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? hint;

  /// Draws the tile as a problem.
  final bool error;

  /// Names the tile in tests.
  final String? id;
}

/// [tiles] in rows of [columns], as high as the highest of each row.
class ImportTileGrid extends StatelessWidget {
  const ImportTileGrid({
    super.key,
    required this.tiles,
    required this.columns,
    this.large = true,
  });

  final List<ImportTile> tiles;
  final int columns;

  /// Whether the numbers are drawn in the review's larger size.
  final bool large;

  @override
  Widget build(BuildContext context) => ImportGrid(
    columns: columns,
    children: [for (final tile in tiles) _tile(context, tile)],
  );

  Widget _tile(BuildContext context, ImportTile tile) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      container: true,
      label: '${tile.label}: ${tile.value}',
      excludeSemantics: true,
      child: Card(
        key: tile.id == null ? null : ValueKey('import-tile-${tile.id}'),
        margin: EdgeInsets.zero,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: tile.error
              ? BorderSide(color: scheme.error, width: 2)
              : BorderSide.none,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    tile.icon,
                    size: 16,
                    color: tile.error ? scheme.error : scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(tile.label, style: importLabel(context)),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                tile.value,
                style:
                    (large
                            ? theme.textTheme.headlineMedium
                            : theme.textTheme.headlineSmall)
                        ?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
              ),
              if (tile.hint != null)
                Text(
                  tile.hint!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// [children] in equal columns; each row is as high as its highest child.
class ImportGrid extends StatelessWidget {
  const ImportGrid({
    super.key,
    required this.columns,
    required this.children,
    this.spacing = 12,
    this.runSpacing = 12,
  });

  final int columns;
  final List<Widget> children;
  final double spacing;
  final double runSpacing;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var row = 0; row < children.length; row += columns) ...[
        if (row > 0) SizedBox(height: runSpacing),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = row; i < row + columns; i++) ...[
                if (i > row) SizedBox(width: spacing),
                Expanded(
                  child: i < children.length
                      ? children[i]
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      ],
    ],
  );
}

/// The centred card of a step with nothing to show.
class ImportEmptyCard extends StatelessWidget {
  const ImportEmptyCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.action,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ImportCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Column(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: scheme.surfaceContainer,
            foregroundColor: scheme.onSurfaceVariant,
            child: Icon(icon, size: 28),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Text(
              body,
              style: importMuted(context),
              textAlign: TextAlign.center,
            ),
          ),
          if (action != null) ...[const SizedBox(height: 12), action!],
        ],
      ),
    );
  }
}

/// A list of plain items with bullets.
class ImportBullets extends StatelessWidget {
  const ImportBullets({super.key, required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final item in items)
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 14, top: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ExcludeSemantics(child: Text('•')),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

/// A quiet filled box for an explanation.
class ImportHintBox extends StatelessWidget {
  const ImportHintBox({super.key, required this.icon, required this.child});

  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: scheme.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// The card both wizards show while they write.
class ImportProgressCard extends StatelessWidget {
  const ImportProgressCard({
    super.key,
    required this.title,
    required this.note,
    this.children = const [],
  });

  final String title;
  final String note;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ImportCard(
    key: const ValueKey('import-progress'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(note, style: importMuted(context)),
        if (children.isNotEmpty) const SizedBox(height: 12),
        ...children,
      ],
    ),
  );
}

/// The headline of a summary.
class ImportHeadline extends StatelessWidget {
  const ImportHeadline({
    super.key,
    required this.title,
    required this.body,
    this.error = false,
  });

  final String title;
  final String body;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = error ? scheme.onErrorContainer : scheme.onSecondaryContainer;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        key: const ValueKey('import-headline'),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: error ? scheme.errorContainer : scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              error ? Icons.error : Icons.check_circle,
              size: 28,
              color: color,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 18,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    body,
                    style: theme.textTheme.bodyMedium?.copyWith(color: color),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A named group of tiles in a summary.
class ImportTileGroup extends StatelessWidget {
  const ImportTileGroup({
    super.key,
    required this.title,
    required this.tiles,
    required this.columns,
  });

  final String title;
  final List<ImportTile> tiles;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 8),
        ImportTileGrid(tiles: tiles, columns: columns, large: false),
      ],
    );
  }
}

/// Says that an import with no participant or contest to write still saves who
/// the GliderScore pilots are.
class ImportLinksOnlyNote extends StatelessWidget {
  const ImportLinksOnlyNote({super.key});

  @override
  Widget build(BuildContext context) => ImportHintBox(
    key: const ValueKey('import-links-only'),
    icon: Icons.link,
    child: Text(AppLocalizations.of(context).importWizardLinksOnly),
  );
}
