import 'package:flutter/material.dart';
import 'package:axis/core/bloc/locale/locale_cubit.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/core/l10n/locale_service.dart';
import 'package:axis/core/l10n/onboarding_copy.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/typography.dart';

/// EN / AR switch shown on the welcome page. Arabic is the default locale, so
/// offering the choice up front means nobody has to find it in settings.
class OnboardingLanguagePicker extends StatelessWidget {
  const OnboardingLanguagePicker({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ValueListenableBuilder<Locale>(
      valueListenable: LocaleService().localeNotifier,
      builder: (context, locale, _) {
        final isAr = locale.languageCode == 'ar';
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AxisColors.surfaceLow,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AxisColors.borderPrimary, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.language_rounded,
                      size: 18, color: AxisColors.primarySoft),
                  const SizedBox(width: 8),
                  Text(
                    l10n.onboardingLanguageLabel,
                    style: AxisFonts.getFont(
                      'Geist',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AxisColors.textHigh,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _LanguageOption(
                      key: const ValueKey('onboarding_language_en'),
                      label: 'English',
                      selected: !isAr,
                      onTap: () => context.setLocale(const Locale('en')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _LanguageOption(
                      key: const ValueKey('onboarding_language_ar'),
                      label: 'العربية',
                      selected: isAr,
                      onTap: () => context.setLocale(const Locale('ar')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected
                  ? AxisColors.primary.withValues(alpha: 0.2)
                  : AxisColors.surfaceLowest,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected ? AxisColors.primary : AxisColors.borderSubtle,
                width: 1.5,
              ),
            ),
            child: Text(
              label,
              style: AxisFonts.getFont(
                'Geist',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: selected ? AxisColors.textHigh : AxisColors.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
