import 'package:material_ui/material_ui.dart';
import '../../../data/repositories/archive_repository.dart';
import '../../../domain/models/knowledge_models.dart';
import '../theme/jnana_theme.dart';

/// Compact 3-way pill bar (`हिन्दी / EN` | `हिं` | `EN`) that fits 360dp screens
/// without truncation or overflow.
class LanguagePillBar extends StatelessWidget {
  const LanguagePillBar({
    super.key,
    required this.store,
    this.compact = true,
  });

  final ArchiveStore store;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final current = store.language;
    return Container(
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.48),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: JnanaColors.goldLine),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LangChip(
            label: compact ? 'हि/EN' : 'हिन्दी / EN',
            selected: current == AppLanguage.bilingual,
            onTap: () => store.setLanguage(AppLanguage.bilingual),
          ),
          _LangChip(
            label: compact ? 'हिं' : 'हिन्दी',
            selected: current == AppLanguage.hindi,
            onTap: () => store.setLanguage(AppLanguage.hindi),
          ),
          _LangChip(
            label: 'EN',
            selected: current == AppLanguage.english,
            onTap: () => store.setLanguage(AppLanguage.english),
          ),
        ],
      ),
    );
  }
}

class _LangChip extends StatelessWidget {
  const _LangChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? JnanaColors.gold : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          maxLines: 1,
          style: TextStyle(
            fontFamily: JnanaFonts.devanagari,
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: selected ? const Color(0xFF141008) : JnanaColors.textMuted,
          ),
        ),
      ),
    );
  }
}
