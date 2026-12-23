import 'package:flutter/material.dart';
import 'package:breathe_flow/constants/app_strings.dart';
import 'package:breathe_flow/evenly/glass/evenly_glass.dart';
import 'package:breathe_flow/evenly/theme/evenly_theme.dart';
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:breathe_flow/evenly/widgets/word_text.dart';

Future<void> showPrivacyPolicyDialog(BuildContext context) {
  final sections = <_LegalSection>[
    _LegalSection(AppStrings.privacyDataCollectionTitle, AppStrings.privacyDataCollectionDesc),
    _LegalSection(AppStrings.privacyUsageTitle, AppStrings.privacyUsageDesc),
    _LegalSection(AppStrings.privacyStorageTitle, AppStrings.privacyStorageDesc),
    _LegalSection(AppStrings.privacyThirdPartyTitle, AppStrings.privacyThirdPartyDesc),
    _LegalSection(AppStrings.privacyHealthTitle, AppStrings.privacyHealthDesc),
    _LegalSection(AppStrings.privacyDeletionTitle, AppStrings.privacyDeletionDesc),
    _LegalSection(AppStrings.privacyRightsTitle, AppStrings.privacyRightsDesc),
    _LegalSection(AppStrings.privacyChildrenTitle, AppStrings.privacyChildrenDesc),
    _LegalSection(AppStrings.privacyChangesTitle, AppStrings.privacyChangesDesc),
    _LegalSection(AppStrings.privacySummaryTitle, AppStrings.privacySummaryDesc),
  ];

  return _showLegalDialog(
    context,
    title: AppStrings.privacyPolicy,
    subtitle: AppStrings.privacyPolicySubtitle,
    lastUpdated: AppStrings.privacyLastUpdated,
    contactInfo: AppStrings.privacyContactInfo,
    sections: sections,
  );
}

Future<void> showTermsOfUseDialog(BuildContext context) {
  final sections = <_LegalSection>[
    _LegalSection(AppStrings.termsServiceTitle, AppStrings.termsServiceDesc),
    _LegalSection(AppStrings.termsAccountsTitle, AppStrings.termsAccountsDesc),
    _LegalSection(AppStrings.termsPremiumTitle, AppStrings.termsPremiumDesc),
    _LegalSection(AppStrings.termsContentTitle, AppStrings.termsContentDesc),
    _LegalSection(AppStrings.termsResponsibilitiesTitle, AppStrings.termsResponsibilitiesDesc),
    _LegalSection(AppStrings.termsHealthTitle, AppStrings.termsHealthDesc),
    _LegalSection(AppStrings.termsChangesTitle, AppStrings.termsChangesDesc),
    _LegalSection(AppStrings.termsTerminationTitle, AppStrings.termsTerminationDesc),
  ];

  return _showLegalDialog(
    context,
    title: AppStrings.termsOfService,
    subtitle: AppStrings.termsOfServiceSubtitle,
    lastUpdated: AppStrings.termsLastUpdated,
    contactInfo: AppStrings.termsContactInfo,
    sections: sections,
  );
}

/// Yasal metinler Evenly görünümünde tam sayfa açılır; metinler değişmedi.
Future<void> _showLegalDialog(
  BuildContext context, {
  required String title,
  required String subtitle,
  required String lastUpdated,
  required String contactInfo,
  required List<_LegalSection> sections,
}) {
  return Navigator.of(context).push(EvPageRoute(
    builder: (context) => EvPage(
      title: title,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 32),
        children: [
          Text(subtitle, style: GlassType.body.copyWith(fontSize: 16)),
          const SizedBox(height: 8),
          Text(lastUpdated, style: GlassType.soft),
          Text(contactInfo, style: GlassType.soft),
          const SizedBox(height: 26),
          for (final section in sections) ...[
            Semantics(header: true, child: WordText(section.title, style: GlassType.section)),
            const SizedBox(height: 6),
            Text(section.description, style: GlassType.body.copyWith(fontSize: 16, height: 1.55)),
            const SizedBox(height: 28),
          ],
        ],
      ),
    ),
  ));
}

class _LegalSection {
  final String title;
  final String description;

  const _LegalSection(this.title, this.description);
}
