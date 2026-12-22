import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:kltheguide/core/cache/app_image_cache.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/data/models/place.dart';
import 'package:kltheguide/features/place/place_detail_page.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/models/listing_item.dart';
import 'package:kltheguide/models/nearby_place.dart';
import 'package:kltheguide/services/api_service.dart';
import 'package:kltheguide/services/location_service.dart';
import 'package:kltheguide/services/maps_service.dart';
import 'package:kltheguide/services/interstitial_ad_manager.dart';
import 'package:kltheguide/services/near_me_query.dart';
import 'package:kltheguide/services/recent_searches_service.dart';
import 'package:kltheguide/widgets/listing_card.dart';
import 'package:kltheguide/widgets/state_views.dart';
import 'widgets/content_safe_area.dart';

class _SearchEntry {
  final ListingItem item;
  final String category;
  const _SearchEntry(this.item, this.category);
}

// (API action, category label). Covers the categories that share
// ListingItem's shape (title/image/location/hours/phone/website) — Explore
// KL's sub-pages use a mix of shapes and category-filtered single actions,
// so they're left as a follow-up rather than force-fit here.
const _searchSources = [
  ('appShop', 'Shop'),
  ('appSpa', 'Spa'),
  ('appStay_top', 'Stay'),
  ('appStay_h', 'Stay'),
  ('appStay_bh', 'Stay'),
  ('appStay_bks', 'Stay'),
  ('appMedicalT_hc', 'Medical Tourism'),
  ('appMedicalT_dtl', 'Medical Tourism'),
  ('appMedicalT_der', 'Medical Tourism'),
  ('appMedicalT_oph', 'Medical Tourism'),
  ('appMedicalT_ps', 'Medical Tourism'),
  ('appBeyondKL_i', 'Beyond KL'),
  ('appBeyondKL_hs', 'Beyond KL'),
  ('appBeyondKL_w', 'Beyond KL'),
  ('appBeyondKL_h', 'Beyond KL'),
  ('appBeyondKL_es', 'Beyond KL'),
];

class SearchPage extends StatefulWidget {
  const SearchPage({super.key, this.initialQuery});

  /// Searched for as soon as the page opens (e.g. typed in Home's search
  /// bar).
  final String? initialQuery;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

const _categories = ['Shop', 'Spa', 'Stay', 'Medical Tourism', 'Beyond KL'];

/// Preset phrases offered as suggestions and on the empty search screen.
const _nearMePresets = [
  'spa near me',
  'food near me',
  'shop near me',
  'hotel near me',
  'things to do near me',
];

const _maxSuggestions = 6;
const _debounce = Duration(milliseconds: 300);

enum _NearbyPhase { none, locating, fetching, done }

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  String _query = '';
  bool _loading = true;
  bool _error = false;
  List<_SearchEntry> _all = [];
  String? _categoryFilter;
  List<String> _recent = [];

  // Autocomplete (debounced copy of _query).
  Timer? _debounceTimer;
  String _suggestQuery = '';

  // "Near me" search state.
  _NearbyPhase _nearbyPhase = _NearbyPhase.none;
  NearbyPlacesResult? _nearby;
  String _nearbyCategory = '';
  int _nearbyToken = 0;

  /// Friendly message shown above keyword results after a "near me" search
  /// couldn't run (permission denied, GPS off, request failed…).
  String? _notice;

  /// Keyword used instead of the raw text after such a fallback, e.g. "spa"
  /// for "spa near me". Cleared as soon as the user edits the query.
  String? _keywordOverride;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (mounted) setState(() {});
    });
    _load();
    _refreshRecent();
    final initial = widget.initialQuery?.trim() ?? '';
    if (initial.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _selectQuery(initial);
      });
    }
  }

  void _refreshRecent() {
    RecentSearchesService.getRecent().then((recent) {
      if (mounted) setState(() => _recent = recent);
    });
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = false;
    });
    try {
      final results = await Future.wait(_searchSources.map((s) => fetchList(s.$1)));
      final entries = <_SearchEntry>[];
      for (var i = 0; i < _searchSources.length; i++) {
        final category = _searchSources[i].$2;
        for (final e in results[i]) {
          entries.add(_SearchEntry(
            ListingItem(
              title: field(e, 'title'),
              imageUrl: field(e, 'image'),
              description: field(e, 'content'),
              address: field(e, 'location'),
              mapsUrl: field(e, 'locationurl'),
              hours: field(e, 'hours'),
              contact: field(e, 'phone'),
              website: field(e, 'website'),
            ),
            category,
          ));
        }
      }
      if (!mounted) return;
      setState(() {
        _all = entries;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = true;
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    if (_query.trim().isNotEmpty) {
      RecentSearchesService.add(_query);
    }
    _debounceTimer?.cancel();
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- input

  void _onChanged(String value) {
    setState(() {
      _query = value;
      _keywordOverride = null;
      _notice = null;
      if (_nearbyPhase != _NearbyPhase.none) _cancelNearby();
    });
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounce, () {
      if (mounted) setState(() => _suggestQuery = value);
    });
  }

  void _setText(String text) {
    _controller.text = text;
    _controller.selection = TextSelection.collapsed(offset: text.length);
    _debounceTimer?.cancel();
    setState(() {
      _query = text;
      _suggestQuery = text;
      _keywordOverride = null;
      _notice = null;
    });
  }

  /// Runs a search: keyword results update live as you type, so this mainly
  /// saves the query to recents and kicks off "near me" when relevant.
  void _submit(String raw) {
    final query = raw.trim();
    if (query.isEmpty) return;
    _focus.unfocus();
    RecentSearchesService.add(query).then((_) => _refreshRecent());
    if (NearMeQuery.isNearMe(query)) {
      _runNearMe(query);
    }
  }

  /// Suggestion / recent / preset tap: fill the bar and search immediately.
  void _selectQuery(String query) {
    _setText(query);
    _submit(query);
  }

  void _clear() {
    _controller.clear();
    _debounceTimer?.cancel();
    setState(() {
      _query = '';
      _suggestQuery = '';
      _keywordOverride = null;
      _notice = null;
      _cancelNearby();
    });
  }

  // -------------------------------------------------------------- near me

  void _cancelNearby() {
    _nearbyToken++; // makes any in-flight lookup stale
    _nearbyPhase = _NearbyPhase.none;
    _nearby = null;
  }

  Future<void> _runNearMe(String query) async {
    final parsed = NearMeQuery.parse(query);
    final token = ++_nearbyToken;
    setState(() {
      _nearbyPhase = _NearbyPhase.locating;
      _nearby = null;
      _nearbyCategory = parsed.category;
      _notice = null;
      _keywordOverride = null;
    });

    final double lat;
    final double lng;
    try {
      final pos = await LocationService.getCurrentPosition();
      lat = pos.latitude;
      lng = pos.longitude;
    } on LocationFailure catch (e) {
      _fallbackToKeyword(token, parsed, e.message);
      return;
    } catch (_) {
      _fallbackToKeyword(
          token, parsed, 'We couldn\'t get your location right now.');
      return;
    }
    if (!mounted || token != _nearbyToken) return;
    setState(() => _nearbyPhase = _NearbyPhase.fetching);

    try {
      final result = await fetchNearbyPlaces(
        lat: lat,
        lng: lng,
        category: parsed.category,
      );
      if (!mounted || token != _nearbyToken) return;
      if (result.results.isEmpty) {
        _fallbackToKeyword(
            token, parsed, 'We couldn\'t find any places near you.');
        return;
      }
      setState(() {
        _nearby = result;
        _nearbyPhase = _NearbyPhase.done;
      });
    } catch (_) {
      _fallbackToKeyword(
          token, parsed, 'We couldn\'t load nearby places right now.');
    }
  }

  void _fallbackToKeyword(int token, NearMeQuery parsed, String message) {
    if (!mounted || token != _nearbyToken) return;
    setState(() {
      _nearbyPhase = _NearbyPhase.none;
      _nearby = null;
      _keywordOverride = parsed.keyword;
      _notice = parsed.keyword.isEmpty
          ? message
          : '$message Showing results for "${parsed.keyword}" instead.';
    });
  }

  // ---------------------------------------------------------- suggestions

  List<String> _suggestions() {
    final q = _suggestQuery.trim().toLowerCase();
    if (q.isEmpty) return const [];
    final seen = <String>{};
    final prefix = <String>[];
    final contains = <String>[];
    void consider(String candidate) {
      final lower = candidate.toLowerCase();
      if (lower == q || !seen.add(lower)) return;
      final i = lower.indexOf(q);
      if (i < 0) return;
      // Matches at the start of the text or of a word rank first.
      final atWordStart = i == 0 || !RegExp(r'\w').hasMatch(lower[i - 1]);
      (atWordStart ? prefix : contains).add(candidate);
    }

    for (final p in _nearMePresets) {
      consider(p);
    }
    for (final c in NearMeQuery.categoryNames.values) {
      consider(c);
    }
    for (final e in _all) {
      consider(e.item.title);
    }
    return [...prefix, ...contains].take(_maxSuggestions).toList();
  }

  // ---------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);
    final suggestions = _suggestions();
    final showSuggestions = _focus.hasFocus &&
        _query.trim().isNotEmpty &&
        _suggestQuery.trim().isNotEmpty &&
        suggestions.isNotEmpty;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        elevation: 0,
        iconTheme: IconThemeData(color: palette.textSecondary),
        titleSpacing: 0,
        title: Hero(
          tag: 'home-search-bar',
          child: Material(
            color: Colors.transparent,
            child: Container(
              height: 46,
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: palette.card,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(Icons.search, size: 20, color: palette.textSecondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focus,
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      onChanged: _onChanged,
                      onSubmitted: _submit,
                      // The suggestion dropdown is a TextFieldTapRegion, so
                      // taps on it don't count as "outside".
                      onTapOutside: (_) => _focus.unfocus(),
                      style: TextStyle(color: palette.textPrimary, fontSize: 15),
                      cursorColor: palette.accent,
                      decoration: InputDecoration(
                        hintText: 'Search, or try "food near me"',
                        hintStyle: TextStyle(color: palette.textSecondary),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  if (_query.isNotEmpty)
                    Semantics(
                      button: true,
                      label: 'Clear search text',
                      child: InkResponse(
                        onTap: _clear,
                        radius: 20,
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(Icons.close_rounded,
                              size: 18, color: palette.textSecondary),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: ContentSafeArea(child: Stack(
        children: [
          Positioned.fill(child: _buildBody(palette)),
          if (showSuggestions)
            Positioned(
              top: 0,
              left: 12,
              right: 12,
              child: TextFieldTapRegion(
                child: _SuggestionsDropdown(
                  suggestions: suggestions,
                  query: _suggestQuery.trim(),
                  palette: palette,
                  onSelected: _selectQuery,
                ),
              ),
            ),
        ],
      )),
    );
  }

  Widget _buildBody(HomePalette palette) {
    switch (_nearbyPhase) {
      case _NearbyPhase.locating:
        return _NearbyLoading(
            palette: palette, message: 'Getting your location…');
      case _NearbyPhase.fetching:
        return _NearbyLoading(
            palette: palette, message: 'Finding places near you…');
      case _NearbyPhase.done:
        return _buildNearbyResults(palette, _nearby!);
      case _NearbyPhase.none:
        break;
    }

    if (_loading) {
      return Center(child: CircularProgressIndicator(color: palette.accent));
    }
    if (_error) {
      return ErrorStateView(
        message: 'Could not load search results. Check your connection and try again.',
        onRetry: _load,
      );
    }

    // Typed a "near me" query but hasn't run it yet.
    if (_keywordOverride == null && NearMeQuery.isNearMe(_query)) {
      return _buildNearMePrompt(palette);
    }

    final query = (_keywordOverride ?? _query).trim().toLowerCase();
    if (query.isEmpty) return _buildIdleState(palette);

    // Normal keyword search — unchanged matching logic.
    final results = _all.where((e) {
      final matchesText = e.item.title.toLowerCase().contains(query) ||
          e.item.address.toLowerCase().contains(query);
      if (!matchesText) return false;
      if (_categoryFilter != null && e.category != _categoryFilter) return false;
      return true;
    }).toList();
    final shownQuery = _keywordOverride ?? _query;

    return Column(
      children: [
        if (_notice != null) _NoticeBanner(text: _notice!, palette: palette),
        _buildFilterChips(palette),
        if (results.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${results.length} result${results.length == 1 ? '' : 's'}',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: palette.textSecondary,
                ),
              ),
            ),
          ),
        Expanded(
          child: results.isEmpty
              ? EmptyStateView(
                  icon: Icons.search_off,
                  message: 'No results for "$shownQuery".',
                )
              : ListView.builder(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: results.length,
                  itemBuilder: (context, index) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: ListingCard.fromItem(
                      results[index].item,
                      index: index,
                      category: results[index].category,
                      onTap: () => pushWithAd(
                        context,
                        PlaceDetailPage.route(Place.fromListingItem(
                          results[index].item,
                          category: results[index].category,
                        )),
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildNearMePrompt(HomePalette palette) {
    final parsed = NearMeQuery.parse(_query);
    final label = NearMeQuery.categoryNames[parsed.category];
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.near_me_rounded, size: 44, color: palette.accent),
            const SizedBox(height: 12),
            Text(
              label == null
                  ? 'Find places near you'
                  : 'Find ${label.toLowerCase()} near you',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Raleway',
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: palette.accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => _submit(_query),
                icon: const Icon(Icons.my_location_rounded, size: 20),
                label: const Text('Search near me',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNearbyResults(HomePalette palette, NearbyPlacesResult result) {
    final categoryLabel = NearMeQuery.categoryNames[_nearbyCategory];
    final radius = result.radiusKm == result.radiusKm.roundToDouble()
        ? result.radiusKm.toStringAsFixed(0)
        : result.radiusKm.toStringAsFixed(1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (result.fallback)
          _NoticeBanner(
            text: 'No places within $radius km. Showing the nearest ones.',
            palette: palette,
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Text(
            '${result.results.length} ${categoryLabel ?? 'place'}'
            '${categoryLabel == null && result.results.length != 1 ? 's' : ''}'
            ' near you',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: palette.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: result.results.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) => _NearbyPlaceCard(
              place: result.results[index],
              palette: palette,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIdleState(HomePalette palette) {
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: [
        if (_notice != null) ...[
          _NoticeBanner(
              text: _notice!, palette: palette, margin: EdgeInsets.zero),
          const SizedBox(height: 12),
        ],
        if (_recent.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _sectionLabel('Recent searches', palette),
              TextButton(
                onPressed: () {
                  RecentSearchesService.clear();
                  setState(() => _recent = []);
                },
                style: TextButton.styleFrom(
                  foregroundColor: palette.accent,
                  visualDensity: VisualDensity.compact,
                ),
                child: const Text('Clear',
                    style:
                        TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final query in _recent)
                _FilterChip(
                  label: query,
                  icon: Icons.history_rounded,
                  selected: false,
                  palette: palette,
                  onTap: () => _selectQuery(query),
                ),
            ],
          ),
          const SizedBox(height: 18),
        ],
        _sectionLabel('Near me', palette),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final preset in _nearMePresets)
              _FilterChip(
                label: preset,
                icon: Icons.near_me_outlined,
                selected: false,
                palette: palette,
                onTap: () => _selectQuery(preset),
              ),
          ],
        ),
        if (_recent.isEmpty) ...[
          const SizedBox(height: 24),
          Text(
            'Search shops, stays, spas, medical tourism, and Beyond KL by name.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.5, color: palette.textSecondary),
          ),
        ],
      ],
    );
  }

  Widget _sectionLabel(String text, HomePalette palette) => Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: palette.textSecondary,
        ),
      );

  Widget _buildFilterChips(HomePalette palette) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
        children: [
          _FilterChip(
            label: 'All',
            selected: _categoryFilter == null,
            palette: palette,
            onTap: () => setState(() => _categoryFilter = null),
          ),
          for (final category in _categories) ...[
            const SizedBox(width: 8),
            _FilterChip(
              label: category,
              selected: _categoryFilter == category,
              palette: palette,
              onTap: () => setState(() => _categoryFilter = category),
            ),
          ],
        ],
      ),
    );
  }
}

class _SuggestionsDropdown extends StatelessWidget {
  final List<String> suggestions;
  final String query;
  final HomePalette palette;
  final ValueChanged<String> onSelected;

  const _SuggestionsDropdown({
    required this.suggestions,
    required this.query,
    required this.palette,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.card,
      elevation: 6,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        // Never taller than half the screen, so it stays usable with the
        // keyboard open on small phones.
        constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.5),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 4),
          children: [
            for (final s in suggestions)
              InkWell(
                onTap: () => onSelected(s),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    child: Row(
                      children: [
                        Icon(
                          NearMeQuery.isNearMe(s)
                              ? Icons.near_me_outlined
                              : Icons.search_rounded,
                          size: 18,
                          color: palette.textSecondary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _HighlightedText(
                            text: s,
                            query: query,
                            palette: palette,
                          ),
                        ),
                        Icon(Icons.north_west_rounded,
                            size: 16, color: palette.textSecondary),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Renders [text] with the first case-insensitive match of [query] bolded
/// in the accent color.
class _HighlightedText extends StatelessWidget {
  final String text;
  final String query;
  final HomePalette palette;

  const _HighlightedText({
    required this.text,
    required this.query,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(fontSize: 14.5, color: palette.textPrimary);
    final start =
        query.isEmpty ? -1 : text.toLowerCase().indexOf(query.toLowerCase());
    if (start < 0) {
      return Text(text,
          style: base, maxLines: 1, overflow: TextOverflow.ellipsis);
    }
    final end = start + query.length;
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          TextSpan(text: text.substring(0, start)),
          TextSpan(
            text: text.substring(start, end),
            style: TextStyle(
                fontWeight: FontWeight.w800, color: palette.accent),
          ),
          TextSpan(text: text.substring(end)),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class _NoticeBanner extends StatelessWidget {
  final String text;
  final HomePalette palette;
  final EdgeInsetsGeometry margin;

  const _NoticeBanner({
    required this.text,
    required this.palette,
    this.margin = const EdgeInsets.fromLTRB(16, 10, 16, 0),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: margin,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: palette.accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: palette.accent),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                  fontSize: 13, height: 1.35, color: palette.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _NearbyLoading extends StatelessWidget {
  final HomePalette palette;
  final String message;

  const _NearbyLoading({required this.palette, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: palette.accent),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _NearbyPlaceCard extends StatelessWidget {
  final NearbyPlace place;
  final HomePalette palette;

  const _NearbyPlaceCard({required this.place, required this.palette});

  Future<void> _open(BuildContext context) async {
    final ok =
        await MapsService.open(mapsUrl: place.mapsLink, address: place.location);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Google Maps.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Thumbnail scales a little with screen width (small phones → tablets).
    final thumb =
        (MediaQuery.sizeOf(context).width * 0.24).clamp(80.0, 120.0);
    final categoryLabel =
        NearMeQuery.categoryNames[place.category] ?? place.category;

    return Semantics(
      button: true,
      label: '${place.title}, ${place.distanceLabel} away. Opens in Google Maps',
      child: Material(
        color: palette.card,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        elevation: 1,
        shadowColor: Colors.black12,
        child: InkWell(
          onTap: () => _open(context),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: thumb,
                    height: thumb,
                    child: place.image.isEmpty
                        ? _placeholder()
                        : CachedNetworkImage(
                            cacheManager: AppImageCache.instance,
                            imageUrl: place.image,
                            fit: BoxFit.cover,
                            memCacheWidth: 300,
                            placeholder: (_, __) =>
                                Container(color: palette.background),
                            errorWidget: (_, __, ___) => _placeholder(),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              place.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                height: 1.25,
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: palette.accent,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              place.distanceLabel,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (categoryLabel.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          categoryLabel,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: palette.accent,
                          ),
                        ),
                      ],
                      if (place.location.isNotEmpty)
                        _infoLine(Icons.location_on_outlined, place.location),
                      if (place.hours.isNotEmpty)
                        _infoLine(Icons.access_time_rounded, place.hours),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _placeholder() => Container(
        color: palette.background,
        child: Icon(Icons.place_outlined, color: palette.textSecondary),
      );

  Widget _infoLine(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 14, color: palette.textSecondary),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 12.5, height: 1.3, color: palette.textSecondary),
              ),
            ),
          ],
        ),
      );
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final HomePalette palette;
  final VoidCallback onTap;
  final IconData? icon;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: selected ? Colors.white : palette.textPrimary,
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? palette.accent : palette.card,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: selected ? null : Border.all(color: palette.accent.withValues(alpha: 0.3)),
            ),
            // Icon chips only appear inside a Wrap (bounded width), so the
            // Flexible there is safe; plain chips also live in a horizontal
            // ListView (unbounded width), where a Flexible would throw.
            child: icon == null
                ? text
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon,
                          size: 15,
                          color:
                              selected ? Colors.white : palette.textSecondary),
                      const SizedBox(width: 6),
                      Flexible(child: text),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
