import 'package:flutter/foundation.dart';
import 'package:kltheguide/data/models/member.dart';
import 'package:kltheguide/data/models/profile_options.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';

/// A field the form refuses (same rules as the server's
/// klb_validate_profile, so it rarely has to refuse anything itself).
enum ProfileField { displayName, ageGroup, country }

/// The Edit profile form (`appAuthProfile`). Starts from the member's
/// current details, keeping only values the server accepts
/// (profile_options.dart); saves through [AuthViewModel.updateProfile], so
/// the whole app sees the new details.
class EditProfileViewModel extends ChangeNotifier {
  EditProfileViewModel({required AuthViewModel auth, required Member? member})
      : _auth = auth,
        displayName = member?.displayName ?? '',
        _ageGroup = _known(member?.ageGroup, kProfileAgeGroups.keys),
        _country = _known(member?.country, kProfileCountries),
        _state = member?.country == kProfileMalaysia
            ? _known(member?.state, kProfileMalaysianStates)
            : '',
        _interests = {
          for (final i in member?.interests ?? const <String>[])
            if (kProfileInterests.containsKey(i)) i,
        },
        _newsletter = member?.newsletterOptIn ?? false;

  final AuthViewModel _auth;

  /// Kept in step with the text field.
  String displayName;
  String _ageGroup;
  String _country;
  String _state;
  final Set<String> _interests;
  bool _newsletter;
  bool _submitted = false;
  bool _saving = false;
  String? _error;

  String get ageGroup => _ageGroup;
  String get country => _country;

  /// '' = not specified. Only used for [kProfileMalaysia].
  String get state => _state;
  Set<String> get interests => Set.unmodifiable(_interests);
  bool get newsletter => _newsletter;
  bool get isSaving => _saving;
  bool get showsState => _country == kProfileMalaysia;

  /// The server's message after a failed save.
  String? get error => _error;

  /// Field errors, shown once the user has tried to save.
  Set<ProfileField> get fieldErrors =>
      _submitted ? validate() : const <ProfileField>{};

  Set<ProfileField> validate() => {
        if (cleanName(displayName).isEmpty) ProfileField.displayName,
        if (!kProfileAgeGroups.containsKey(_ageGroup)) ProfileField.ageGroup,
        if (!kProfileCountries.contains(_country)) ProfileField.country,
      };

  /// What the server stores: spaces collapsed, at most 100 characters.
  static String cleanName(String name) {
    final collapsed = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    return collapsed.length > 100 ? collapsed.substring(0, 100) : collapsed;
  }

  void setAgeGroup(String value) => _set(() => _ageGroup = value);

  void setCountry(String value) => _set(() {
        if (value != _country) _state = '';
        _country = value;
      });

  void setMalaysianState(String value) => _set(() => _state = value);

  void toggleInterest(String key) => _set(() {
        if (!_interests.remove(key)) _interests.add(key);
      });

  void setNewsletter(bool value) => _set(() => _newsletter = value);

  /// True when saved. Does nothing (and shows the field errors) while the
  /// form is invalid.
  Future<bool> save() async {
    _submitted = true;
    if (validate().isNotEmpty || _saving) {
      notifyListeners();
      return false;
    }
    _saving = true;
    _error = null;
    notifyListeners();
    await _auth.updateProfile(
      displayName: cleanName(displayName),
      ageGroup: _ageGroup,
      country: _country,
      state: showsState ? _state : '',
      // In the server's order.
      interests: [
        for (final key in kProfileInterests.keys)
          if (_interests.contains(key)) key,
      ],
      newsletter: _newsletter,
    );
    final ok = _auth.errorMessage == null;
    _error = _auth.errorMessage;
    _saving = false;
    notifyListeners();
    return ok;
  }

  void _set(VoidCallback change) {
    change();
    notifyListeners();
  }

  static String _known(String? value, Iterable<String> allowed) =>
      value != null && allowed.contains(value) ? value : '';
}
