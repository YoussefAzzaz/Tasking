import 'package:flutter/material.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/typography.dart';
import 'package:axis/ui/desktop/widgets/accent_button.dart';

/// Header row for desktop Profile & Settings screen with adaptive save action.
class ProfileSettingsHeader extends StatelessWidget {
  const ProfileSettingsHeader({
    super.key,
    required this.compact,
    required this.isSaving,
    required this.onSave,
  });

  final bool compact;
  final bool isSaving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final isAr = AppLocalizations.of(context).isArabic;

    final titleColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          isAr ? 'الإعدادات / ملف المشغل' : 'SETTINGS / OPERATOR PROFILE',
          style: AxisFonts.spaceGrotesk(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.0,
            color: AxisColors.secondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          isAr ? 'الحساب والتخصيص' : 'Account & Customization',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AxisFonts.spaceGrotesk(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AxisColors.textHigh,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          isAr
              ? 'إدارة بيانات المشغل، مزامنة قاعدة البيانات، وتصنيفات العناصر'
              : 'Manage operator credentials, database synchronization, and entity labels',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AxisFonts.getFont('Geist',
              fontSize: 13, color: AxisColors.textMuted),
        ),
      ],
    );

    final saveButton = AccentButton(
      label: isAr ? 'حفظ التغييرات' : 'Save Changes',
      icon: Icons.save_rounded,
      isLoading: isSaving,
      onPressed: onSave,
    );

    if (compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          titleColumn,
          const SizedBox(height: 12),
          saveButton,
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: titleColumn),
        const SizedBox(width: 16),
        saveButton,
      ],
    );
  }
}
