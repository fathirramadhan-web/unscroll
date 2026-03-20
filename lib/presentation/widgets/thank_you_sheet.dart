import 'package:flutter/material.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_palette.dart';
import 'brand.dart';
import 'glass_widgets.dart';

Future<void> showThankYouSheet(BuildContext context) async {
  await showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.72),
    builder: (_) => const ThankYouSheet(),
  );
}

class ThankYouSheet extends StatefulWidget {
  const ThankYouSheet({super.key});

  @override
  State<ThankYouSheet> createState() => _ThankYouSheetState();
}

class _ThankYouSheetState extends State<ThankYouSheet> {
  bool _confirmed = false;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: GlassCard(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 22),
        borderRadius: 28,
        tintColor: AppPalette.surface,
        borderColor: AppPalette.borderGlow,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: InkWell(
                onTap: () => Navigator.of(context).pop(),
                borderRadius: BorderRadius.circular(999),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.close_rounded,
                    color: AppPalette.textSecondary,
                    size: 20,
                  ),
                ),
              ),
            ),
            const UnscrollLogoMark(size: 62),
            const SizedBox(height: 18),
            Text(
              _confirmed ? s.supporterThanksTitle : s.thanksTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Text(
              _confirmed ? s.supporterThanksDesc : s.thanksBody,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 22),
            if (!_confirmed) ...[
              SizedBox(
                width: double.infinity,
                child: CyberPillButton(
                  label: s.thanksCta,
                  icon: Icons.favorite_rounded,
                  onPressed: () => setState(() => _confirmed = true),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  s.thanksLater,
                  style: const TextStyle(
                    color: AppPalette.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ] else ...[
              SizedBox(
                width: double.infinity,
                child: CyberPillButton(
                  label: s.supporterClose,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              s.thanksFreeNote,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppPalette.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
