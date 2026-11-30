import 'package:flutter/material.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/core/l10n/onboarding_copy.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/typography.dart';
import 'package:axis/data/adhan_alarm_service.dart';
import 'package:axis/ui/prayers/adhan_permissions_sheet.dart';

/// Optional Adhan permission check on the final step. Android only: other
/// platforms have no exact-alarm permission model, so the card is omitted.
class OnboardingAdhanCheckCard extends StatelessWidget {
  const OnboardingAdhanCheckCard({super.key});

  @override
  Widget build(BuildContext context) {
    if (!AdhanAlarmService.isSupportedPlatform) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AxisColors.surfaceLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AxisColors.borderEmerald, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.notifications_active_rounded,
                  size: 18, color: AxisColors.tertiary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.onboardingAdhanCardTitle,
                  style: AxisFonts.getFont(
                    'Geist',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AxisColors.textHigh,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l10n.onboardingAdhanCardBody,
            style: AxisFonts.getFont(
              'Geist',
              fontSize: 13.5,
              height: 1.45,
              color: AxisColors.textMuted,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 46,
            child: OutlinedButton.icon(
              key: const ValueKey('onboarding_check_adhan_permissions'),
              onPressed: () => AdhanPermissionsSheet.show(context),
              icon: const Icon(Icons.fact_check_rounded, size: 18),
              label: Text(l10n.onboardingAdhanCardAction),
              style: OutlinedButton.styleFrom(
                foregroundColor: AxisColors.tertiary,
                side: const BorderSide(color: AxisColors.borderEmerald, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
