import 'package:material_ui/material_ui.dart';
import '../theme/jnana_theme.dart';

/// Renders lightweight inline `*italic*` and `` `code` `` markup safely without raw asterisks.
class RichProseText extends StatelessWidget {
  const RichProseText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
    this.codeForeground,
    this.codeBackground,
  });

  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final Color? codeForeground;
  final Color? codeBackground;

  @override
  Widget build(BuildContext context) {
    final baseStyle = style ?? Theme.of(context).textTheme.bodyMedium!;
    final pattern = RegExp(r'\*([^*\n]+)\*|`([^`\n]+)`');
    final spans = <InlineSpan>[];
    var cursor = 0;

    for (final m in pattern.allMatches(text)) {
      if (m.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, m.start)));
      }
      final italic = m.group(1);
      final code = m.group(2);
      if (italic != null) {
        spans.add(TextSpan(
          text: italic,
          style: baseStyle.copyWith(fontStyle: FontStyle.italic),
        ));
      } else if (code != null) {
        spans.add(TextSpan(
          text: code,
          style: baseStyle.copyWith(
            fontFamily: JnanaFonts.mono,
            fontSize: (baseStyle.fontSize ?? 14) * 0.9,
            color: codeForeground ?? JnanaColors.gold,
            backgroundColor: codeBackground ?? JnanaColors.goldSoft,
          ),
        ));
      }
      cursor = m.end;
    }
    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor)));
    }

    return Text.rich(
      TextSpan(style: baseStyle, children: spans),
      maxLines: maxLines,
      overflow: overflow ?? (maxLines != null ? TextOverflow.ellipsis : TextOverflow.clip),
    );
  }
}

class PillBadge extends StatelessWidget {
  const PillBadge({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: foreground),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: foreground,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
