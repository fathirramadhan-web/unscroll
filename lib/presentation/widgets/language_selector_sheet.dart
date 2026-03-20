import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/localization/locale_provider.dart';
import '../../core/theme/app_palette.dart';
import '../providers/app_state_provider.dart';

Future<void> showLanguageSelectorSheet(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppPalette.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => const LanguageSelectorSheet(),
  );
}

class LanguageSelectorSheet extends ConsumerWidget {
  const LanguageSelectorSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context);
    final current = ref.watch(localeProvider).languageCode;
    final bottomInset = MediaQuery.of(context).viewPadding.bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(22, 12, 22, 22 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppPalette.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              s.language,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(
                color: AppPalette.backgroundElevated,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppPalette.border),
              ),
              child: Column(
                children: [
                  _LangOptionRow(
                    code: 'EN',
                    label: 'English',
                    selected: current == 'en',
                    onTap: () async {
                      await ref.read(localeProvider.notifier).setLanguage('en');
                      await ref
                          .read(appStateProvider.notifier)
                          .updateLanguageCode('en');
                      if (context.mounted) Navigator.of(context).pop();
                    },
                  ),
                  const Divider(height: 1, indent: 64),
                  _LangOptionRow(
                    code: 'ID',
                    label: 'Bahasa Indonesia',
                    selected: current == 'id',
                    onTap: () async {
                      await ref.read(localeProvider.notifier).setLanguage('id');
                      await ref
                          .read(appStateProvider.notifier)
                          .updateLanguageCode('id');
                      if (context.mounted) Navigator.of(context).pop();
                    },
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

class _LangOptionRow extends StatelessWidget {
  const _LangOptionRow({
    required this.code,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String code;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppPalette.surfaceHover,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppPalette.border),
              ),
              child: Center(
                child: Text(
                  code,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: AppPalette.emeraldGlow,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: AppPalette.textPrimary,
                ),
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_rounded,
                color: AppPalette.emeraldGlow,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
