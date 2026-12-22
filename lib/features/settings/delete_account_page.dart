import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/auth/widgets/auth_widgets.dart';
import 'package:kltheguide/features/profile/widgets/profile_widgets.dart';
import 'package:kltheguide/features/settings/delete_account_view_model.dart';
import 'package:kltheguide/features/shell/shell_tab.dart';
import 'package:kltheguide/features/shell/shell_view_model.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/services/url_service.dart';
import 'package:provider/provider.dart';

/// Delete account, opened from Settings (members only): what gets
/// deleted, the password (only for accounts that have one), "Also stop
/// the newsletter", then a red "Delete my account" button with a final
/// confirm dialog. On success the member is signed out to guest, the tab
/// goes back to its root, the shell switches to Home and a message says
/// the account was deleted. Trips and bookmarks stay on the device.
class DeleteAccountPage extends StatelessWidget {
  const DeleteAccountPage({super.key});

  static const routeName = '/settings/delete-account';

  /// In the current tab, like Settings.
  static Route<void> route() => MaterialPageRoute(
        settings: const RouteSettings(name: routeName),
        builder: (_) => const DeleteAccountPage(),
      );

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => DeleteAccountViewModel(context.read<AuthViewModel>()),
      child: const _DeleteAccountView(),
    );
  }
}

class _DeleteAccountView extends StatefulWidget {
  const _DeleteAccountView();

  @override
  State<_DeleteAccountView> createState() => _DeleteAccountViewState();
}

class _DeleteAccountViewState extends State<_DeleteAccountView> {
  final _password = TextEditingController();
  bool _obscure = true;
  bool _submitted = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  String? _passwordError(S s, DeleteAccountViewModel vm) {
    if (!vm.needsPassword) return null;
    if (_submitted && _password.text.isEmpty) return s.authPasswordRequired;
    if (vm.failure == DeleteAccountOutcome.wrongPassword) {
      return s.deleteAccountWrongPassword;
    }
    return null;
  }

  Future<void> _delete() async {
    final s = S.of(context);
    final vm = context.read<DeleteAccountViewModel>();
    setState(() => _submitted = true);
    if (vm.needsPassword && _password.text.isEmpty) return;
    FocusScope.of(context).unfocus();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.deleteAccountConfirmTitle),
        content: Text(s.deleteAccountConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(s.actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
                foregroundColor: context.tokenColors.error),
            child: Text(s.deleteAccountConfirmAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    // Captured before the await: the page is closed afterwards.
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final shell = Provider.of<ShellViewModel?>(context, listen: false);

    final outcome = await vm.delete(password: _password.text);
    final message = switch (outcome) {
      DeleteAccountOutcome.deleted => s.deleteAccountDone,
      DeleteAccountOutcome.sessionExpired => s.deleteAccountSessionExpired,
      _ => null,
    };
    // Failures that keep the member signed in stay on this screen.
    if (message == null) return;

    // Signed out: close Settings and this page, then show Home.
    navigator.popUntil((route) => route.isFirst);
    shell?.switchTo(ShellTab.home);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(message),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final vm = context.watch<DeleteAccountViewModel>();
    final failure = vm.isDeleting ? null : vm.failure;
    final bannerText = switch (failure) {
      DeleteAccountOutcome.offline => s.authOffline,
      DeleteAccountOutcome.failed =>
        vm.failureMessage ?? s.deleteAccountFailed,
      _ => null,
    };

    Widget bullet(IconData icon, String label) => Padding(
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: c.onSurfaceVariant),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(label,
                    style: text.bodyMedium?.copyWith(color: c.onSurface)),
              ),
            ],
          ),
        );

    return Scaffold(
      backgroundColor: c.surface,
      body: SafeArea(
        child: Column(
          children: [
            ProfileTopBar(title: s.profileDeleteAccount),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.page,
                    AppSpacing.lg, AppSpacing.page, AppSpacing.section),
                children: [
                  // Warning: cannot be undone.
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: c.errorContainer,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.warning_amber_rounded,
                            color: c.onErrorContainer),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(s.deleteAccountWarningTitle,
                                    style: text.titleMedium?.copyWith(
                                        color: c.onErrorContainer)),
                              ),
                              const SizedBox(height: 4),
                              Text(s.deleteAccountWarningBody,
                                  style: text.bodyMedium?.copyWith(
                                      color: c.onErrorContainer)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Semantics(
                    header: true,
                    child: Text(s.deleteAccountWhatHeading,
                        style: text.titleMedium?.copyWith(color: c.onSurface)),
                  ),
                  bullet(Icons.person_outline, s.deleteAccountItemProfile),
                  bullet(Icons.login, s.deleteAccountItemSignIn),
                  const SizedBox(height: AppSpacing.lg),
                  Text(s.deleteAccountKept,
                      style:
                          text.bodySmall?.copyWith(color: c.onSurfaceVariant)),
                  const SizedBox(height: AppSpacing.xl),
                  if (vm.needsPassword) ...[
                    AuthTextField(
                      label: s.authPassword,
                      hint: s.authPasswordHint,
                      helper: s.deleteAccountPasswordHelper,
                      controller: _password,
                      enabled: !vm.isDeleting,
                      error: _passwordError(s, vm),
                      obscure: _obscure,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      suffix: PasswordVisibilityButton(
                        obscured: _obscure,
                        onToggle: () => setState(() => _obscure = !_obscure),
                      ),
                      onChanged: (_) {
                        if (_submitted) setState(() {});
                      },
                      onSubmitted: (_) => _delete(),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  CheckboxListTile(
                    value: vm.unsubscribeNewsletter,
                    onChanged: vm.isDeleting
                        ? null
                        : (v) => vm.setUnsubscribeNewsletter(v ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      s.deleteAccountNewsletter(BrandConfig.newsletterName),
                      style: text.bodyMedium?.copyWith(color: c.onSurface),
                    ),
                  ),
                  if (bannerText != null) ...[
                    const SizedBox(height: AppSpacing.lg),
                    AuthErrorBanner(message: bannerText),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  FilledButton(
                    onPressed: vm.isDeleting ? null : _delete,
                    style: FilledButton.styleFrom(
                      backgroundColor: c.error,
                      foregroundColor: c.onError,
                      disabledBackgroundColor:
                          vm.isDeleting ? c.error : null,
                      disabledForegroundColor:
                          vm.isDeleting ? c.onError : null,
                      minimumSize: const Size.fromHeight(48),
                      shape: const StadiumBorder(),
                      textStyle: text.labelLarge,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (vm.isDeleting) ...[
                          SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: c.onError),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                        ],
                        Flexible(
                          child: Text(
                            vm.isDeleting
                                ? s.deleteAccountDeleting
                                : s.deleteAccountButton,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AuthTextLink(
                    label: s.deleteAccountWebLink,
                    onPressed: () async {
                      try {
                        await UrlService.launchURL(
                            BrandConfig.deleteAccountWebUrl);
                      } catch (e) {
                        // No browser: nothing else to do.
                        debugPrint('Could not open delete-account page: $e');
                      }
                    },
                    small: true,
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
