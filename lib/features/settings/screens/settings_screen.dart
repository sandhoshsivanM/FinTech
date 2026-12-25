import '../../../core/help/info_hint.dart';
import '../../../presentation/app_shell.dart' show isDesktopPlatform;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../../presentation/glass_card.dart';

import '../../../core/theme/semantic_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:khazana_domain/services/ledger_export.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import '../../../core/branding.dart';
import '../../../core/di/data_providers.dart';
import '../../../core/di/providers.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/router/app_router.dart';
import '../../../core/security/vault_registry.dart';
import '../../../core/theme/app_tokens.dart';
import '../providers/theme_providers.dart';
import '../../../presentation/data_gate.dart';
import '../../../presentation/tour_overlay.dart';
import '../../../core/feedback/feedback_mail.dart';
import '../providers/sample_data_provider.dart';
import '../providers/settings_providers.dart';
import '../../reports/providers/dashboard_providers.dart';
import 'help_feedback_tiles.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      // On a phone the shell's large header already says "Settings".
      appBar: isDesktopPlatform ? AppBar(title: const Text('Settings')) : null,
      body: const DataGate(child: _SettingsBody()),
    );
  }
}

class _SettingsBody extends ConsumerWidget {
  const _SettingsBody();

  /// Opens a legal page in the system browser.
  ///
  /// Failure is reported rather than swallowed: a privacy-policy link that
  /// quietly does nothing is worse than no link, both for the user and for the
  /// reviewer who is checking that it works.
  Future<void> _openLegal(BuildContext context, String url) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text('Could not open $url')));
    }
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: kAppName,
      applicationVersion: kAppVersion,
      applicationLegalese:
          '© 2026 Sandhosh Sivan\n\n'
          '$kAppName keeps your financial records on this device, encrypted '
          'with a key derived from your PIN. We never receive them and cannot '
          'read them.\n\n'
          'Scores, projections and tax estimates are informational only and '
          'are not investment, tax or insurance advice.\n\n'
          'Support: $kSupportEmail',
    );
  }

  /// Pick a `.ftos` file, verify it, confirm, then swap it in.
  ///
  /// The verify step runs before the confirmation dialog on purpose: it means
  /// the user is never asked to approve overwriting their vault with a file
  /// that was never going to work. A wrong PIN or a corrupt file is caught
  /// while nothing is at stake.
  Future<void> _restoreBackup(BuildContext context, WidgetRef ref) async {
    final picked = await FilePicker.platform.pickFiles(
      // `custom` + a extension filter is unreliable for uncommon extensions on
      // iOS, which reports .ftos as an unknown type and shows nothing at all.
      type: FileType.any,
      withData: false,
    );
    final path = picked?.files.single.path;
    if (path == null || !context.mounted) return;

    final actions = ref.read(settingsActionsProvider);
    final messenger = ScaffoldMessenger.of(context);

    final problem = await actions.verifyBackup(path);
    if (!context.mounted) return;
    if (problem != null) {
      messenger.showSnackBar(SnackBar(content: Text(problem)));
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore this backup?'),
        content: const Text(
          'The backup is valid and can be opened with your PIN.\n\n'
          'Restoring replaces everything currently in this vault — '
          'transactions, holdings, budgets, goals, all of it — with the '
          'contents of the backup. The vault as it is right now is kept on '
          'this device until the next restore, but there is no undo button.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      await actions.restoreBackup(path);
      messenger.showSnackBar(const SnackBar(content: Text('Backup restored.')));
      if (context.mounted) context.go(Routes.dashboard);
    } on AppError catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Restore failed: $e')));
    }
  }

  Future<void> _run(
    BuildContext context,
    Future<String> Function() action, {
    required String shareText,
    String? subject,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final path = await action();
      // Hand the file to the OS share sheet (PRD §5B: user shares explicitly).
      await Share.shareXFiles([XFile(path)], text: shareText, subject: subject);
    } on Exception catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  /// Asks for the format and says plainly that the file is not encrypted,
  /// then hands it to the share sheet like the backup.
  Future<void> _exportLedger(
    BuildContext context,
    SettingsActions actions,
  ) async {
    final format = await showDialog<LedgerFormat>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export the ledger?'),
        content: const Text(
          'Every entry and opening balance as double-entry plain text, for '
          'Beancount (Fava) or hledger.\n\n'
          'The file is not encrypted: anyone who opens it can read every '
          'entry. Keep it somewhere private.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const Key('export-ledger-hledger'),
            onPressed: () => Navigator.pop(context, LedgerFormat.hledger),
            child: const Text('hledger'),
          ),
          FilledButton(
            key: const Key('export-ledger-beancount'),
            onPressed: () => Navigator.pop(context, LedgerFormat.beancount),
            child: const Text('Beancount'),
          ),
        ],
      ),
    );
    if (format == null || !context.mounted) return;
    await _run(
      context,
      () => actions.exportLedger(format),
      shareText: '$kAppName ledger (plain text, not encrypted)',
    );
  }

  Future<void> _loadSampleData(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Load sample data?'),
        content: const Text(
          'This adds demo transactions, holdings, liabilities, budgets, goals '
          'and bills to the current vault so you can explore the app. You can '
          'delete items individually afterwards.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Load'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    // The spinner dialog is pushed on the ROOT navigator (showDialog default),
    // so it must be popped from the root navigator — popping the nearest
    // (shell) navigator would pop the Settings page and crash go_router.
    final rootNav = Navigator.of(context, rootNavigator: true);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      await ref.read(sampleDataProvider).load();
      if (rootNav.canPop()) rootNav.pop(); // close spinner
      messenger.showSnackBar(
        const SnackBar(content: Text('Sample data loaded.')),
      );
      if (context.mounted) context.go(Routes.dashboard);
    } catch (e) {
      if (rootNav.canPop()) rootNav.pop();
      messenger.showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  Future<void> _eraseAllData(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Erase all data?'),
        content: const Text(
          'This permanently deletes all transactions, holdings, liabilities, '
          'goals, budgets, recurring rules, insurance and snapshots in this '
          'vault. Your categories and the vault itself are kept. This cannot '
          'be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.colors.expense,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Erase everything'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(settingsActionsProvider).eraseAllData();
      messenger.showSnackBar(const SnackBar(content: Text('All data erased.')));
      if (context.mounted) context.go(Routes.dashboard);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vaultId = ref.watch(currentVaultIdProvider);
    final actions = ref.watch(settingsActionsProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        120,
      ),
      children: [
        _SettingsGroup(
          title: 'Appearance',
          help: 'settings.appearance',
          children: [const _ThemeTile()],
        ),
        _SettingsGroup(
          title: 'Notifications',
          help: 'settings.notifications',
          children: [
            ListTile(
              leading: const Icon(Icons.notifications_outlined),
              title: const Text('Notifications'),
              subtitle: const Text('Reminders for bills, renewals and budgets'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go(Routes.notifications),
            ),
          ],
        ),
        _SettingsGroup(
          title: 'Vault',
          help: 'settings.profiles',
          children: [
            ListTile(
              leading: const Icon(Icons.account_balance_wallet_outlined),
              title: const Text('Active vault'),
              subtitle: Text(vaultId),
            ),
            const _BiometricUnlockTile(),
            const _RequirePinTile(),
            ListTile(
              leading: const Icon(Icons.lock_outline),
              title: const Text('Lock now'),
              onTap: () =>
                  ref.read(vaultUnlockProvider.notifier).lock(force: true),
            ),
            ListTile(
              leading: const Icon(Icons.swap_horiz),
              title: const Text('Switch / add vault'),
              subtitle: const Text('Re-authentication required'),
              onTap: () => _showVaultSwitcher(context, ref),
            ),
          ],
        ),
        _SettingsGroup(
          title: 'Help & feedback',
          help: 'settings.helpFeedback',
          children: [
            ListTile(
              leading: const Icon(Icons.school_outlined),
              title: const Text('Take a tour'),
              subtitle: const Text('A quick walkthrough of every area'),
              onTap: () => showTour(context, ref),
            ),
            // "Report a problem" replaces the old "Export error log" row: same
            // disclaimer, same sanitized logs.json, now addressed to us.
            HelpFeedbackTiles(
              onReportProblem: () => _showLogDisclaimer(context, ref),
            ),
          ],
        ),
        _SettingsGroup(
          title: 'Demo',
          help: 'settings.data',
          children: [
            ListTile(
              leading: const Icon(Icons.auto_awesome),
              title: const Text('Load sample data'),
              subtitle: const Text('Fill this vault with realistic demo data'),
              onTap: () => _loadSampleData(context, ref),
            ),
          ],
        ),
        _SettingsGroup(
          title: 'Import',
          children: [
            ListTile(
              leading: const Icon(Icons.calendar_month_outlined),
              title: const Text('Calendar ledger'),
              subtitle: const Text('Day-by-day income, spend & budgets'),
              onTap: () => context.go(Routes.calendar),
            ),
            ListTile(
              leading: const Icon(Icons.auto_awesome_motion_outlined),
              title: const Text('Auto-capture'),
              subtitle: const Text('Review bank-alert transactions'),
              onTap: () => context.go(Routes.captureInbox),
            ),
            ListTile(
              leading: const Icon(Icons.account_balance),
              title: const Text('Import bank statement'),
              subtitle: const Text('HDFC / ICICI / SBI / Axis'),
              onTap: () => context.go(Routes.bankImport),
            ),
            ListTile(
              leading: const Icon(Icons.show_chart),
              title: const Text('Market data'),
              subtitle: const Text('API keys for live prices'),
              onTap: () => context.go(Routes.marketData),
            ),
            ListTile(
              key: const Key('category-rules'),
              leading: const Icon(Icons.auto_fix_high),
              title: const Text('Category rules'),
              subtitle: const Text('Words that decide a category'),
              onTap: () => context.go(Routes.categoryRules),
            ),
            ListTile(
              leading: const Icon(Icons.currency_exchange),
              title: const Text('Currency'),
              subtitle: const Text('Exchange rates'),
              onTap: () => context.go(Routes.currency),
            ),
          ],
        ),
        _SettingsGroup(
          title: 'Backup',
          help: 'settings.privacyBackup',
          children: [
            ListTile(
              leading: const Icon(Icons.save_alt),
              title: const Text('Export encrypted backup'),
              subtitle: const Text('AES-256-GCM, verified on restore'),
              onTap: () => _run(
                context,
                actions.exportBackup,
                shareText: '$kAppName encrypted backup',
              ),
            ),
            // Ghost mode hides every amount on screen; a plain-text file of
            // every entry would hand them all over. The web gates its exports
            // the same way.
            ListTile(
              key: const Key('export-ledger'),
              leading: const Icon(Icons.description_outlined),
              title: const Text('Export ledger as plain text'),
              subtitle: Text(
                ref.watch(ghostModeProvider)
                    ? 'Turn off ghost mode to export: the file holds the amounts it is hiding'
                    : 'Beancount or hledger · not encrypted',
              ),
              enabled: !ref.watch(ghostModeProvider),
              onTap: () => _exportLedger(context, actions),
            ),
            ListTile(
              leading: const Icon(Icons.settings_backup_restore),
              title: const Text('Restore from backup'),
              subtitle: const Text('Replaces everything in this vault'),
              onTap: () => _restoreBackup(context, ref),
            ),
          ],
        ),
        _SettingsGroup(
          title: 'Data & Privacy',
          children: [
            // Google Play requires a privacy policy reachable from *inside* the app
            // for anything handling financial data, not only from the store
            // listing. Apple checks the same thing during review.
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: const Text('Privacy policy'),
              subtitle: const Text(
                'What stays on this device, and what does not',
              ),
              trailing: const Icon(Icons.open_in_new, size: 16),
              onTap: () => _openLegal(context, kPrivacyPolicyUrl),
            ),
            ListTile(
              leading: const Icon(Icons.gavel_outlined),
              title: const Text('Terms of use'),
              subtitle: const Text(
                'Licence, refunds, and what $kAppName is not',
              ),
              trailing: const Icon(Icons.open_in_new, size: 16),
              onTap: () => _openLegal(context, kTermsUrl),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('About $kAppName'),
              subtitle: const Text('Version $kAppVersion'),
              onTap: () => _showAbout(context),
            ),
          ],
        ),
        _SettingsGroup(
          title: 'Danger zone',
          help: 'settings.dangerZone',
          children: [
            ListTile(
              leading: Icon(
                Icons.delete_forever_outlined,
                color: context.colors.expense,
              ),
              title: const Text('Erase all data'),
              subtitle: const Text(
                'Permanently delete all financial data in this vault',
              ),
              onTap: () => _eraseAllData(context, ref),
            ),
            const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Text(
                '$kAppName is fully offline. Nothing leaves this device without '
                'your explicit action.',
                style: TextStyle(fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _showVaultSwitcher(BuildContext context, WidgetRef ref) async {
    final vaults = await ref.read(vaultListProvider.future);
    if (!context.mounted) return;
    final current = ref.read(currentVaultIdProvider);
    await showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Text(
                'Vaults',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            for (final v in vaults)
              ListTile(
                leading: Icon(
                  v.id == current
                      ? Icons.check_circle
                      : Icons.account_balance_wallet_outlined,
                ),
                title: Text(v.name),
                enabled: v.id != current,
                onTap: () {
                  // Switching re-points the unlock gate → forces re-auth.
                  ref.read(selectedVaultProvider.notifier).state = v;
                  ref.read(vaultUnlockProvider.notifier).lock(force: true);
                  Navigator.pop(context);
                },
              ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text('Create new vault'),
              onTap: () {
                Navigator.pop(context);
                _createVault(context, ref);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _createVault(BuildContext context, WidgetRef ref) async {
    final name = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New vault'),
        content: TextField(
          controller: name,
          decoration: const InputDecoration(labelText: 'Vault name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final n = name.text.trim();
              if (n.isEmpty) return;
              // Point the gate at a brand-new vault id → setup flow runs.
              ref.read(selectedVaultProvider.notifier).state = VaultInfo(
                id: const Uuid().v4(),
                name: n,
              );
              Navigator.pop(context);
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  Future<void> _showLogDisclaimer(BuildContext context, WidgetRef ref) async {
    final actions = ref.read(settingsActionsProvider);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report a problem'),
        // Exact disclaimer text from PRD §5B.
        content: const Text(
          'This file contains error messages and device info. It does not '
          'contain your financial data. Review before sharing.\n\n'
          'Choose your email app in the next step and send it to '
          '$kFeedbackEmail, with a line about what you were doing.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await _run(
      context,
      actions.exportErrorLog,
      shareText: problemReportShareText(),
      subject: kProblemReportSubject,
    );
  }
}

/// Opt-in biometric unlock.
///
/// Off by default, and that default is the point: Khazana unlocks from your PIN
/// alone, deriving the key each time and keeping it only in memory. Turning
/// this on stores the key in the OS keychain so a fingerprint can retrieve it —
/// which is a real convenience, and a real trade: a key at rest is a key that
/// can be attacked while you are not there.
///
/// The one-off OS permission prompt therefore lands here, on a deliberate
/// action, rather than ambushing you at launch.
class _BiometricUnlockTile extends ConsumerStatefulWidget {
  const _BiometricUnlockTile();

  @override
  ConsumerState<_BiometricUnlockTile> createState() =>
      _BiometricUnlockTileState();
}

class _BiometricUnlockTileState extends ConsumerState<_BiometricUnlockTile> {
  bool? _enabled;
  bool _available = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final vaultId = ref.read(currentVaultIdProvider);
    final enabled = await ref
        .read(vaultCredentialStoreProvider)
        .biometricEnabled(vaultId);
    var available = false;
    try {
      available = await ref.read(biometricGateProvider).isAvailable();
    } on Object {
      available = false;
    }
    if (!mounted) return;
    setState(() {
      _enabled = enabled;
      _available = available;
    });
  }

  Future<void> _toggle(bool next) async {
    setState(() => _busy = true);
    final notifier = ref.read(vaultUnlockProvider.notifier);
    String message;
    if (next) {
      final result = await notifier.enableBiometricUnlock();
      message = result.setupMessage;
    } else {
      await notifier.disableBiometricUnlock();
      message = 'Biometric unlock is off. The saved key was removed.';
    }
    await _load();
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final enabled = _enabled;
    if (enabled == null) {
      return const ListTile(
        leading: Icon(Icons.fingerprint),
        title: Text('Biometric unlock'),
        subtitle: Text('Checking…'),
      );
    }
    return SwitchListTile(
      secondary: const Icon(Icons.fingerprint),
      title: const Text('Biometric unlock'),
      subtitle: Text(
        !_available
            ? 'No fingerprint or Face ID is set up on this device'
            : enabled
            ? 'Your key is stored in the keychain so a fingerprint can '
                  'unlock it'
            : 'Off — your PIN derives the key each time, and nothing is '
                  'stored',
      ),
      value: enabled,
      onChanged: (!_available || _busy) ? null : _toggle,
    );
  }
}

/// A titled card of settings rows.
class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({
    required this.title,
    required this.children,
    this.help,
  });
  final String? help;
  final String? title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.sm,
                AppSpacing.sm,
                AppSpacing.sm,
                AppSpacing.sm,
              ),
              child: help == null
                  ? Text(title!, style: Theme.of(context).textTheme.titleMedium)
                  : InfoHint.titled(
                      Text(
                        title!,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      help!,
                    ),
            ),
          GlassCard(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

/// Turns the launch PIN back on, or off.
///
/// Phrased as "Require a PIN" rather than "Skip the PIN" so the switch being ON
/// is the protected state. A toggle whose ON position removes a protection
/// reads backwards on every glance.
class _RequirePinTile extends ConsumerStatefulWidget {
  const _RequirePinTile();

  @override
  ConsumerState<_RequirePinTile> createState() => _RequirePinTileState();
}

class _RequirePinTileState extends ConsumerState<_RequirePinTile> {
  bool? _required;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final disabled = await ref
        .read(vaultUnlockProvider.notifier)
        .lockIsDisabled();
    if (mounted) setState(() => _required = !disabled);
  }

  @override
  Widget build(BuildContext context) {
    final required = _required;
    return SwitchListTile(
      secondary: const Icon(Icons.password_outlined),
      title: InfoHint.titled(
        const Text('Require a PIN to open Khazana'),
        'settings.security',
      ),
      subtitle: Text(
        required == false
            ? 'Off — the key that decrypts your vault is stored on this device, '
                  'so anyone who can use it can open Khazana.'
            : 'On — your vault key is recomputed from your PIN each time and '
                  'never written to disk.',
      ),
      value: required ?? true,
      onChanged: _busy || required == null
          ? null
          : (want) async {
              setState(() => _busy = true);
              final notifier = ref.read(vaultUnlockProvider.notifier);
              final messenger = ScaffoldMessenger.of(context);
              var ok = true;
              if (want) {
                await notifier.enableLock();
              } else {
                // Requires an unlocked vault, which is guaranteed here: this
                // screen is behind the gate.
                ok = await notifier.disableLock();
              }
              if (!mounted) return;
              setState(() {
                _required = ok ? want : true;
                _busy = false;
              });
              if (!ok) {
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Could not store the key, so the PIN is still required.',
                    ),
                  ),
                );
              }
            },
    );
  }
}

/// Light, dark, or whatever the OS says.
class _ThemeTile extends ConsumerWidget {
  const _ThemeTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          Icon(
            Icons.contrast,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: AppSpacing.lg),
          const Expanded(child: Text('Theme')),
          SegmentedButton<ThemeMode>(
            segments: [
              for (final m in ThemeMode.values)
                ButtonSegment(value: m, label: Text(m.label)),
            ],
            selected: {mode},
            showSelectedIcon: false,
            onSelectionChanged: (s) =>
                ref.read(themeModeProvider.notifier).set(s.first),
          ),
        ],
      ),
    );
  }
}
