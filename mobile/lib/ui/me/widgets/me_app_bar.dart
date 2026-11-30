import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/typography.dart';
import 'package:axis/ui/me/widgets/me_account_section.dart';

/// Top bar for [MeScreen] with back navigation and sign-in/out pill.
class MeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MeAppBar({super.key, required this.isGuest});

  final bool isGuest;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppBar(
      backgroundColor: AxisColors.canvasBase.withValues(alpha: 0.92),
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        // Root cause: arrow_back_ios_new_rounded auto-mirrors in RTL; manual ternary caused double-flip.
        icon: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: AxisColors.textHigh,
          size: 19,
        ),
        tooltip: l10n.isArabic ? 'رجوع' : 'Back',
        onPressed: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            context.go('/today');
          }
        },
      ),
      title: Text(
        l10n.me.toUpperCase(),
        style: AxisFonts.spaceGrotesk(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          letterSpacing: l10n.isArabic ? 0.0 : 2.0,
          color: AxisColors.textHigh,
        ),
      ),
      centerTitle: true,
      actions: [
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 8),
          child: Tooltip(
            message: isGuest
                ? (l10n.isArabic ? 'تسجيل الدخول' : 'Sign In')
                : (l10n.isArabic ? 'تسجيل الخروج' : 'Sign Out'),
            child: InkWell(
              key: const ValueKey('me_top_sign_out_button'),
              onTap: isGuest
                  ? () => context.go('/auth')
                  : () => showMeConfirmSignOutDialog(context),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: (isGuest ? AxisColors.primary : AxisColors.error)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: (isGuest ? AxisColors.primary : AxisColors.error)
                        .withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isGuest ? Icons.login_rounded : Icons.logout_rounded,
                      color: isGuest ? AxisColors.primarySoft : AxisColors.error,
                      size: 16,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      isGuest
                          ? (l10n.isArabic ? 'دخول' : 'Sign In')
                          : (l10n.isArabic ? 'خروج' : 'Sign Out'),
                      style: AxisFonts.spaceGrotesk(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isGuest ? AxisColors.primarySoft : AxisColors.error,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(color: AxisColors.borderSubtle, height: 1),
      ),
    );
  }
}
