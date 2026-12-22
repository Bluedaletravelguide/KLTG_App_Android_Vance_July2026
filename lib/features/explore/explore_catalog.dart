import 'package:kltheguide/generated/l10n.dart';

/// Where an Explore source's items come from.
enum ExploreSourceKind {
  /// A CMS listing action (`appShop`, `appExploreKL_NL` + category, ...).
  listing,

  /// The three KL Highlights pages (`appHomeHighlights` images).
  highlights,

  /// Blog posts (Blogger API).
  blog,
}

/// One backend request behind a chip: a CMS [action], optionally narrowed
/// to a [category]. [label] is the sub-category shown on its cards
/// ("Bukit Bintang · Street Food").
class ExploreSource {
  const ExploreSource.listing(this.action, this.label, {this.category})
      : kind = ExploreSourceKind.listing;

  const ExploreSource._special(this.kind, this.label)
      : action = '',
        category = null;

  static final highlights =
      ExploreSource._special(ExploreSourceKind.highlights, (s) => s.klHighlights);
  static final blog = ExploreSource._special(ExploreSourceKind.blog, (s) => s.blog);

  final ExploreSourceKind kind;
  final String action;
  final String? category;
  final String Function(S s) label;

  /// Unique per request: used for state and cache keys.
  String get id => switch (kind) {
        ExploreSourceKind.listing =>
          category == null ? action : '${action}_$category',
        ExploreSourceKind.highlights => 'highlights',
        ExploreSourceKind.blog => 'blog',
      };
}

/// A sub-category chip under the tabs: one or more [sources] loaded
/// together.
class ExploreChip {
  const ExploreChip(this.id, this.label, this.sources);

  /// Stable id, used to open Explore on this chip (see [ExploreTarget]).
  final String id;
  final String Function(S s) label;
  final List<ExploreSource> sources;

  static const allId = 'all';
}

/// Explore's top tabs, in bar order, with their chips.
///
/// Each chip maps to the backend actions the old category pages used:
/// one chip per old page, and an old page's own sub-tabs (Places Of
/// Worship's Muslim/Buddhist/Hindu/Others, ...) become the chip's sources,
/// whose names show on the cards. A tab with more than one chip also gets
/// an "All" chip combining every source.
enum ExploreTab {
  highlights,
  exploreKl,
  beyondKl,
  medical,
  shop,
  spa,
  stay,
  blog;

  String label(S s) => switch (this) {
        highlights => s.klHighlights,
        exploreKl => s.exploreKL,
        beyondKl => s.beyondKL,
        medical => s.medicalTourism,
        shop => s.shopLikeLocals,
        spa => s.spaTime,
        stay => s.placesToStay,
        blog => s.blog,
      };

  /// The stable English category stored with a place in trips and saved
  /// places: the same labels search uses ("Stay", "Beyond KL", ...).
  String get placeCategory => switch (this) {
        highlights => 'KL Highlights',
        exploreKl => 'Explore KL',
        beyondKl => 'Beyond KL',
        medical => 'Medical Tourism',
        shop => 'Shop',
        spa => 'Spa',
        stay => 'Stay',
        blog => 'Blog',
      };

  /// Analytics name, as `/explore/<tab>`.
  String get routeName => '/explore/$name';

  /// The tab's own chips, without "All".
  List<ExploreChip> get chips => _chips[this]!;

  /// Whether the tab shows a chip row ("All" plus [chips]).
  bool get hasChips => chips.length > 1;

  /// Every source of the tab, in chip order (what "All" loads).
  List<ExploreSource> get allSources =>
      [for (final chip in chips) ...chip.sources];

  /// The chip with [id] ("all" included), or null if the tab has none.
  ExploreChip? chipById(String id) {
    if (id == ExploreChip.allId) return hasChips ? allChip : null;
    for (final chip in chips) {
      if (chip.id == id) return chip;
    }
    return null;
  }

  /// The chip shown when the tab is opened: "All", or the only chip.
  ExploreChip get defaultChip => hasChips ? allChip : chips.single;

  ExploreChip get allChip =>
      ExploreChip(ExploreChip.allId, (s) => s.exploreAll, allSources);
}

/// Where to open Explore: a tab and, optionally, one of its chips
/// ([ExploreChip.id]; null = the tab's default chip).
class ExploreTarget {
  const ExploreTarget(this.tab, {this.chipId});

  final ExploreTab tab;
  final String? chipId;

  @override
  bool operator ==(Object other) =>
      other is ExploreTarget && other.tab == tab && other.chipId == chipId;

  @override
  int get hashCode => Object.hash(tab, chipId);

  @override
  String toString() => 'ExploreTarget(${tab.name}, $chipId)';
}

ExploreSource _l(String action, String Function(S s) label, {String? category}) =>
    ExploreSource.listing(action, label, category: category);

ExploreChip _single(String id, String action, String Function(S s) label) =>
    ExploreChip(id, label, [_l(action, label)]);

final Map<ExploreTab, List<ExploreChip>> _chips = {
  ExploreTab.highlights: [
    ExploreChip('highlights', (s) => s.klHighlights, [ExploreSource.highlights]),
  ],
  // Old hub order (explore_kl_hub.dart).
  ExploreTab.exploreKl: [
    _single('wtd', 'appExploreKL_WTD', (s) => s.whatToDo),
    _single('hs', 'appExploreKL_HS', (s) => s.historicalSites),
    ExploreChip('pwor', (s) => s.placesOfWorship, [
      _l('appExploreKL_PWOR', (s) => s.muslim, category: 'muslim'),
      _l('appExploreKL_PWOR', (s) => s.buddhistTao, category: 'tao'),
      _l('appExploreKL_PWOR', (s) => s.hindu, category: 'hindu'),
      _l('appExploreKL_PWOR', (s) => s.others, category: 'other'),
    ]),
    ExploreChip('wte', (s) => s.whatToEat, [
      _l('appExploreKL_WTE_SF', (s) => s.streetFood),
      _l('appExploreKL_WTE_C', (s) => s.cafes),
      _l('appExploreKL_WTE_R', (s) => s.restaurants),
    ]),
    ExploreChip('nl', (s) => s.nightLife, [
      _l('appExploreKL_NL', (s) => s.nightLife, category: 'nl'),
      _l('appExploreKL_NL', (s) => s.bars, category: 'bars'),
      _l('appExploreKL_NL', (s) => s.nightMarket, category: 'nm'),
    ]),
    _single('kl4k', 'appExploreKL_KL4K', (s) => s.kl4Kids),
    ExploreChip('ss', (s) => s.sightseeing, [
      _l('appExploreKL_SS', (s) => s.mustVisit, category: 'mv'),
      _l('appExploreKL_SS', (s) => s.museums, category: 'mm'),
      _l('appExploreKL_SS', (s) => s.klArtScene, category: 'art'),
    ]),
    _single('parks', 'appExploreKL_P', (s) => s.parks),
  ],
  ExploreTab.beyondKl: [
    _single('i', 'appBeyondKL_i', (s) => s.islands),
    _single('hs', 'appBeyondKL_hs', (s) => s.hillStation),
    _single('w', 'appBeyondKL_w', (s) => s.waterfall),
    _single('h', 'appBeyondKL_h', (s) => s.hiking),
    _single('es', 'appBeyondKL_es', (s) => s.extremeSports),
  ],
  ExploreTab.medical: [
    _single('hc', 'appMedicalT_hc', (s) => s.healthcare),
    _single('dtl', 'appMedicalT_dtl', (s) => s.dental),
    _single('der', 'appMedicalT_der', (s) => s.dermatologist),
    _single('oph', 'appMedicalT_oph', (s) => s.ophthalmologist),
    _single('ps', 'appMedicalT_ps', (s) => s.plasticSurgery),
  ],
  ExploreTab.shop: [_single('shop', 'appShop', (s) => s.shopLikeLocals)],
  ExploreTab.spa: [_single('spa', 'appSpa', (s) => s.spaTime)],
  ExploreTab.stay: [
    _single('top', 'appStay_top', (s) => s.topPlacesToStay),
    _single('h', 'appStay_h', (s) => s.hotels),
    _single('bh', 'appStay_bh', (s) => s.budgetHotels),
    _single('bks', 'appStay_bks', (s) => s.backpackersLodge),
  ],
  ExploreTab.blog: [
    ExploreChip('blog', (s) => s.blog, [ExploreSource.blog]),
  ],
};
