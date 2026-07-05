import 'package:flutter/material.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_palette.dart';
import 'glass_widgets.dart';

Future<bool> showAccessibilityDisclosure(BuildContext context) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppPalette.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => const AccessibilityDisclosureSheet(),
  );
  return result ?? false;
}

class AccessibilityDisclosureSheet extends StatelessWidget {
  const AccessibilityDisclosureSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final bottomInset = MediaQuery.of(context).viewPadding.bottom;
    final maxHeight = MediaQuery.of(context).size.height * 0.88;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Padding(
          padding: EdgeInsets.fromLTRB(22, 12, 22, 18 + bottomInset),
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
              const SizedBox(height: 14),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.a11yDisclosureTitle,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        s.a11yDisclosureIntro,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 14),
                      _DisclosureItem(
                        icon: Icons.visibility_outlined,
                        accent: AppPalette.cyan,
                        title: s.a11yReadsTitle,
                        body: s.a11yReadsBody,
                      ),
                      const SizedBox(height: 10),
                      _DisclosureItem(
                        icon: Icons.track_changes_rounded,
                        accent: AppPalette.violetGlow,
                        title: s.a11yWhyTitle,
                        body: s.a11yWhyBody,
                      ),
                      const SizedBox(height: 10),
                      _DisclosureItem(
                        icon: Icons.verified_user_outlined,
                        accent: AppPalette.emeraldGlow,
                        title: s.a11yPrivateTitle,
                        body: s.a11yPrivateBody,
                      ),
                      const SizedBox(height: 10),
                      _DisclosureItem(
                        icon: Icons.tune_rounded,
                        accent: AppPalette.amber,
                        title: s.a11yControlTitle,
                        body: s.a11yControlBody,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: CyberPillButton(
                  label: s.a11yAgree,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DisclosureItem extends StatelessWidget {
  const _DisclosureItem({
    required this.icon,
    required this.accent,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TintedIconBadge(icon: icon, color: accent, size: 38),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppPalette.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                body,
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.4,
                  color: AppPalette.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
