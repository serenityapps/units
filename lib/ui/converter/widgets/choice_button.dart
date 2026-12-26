import 'package:flutter/widgets.dart';
import 'package:serenity_ui/serenity_ui.dart';

/// A tappable caption + value that opens a choice: the category header and
/// the from and to units ("From" over "Metre (m)").
class ChoiceButton extends StatelessWidget {
  const ChoiceButton({
    required this.value,
    required this.semanticLabel,
    required this.onTap,
    this.caption,
    this.header = false,
    super.key,
  });

  final String? caption;
  final String value;
  final String semanticLabel;
  final VoidCallback onTap;

  /// Shows [value] as a title and marks it a heading (the category).
  final bool header;

  @override
  Widget build(BuildContext context) {
    final theme = SerenityTheme.of(context);
    final c = theme.colors;
    final caption = this.caption;
    return Semantics(
      header: header,
      child: PressableFeedback(
        onTap: onTap,
        semanticLabel: semanticLabel,
        builder: (context, state) => Padding(
          padding: const EdgeInsets.symmetric(vertical: SerenitySpacing.xs),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (caption != null)
                      Text(
                        caption,
                        style: theme.typography.caption.copyWith(
                          color: c.onSurfaceMuted,
                        ),
                      ),
                    Text(
                      value,
                      style:
                          (header
                                  ? theme.typography.title
                                  : theme.typography.label)
                              .copyWith(color: c.onBackground),
                    ),
                  ],
                ),
              ),
              Icon(
                SerenityIcons.chevronDown,
                size: SerenityIconSize.m,
                color: c.onSurfaceMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
