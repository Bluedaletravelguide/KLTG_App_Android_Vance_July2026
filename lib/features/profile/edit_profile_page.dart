import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/profile_options.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/profile/edit_profile_view_model.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:provider/provider.dart';

/// Edit profile: display name, age group, country (and state for
/// Malaysia), interests and the newsletter, as on the website's KL Buddy
/// form. Pops true once saved.
class EditProfilePage extends StatelessWidget {
  const EditProfilePage({super.key});

  static const routeName = '/profile/edit';

  static Route<bool> route() => MaterialPageRoute<bool>(
        settings: const RouteSettings(name: routeName),
        builder: (_) => const EditProfilePage(),
      );

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final auth = context.read<AuthViewModel>();
        return EditProfileViewModel(auth: auth, member: auth.member);
      },
      child: const _EditProfileView(),
    );
  }
}

Color _cardColor(ColorScheme c) => c.brightness == Brightness.dark
    ? c.surfaceContainerLow
    : c.surfaceContainerLowest;

Color _accent(ColorScheme c) =>
    c.brightness == Brightness.dark ? c.primary : BrandConfig.navy;

String ageGroupLabel(S s, String key) =>
    key == 'below_18' ? s.profileAgeBelow18 : kProfileAgeGroups[key] ?? key;

String interestLabel(S s, String key) => switch (key) {
      'food' => s.profileInterestFood,
      'shopping' => s.profileInterestShopping,
      'attractions' => s.profileInterestAttractions,
      'events' => s.profileInterestEvents,
      'nature' => s.profileInterestNature,
      'culture' => s.profileInterestCulture,
      'nightlife' => s.profileInterestNightlife,
      _ => kProfileInterests[key] ?? key,
    };

class _EditProfileView extends StatefulWidget {
  const _EditProfileView();

  @override
  State<_EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<_EditProfileView> {
  late final _name =
      TextEditingController(text: context.read<EditProfileViewModel>().displayName);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final vm = context.read<EditProfileViewModel>();
    final navigator = Navigator.of(context);
    if (await vm.save()) navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final vm = context.watch<EditProfileViewModel>();
    final errors = vm.fieldErrors;

    return Scaffold(
      backgroundColor: c.surface,
      appBar: AppBar(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        title: Text(s.profileEdit, style: text.titleLarge),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.section),
        children: [
          _Section(children: [
            TextField(
              controller: _name,
              maxLength: 100,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              onChanged: (v) => vm.displayName = v,
              decoration: InputDecoration(
                labelText: s.profileDisplayName,
                errorText: errors.contains(ProfileField.displayName)
                    ? s.profileDisplayNameRequired
                    : null,
                counterText: '',
              ),
            ),
          ]),
          _Section(
            title: s.profileAgeGroup,
            error: errors.contains(ProfileField.ageGroup)
                ? s.profileAgeRequired
                : null,
            children: [
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final key in kProfileAgeGroups.keys)
                    ChoiceChip(
                      label: Text(ageGroupLabel(s, key)),
                      selected: vm.ageGroup == key,
                      onSelected: (_) => vm.setAgeGroup(key),
                    ),
                ],
              ),
            ],
          ),
          _Section(
            title: s.profileCountry,
            error: errors.contains(ProfileField.country)
                ? s.profileCountryRequired
                : null,
            children: [
              _PickerField(
                value: vm.country,
                placeholder: s.profileCountryRequired,
                onTap: () async {
                  final picked = await _pickCountry(context, vm.country);
                  if (picked != null) vm.setCountry(picked);
                },
              ),
              if (vm.showsState) ...[
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  initialValue: vm.state,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: s.profileState),
                  items: [
                    DropdownMenuItem(value: '', child: Text(s.profileStateNone)),
                    for (final st in kProfileMalaysianStates)
                      DropdownMenuItem(value: st, child: Text(st)),
                  ],
                  onChanged: (v) => vm.setMalaysianState(v ?? ''),
                ),
              ],
            ],
          ),
          _Section(
            title: s.profileInterests,
            hint: s.profileInterestsHint,
            children: [
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final key in kProfileInterests.keys)
                    FilterChip(
                      label: Text(interestLabel(s, key)),
                      selected: vm.interests.contains(key),
                      onSelected: (_) => vm.toggleInterest(key),
                    ),
                ],
              ),
            ],
          ),
          _Section(children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: Icon(Icons.mail_outline, color: _accent(c)),
              title: Text(s.profileNewsletter, style: text.titleMedium),
              value: vm.newsletter,
              onChanged: vm.setNewsletter,
            ),
          ]),
          if (vm.error != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(vm.error!,
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(color: c.error)),
            ),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: _cardColor(c),
          border: Border(
            top: BorderSide(color: c.outlineVariant.withValues(alpha: 0.4)),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.page, vertical: AppSpacing.md),
            child: FilledButton(
              onPressed: vm.isSaving ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: _accent(c),
                foregroundColor: c.brightness == Brightness.dark
                    ? c.onPrimary
                    : BrandConfig.onNavy,
                minimumSize: const Size.fromHeight(AppSpacing.minTouch),
                shape: const StadiumBorder(),
              ),
              child: vm.isSaving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(s.actionSave),
            ),
          ),
        ),
      ),
    );
  }

  static Future<String?> _pickCountry(BuildContext context, String current) {
    final c = context.tokenColors;
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      backgroundColor: _cardColor(c),
      builder: (_) => _CountrySheet(current: current),
    );
  }
}

/// A card with an optional title, hint and error line.
class _Section extends StatelessWidget {
  const _Section({
    required this.children,
    this.title,
    this.hint,
    this.error,
  });

  final List<Widget> children;
  final String? title;
  final String? hint;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: _cardColor(c),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Text(title!, style: text.titleMedium),
            if (hint != null)
              Text(hint!,
                  style: text.bodySmall?.copyWith(color: c.onSurfaceVariant)),
            const SizedBox(height: AppSpacing.md),
          ],
          ...children,
          if (error != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(error!, style: text.bodySmall?.copyWith(color: c.error)),
          ],
        ],
      ),
    );
  }
}

/// Looks like a field; opens the country picker.
class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.value,
    required this.placeholder,
    required this.onTap,
  });

  final String value;
  final String placeholder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InputDecorator(
        decoration: const InputDecoration(
          suffixIcon: Icon(Icons.arrow_drop_down),
        ),
        child: Text(
          value.isEmpty ? placeholder : value,
          style: AppTextStyles.textTheme.bodyLarge?.copyWith(
              color: value.isEmpty ? c.onSurfaceVariant : c.onSurface),
        ),
      ),
    );
  }
}

/// Searchable list: the usual countries first, then all A–Z.
class _CountrySheet extends StatefulWidget {
  const _CountrySheet({required this.current});

  final String current;

  @override
  State<_CountrySheet> createState() => _CountrySheetState();
}

class _CountrySheetState extends State<_CountrySheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final q = _query.trim().toLowerCase();
    final List<String> items;
    if (q.isEmpty) {
      items = [
        ...kProfileTopCountries,
        for (final country in kProfileCountries)
          if (!kProfileTopCountries.contains(country)) country,
      ];
    } else {
      items = [
        for (final country in kProfileCountries)
          if (country.toLowerCase().contains(q)) country,
      ];
    }

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, scroll) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
            child: TextField(
              autofocus: false,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: s.profileSearchCountry,
              ),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text(s.profileNoCountry,
                        style: AppTextStyles.textTheme.bodyMedium
                            ?.copyWith(color: c.onSurfaceVariant)))
                : ListView.builder(
                    controller: scroll,
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final country = items[i];
                      final endOfTop = q.isEmpty &&
                          i == kProfileTopCountries.length - 1;
                      return DecoratedBox(
                        decoration: BoxDecoration(
                          border: endOfTop
                              ? Border(
                                  bottom: BorderSide(color: c.outlineVariant))
                              : null,
                        ),
                        child: ListTile(
                          title: Text(country),
                          trailing: country == widget.current
                              ? Icon(Icons.check, color: _accent(c))
                              : null,
                          onTap: () => Navigator.of(context).pop(country),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
