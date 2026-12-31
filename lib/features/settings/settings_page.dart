import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/monetize/billing.dart';
import '../../core/monetize/paywall.dart';
import '../../core/state/app_state.dart';
import '../../data/app_spec.dart';
import '../about/about_page.dart';
import '../../core/config/app_config.dart';
import 'package:url_launcher/url_launcher.dart';
import '../clinic/clinic_sheet_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    return Scaffold(
      appBar: AppBar(title: Text(t('settings', lang), maxLines: 2, overflow: TextOverflow.ellipsis)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          ValueListenableBuilder<bool>(
            valueListenable: Billing.isPro,
            builder: (context, pro, _) => Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.workspace_premium_outlined),
                    title: Text(pro ? t('pro_active', lang) : t('pro_title', lang), maxLines: 2, overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                        pro ? spec.proHeadline(lang) : t('pro_body', lang)),
                    trailing: pro
                        ? const Icon(Icons.check_circle_outline)
                        : const Icon(Icons.chevron_right),
                    onTap: pro ? null : () => showPaywall(context, lang: lang),
                  ),
                  ListTile(
                    leading: const Icon(Icons.assignment_outlined),
                    title: Text(t('sheet_title', lang), maxLines: 2, overflow: TextOverflow.ellipsis),
                    subtitle: Text(t('sheet_tile_body', lang), maxLines: 2, overflow: TextOverflow.ellipsis),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => ClinicSheetPage(state: state)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                // The language switch used to sit in a ListTile's trailing
                // slot. On a 320 dp phone the two labels took the whole tile
                // and the layout threw: the screen did not render at all. The
                // switch now has the full width under its own label.
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      t('app_language', lang),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<String>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(value: 'en', label: Text(t('english', lang))),
                        ButtonSegment(value: 'ar', label: Text(t('arabic', lang))),
                      ],
                      selected: {lang},
                      onSelectionChanged: (values) => state.setLocale(values.first),
                    ),
                  ),
                ),
                ListTile(
                  title: Text(t('about', lang), maxLines: 2, overflow: TextOverflow.ellipsis),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => AboutPage(state: state)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              title: Text(t('reset', lang), maxLines: 2, overflow: TextOverflow.ellipsis),
              subtitle: Text(spec.name(lang), maxLines: 2, overflow: TextOverflow.ellipsis),
              trailing: TextButton(
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      content: Text(t('reset_confirm', lang)),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: Text(t('cancel', lang)),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          child: Text(t('delete', lang)),
                        ),
                      ],
                    ),
                  );
                  if (confirmed != true) return;
                  await state.resetAll();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(t('reset_done', lang))));
                },
                child: Text(t('delete', lang)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.restore_outlined),
                  title: Text(t('restore_purchases', lang)),
                  onTap: () async {
                    await Billing.restore();
                  },
                ),
                if (lang == 'ar')
                  ListTile(
                    leading: const Icon(Icons.chat_outlined),
                    title: Text(t('whatsapp', lang)),
                    onTap: () => launchUrl(
                        Uri.parse(AppConfig.getWhatsappUrl(lang)),
                        mode: LaunchMode.externalApplication),
                  )
                else ...[
                  ListTile(
                    leading: const Icon(Icons.mail_outline),
                    title: Text(t('email_support', lang)),
                    onTap: () => launchUrl(Uri.parse(
                        'mailto:info@roidnet.com?subject=Knee%20%26%20Hip%20Rehab%20Plan%20support')),
                  ),
                  ListTile(
                    leading: const Icon(Icons.chat_outlined),
                    title: Text(t('whatsapp', lang)),
                    onTap: () => launchUrl(
                        Uri.parse(
                            'https://wa.me/${AppConfig.whatsappNumber}?text=${Uri.encodeComponent('Hello, I need help with the Knee & Hip Rehab Plan app.')}'),
                        mode: LaunchMode.externalApplication),
                  ),
                ],
                ListTile(
                  leading: const Icon(Icons.star_outline),
                  title: Text(t('rate_app', lang)),
                  onTap: () => launchUrl(
                      Uri.parse(
                          'https://play.google.com/store/apps/details?id=com.roidnet.kneerehab'),
                      mode: LaunchMode.externalApplication),
                ),
                ListTile(
                  title: Text(t('privacy_policy', lang)),
                  onTap: () => launchUrl(
                      Uri.parse(AppConfig.privacyPolicyUrl),
                      mode: LaunchMode.externalApplication),
                ),
                ListTile(
                  title: Text(t('terms_of_use', lang)),
                  onTap: () => launchUrl(Uri.parse(AppConfig.termsOfUseUrl),
                      mode: LaunchMode.externalApplication),
                ),
                ListTile(
                  title: const Text('RoidNet'),
                  subtitle: const Text('roidnet.com'),
                  onTap: () => launchUrl(Uri.parse(AppConfig.website),
                      mode: LaunchMode.externalApplication),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(t('offline_note', lang),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 6),
          Text(t('ads_note', lang),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
