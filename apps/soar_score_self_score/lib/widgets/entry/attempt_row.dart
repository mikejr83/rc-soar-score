import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_ui/soar_score_ui.dart';

/// How an [AttemptRow] shows its value.
enum AttemptRowState { empty, typing, filled, zero }

/// One attempt: its name and what the time counts for on the left, the field
/// on the right, and an error under both.
///
/// The caption sits beside the field, so the fields keep their places while
/// one is typed in.
class AttemptRow extends StatelessWidget {
  const AttemptRow({
    required this.label,
    required this.semanticsLabel,
    required this.controller,
    required this.focusNode,
    required this.state,
    required this.allowDecimal,
    required this.enabled,
    required this.isLast,
    required this.onChanged,
    required this.onTap,
    required this.onDone,
    this.target,
    this.caption,
    this.captionIcon,
    this.strongCaption = false,
    this.errorText,
    super.key,
  });

  final String label;

  /// Everything the row says, for a screen reader.
  final String semanticsLabel;
  final TextEditingController controller;
  final FocusNode focusNode;
  final AttemptRowState state;
  final bool allowDecimal;
  final bool enabled;
  final bool isLast;
  final ValueChanged<String> onChanged;
  final VoidCallback onTap;

  /// The keyboard's own next or done key.
  final VoidCallback onDone;

  /// The attempt's own target, where each has one.
  final String? target;
  final String? caption;
  final IconData? captionIcon;
  final bool strongCaption;
  final String? errorText;

  static const _height = 56.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final small = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 14,
      height: 1.25,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final captionColor = strongCaption
        ? scheme.onSurface
        : scheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _height),
          child: Row(
            children: [
              Expanded(
                // The field says all of this itself.
                child: ExcludeSemantics(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: enabled ? focusNode.requestFocus : null,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: _height),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                label,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontSize: 16,
                                  height: 1.25,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (target case final target?)
                                Text(
                                  target,
                                  style: small?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                          if (caption case final caption?)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (captionIcon case final icon?) ...[
                                  Icon(icon, size: 16, color: captionColor),
                                  const SizedBox(width: 4),
                                ],
                                Expanded(
                                  child: Text(
                                    caption,
                                    style: small?.copyWith(color: captionColor),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(width: 172, child: _field(context)),
            ],
          ),
        ),
        if (errorText case final error?)
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 2),
            child: ExcludeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.error_outline, size: 18, color: scheme.error),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      error,
                      style: small?.copyWith(
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                        color: scheme.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _field(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final side = errorText != null
        ? BorderSide(color: scheme.error, width: 2)
        : switch (state) {
            AttemptRowState.typing => BorderSide(
              color: scheme.onSurface,
              width: 2,
            ),
            AttemptRowState.empty => BorderSide(color: scheme.onSurfaceVariant),
            _ => BorderSide(color: scheme.onSurfaceVariant, width: 1.5),
          };
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(BrandTheme.buttonRadius),
      borderSide: side,
    );
    final isZero = state == AttemptRowState.zero;
    return Semantics(
      label: semanticsLabel,
      validationResult: errorText == null
          ? SemanticsValidationResult.none
          : SemanticsValidationResult.invalid,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        enabled: enabled,
        onChanged: onChanged,
        onTap: onTap,
        onEditingComplete: onDone,
        textInputAction: isLast ? TextInputAction.done : TextInputAction.next,
        textAlign: TextAlign.right,
        keyboardType: TextInputType.numberWithOptions(decimal: allowDecimal),
        autocorrect: false,
        enableSuggestions: false,
        inputFormatters: [LengthLimitingTextInputFormatter(8)],
        // Room for the next attempt under the one being typed.
        scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
        style: BrandTypography.numbers.copyWith(
          fontSize: 24,
          height: 1.3,
          fontWeight: isZero ? FontWeight.w700 : FontWeight.w500,
          color: scheme.onSurface,
        ),
        decoration: InputDecoration(
          filled: true,
          fillColor: isZero
              ? scheme.surfaceContainerHigh
              : scheme.surfaceContainerLowest,
          constraints: const BoxConstraints(minHeight: _height),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          hintText: '–',
          hintStyle: TextStyle(color: scheme.onSurfaceVariant),
          enabledBorder: border,
          focusedBorder: border,
          disabledBorder: border,
        ),
      ),
    );
  }
}
