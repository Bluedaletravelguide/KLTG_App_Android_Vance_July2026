import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/data/models/ebook_item.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/ebook_page.dart';
import 'package:kltheguide/features/auth/auth_flow.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/events/event_detail_page.dart';
import 'package:kltheguide/features/events/events_list_page.dart';
import 'package:kltheguide/features/events/weekly_events_view_model.dart';
import 'package:kltheguide/features/events/widgets/event_widgets.dart';
import 'package:kltheguide/features/explore/explore_category.dart';
import 'package:kltheguide/features/home/guest_home_view.dart';
import 'package:kltheguide/features/home/home_greeting.dart';
import 'package:kltheguide/features/home/home_view_model.dart';
import 'package:kltheguide/features/home/widgets/home_banner_strip.dart';
import 'package:kltheguide/features/home/widgets/home_header.dart';
import 'package:kltheguide/features/home/widgets/home_sections.dart';
import 'package:kltheguide/features/home/widgets/passport_card.dart';
import 'package:kltheguide/features/home/widgets/verify_email_banner.dart';
import 'package:kltheguide/features/shell/shell_tab.dart';
import 'package:kltheguide/features/shell/shell_view_model.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/search_page.dart';
import 'package:kltheguide/services/interstitial_ad_manager.dart';
import 'package:kltheguide/widgets/app_banner_ad.dart';
import 'package:provider/provider.dart';

/// Features shown on Home only once they exist.
abstract final class HomeFeatures {
  /// "Suggested plans" (design section 5b): no plans data yet.
  static const bool suggestedPlans = false;
}

/// The Home tab: the member layout (design:
/// docs/design/home/07_home_member.html), or [GuestHomeView] for guests.
class HomePage extends StatelessWidget {
  const HomePage({super.key, this.scrollController});

  /// Lets the shell scroll Home to the top when its tab is tapped again.
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => HomeViewModel(
        home: context.read(),
        ebooks: context.read(),
        content: context.read(),
        analytics: context.read<AnalyticsService>(),
      )..load(),
      // Guests get their own layout; a sign-in switches to the member
      // layout as soon as AuthViewModel reports it.
      child: _HomeVisitTracker(
        child: Builder(
          builder: (context) {
            final isGuest =
                context.select<AuthViewModel, bool>((auth) => auth.isGuest);
            if (isGuest) {
              // The guest hero runs under the status bar.
              return GuestHomeView(
                scrollController: scrollController,
                onSearch: (query) => _HomeView.openSearch(context, query),
              );
            }
            return SafeArea(
              bottom: false,
              child: _HomeView(scrollController: scrollController),
            );
          },
        ),
      ),
    );
  }
}

/// Tells [HomeViewModel] when a new Home visit starts, so banner
/// impressions are counted at most once per visit.
///
/// Home's tickers are off while another tab is showing (the shell's
/// TickerMode) or a page is pushed over Home (the navigator keeps covered
/// routes offstage with tickers off), so tickers coming back on means Home
/// is shown again. The first visit starts with the view model itself.
/// This sits above the carousel because the list may dispose the carousel
/// while it's scrolled away.
class _HomeVisitTracker extends StatefulWidget {
  const _HomeVisitTracker({required this.child});

  final Widget child;

  @override
  State<_HomeVisitTracker> createState() => _HomeVisitTrackerState();
}

class _HomeVisitTrackerState extends State<_HomeVisitTracker> {
  bool? _shown;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shown = TickerMode.valuesOf(context).enabled;
    if (shown && _shown == false) context.read<HomeViewModel>().startVisit();
    _shown = shown;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _HomeView extends StatelessWidget {
  const _HomeView({this.scrollController});

  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    final events = context.watch<WeeklyEventsViewModel>();
    final auth = context.watch<AuthViewModel>();
    final s = S.of(context);

    final firstName = auth.isAuthenticated ? auth.member?.firstName : null;

    void openExplore(ExploreCategory category) =>
        context.read<ShellViewModel>().openExplore(category);

    final highlightTitles = [s.klAtAGlance, s.gettingAroundKL, s.travelTips];
    const highlightKeys = ['glance', 'getaround', 'traveltips'];

    const gap = SizedBox(height: AppSpacing.section);

    return RefreshIndicator(
      onRefresh: () => Future.wait([vm.load(), events.refresh()]),
      child: ListView(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 96), // clear of the FAB
        children: [
          HomeHeader(
            greeting: homeGreeting(s, vm.dayPeriod, firstName: firstName),
            weather: vm.weather,
            onSearch: (query) => openSearch(context, query),
          ),
          const SizedBox(height: AppSpacing.lg),
          const VerifyEmailBanner(),
          HomeBannerStrip(
            banners: vm.banners,
            onShown: vm.bannerShown,
            onTapped: vm.bannerTapped,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (auth.isAuthenticated)
            PassportCard.member(
              // No passport data in the API yet: real zeros, not samples.
              summary: PassportSummary.empty,
              onOpen: () =>
                  context.read<ShellViewModel>().switchTo(ShellTab.passport),
            )
          else
            PassportCard.guest(onSignUp: () => showSignIn(context)),
          gap,
          HomeWeeklyEventsSection(
            vm: events,
            onOpen: (event) =>
                Navigator.of(context).push(EventDetailPage.route(event)),
            onSeeAll: () => Navigator.of(context).push(EventsListPage.route()),
          ),
          gap,
          HomeLatestEbookCard(
            status: vm.ebookStatus,
            ebook: vm.latestEbook,
            onRead: (ebook) => _openEbook(context, ebook),
          ),
          gap,
          HomeCategoryGrid(onOpen: openExplore),
          if (HomeFeatures.suggestedPlans) ...[
            gap,
            HomeSuggestedPlansSection(plans: const [], onSeeAll: () {}),
          ],
          gap,
          const HomeQuizCard(),
          gap,
          HomeHighlightsSection(
            title: 'KL Highlights',
            highlights: [
              for (var i = 0; i < highlightKeys.length; i++)
                HomeHighlight(
                  title: highlightTitles[i],
                  image: vm.highlightImages[highlightKeys[i]] ?? '',
                  onTap: () => pushNamedWithAd(context, '/highlights-$i',
                      arguments: {'index': i, 'titles': highlightTitles}),
                ),
            ],
          ),
          // gap,
          // HomeInsiderPicksSection(
          //   status: vm.picksStatus,
          //   picks: vm.insiderPicks,
          //   titleOf: (pick) =>
          //       pick.category?.label(context) ?? pick.titleKey,
          //   onOpen: (pick) => openExplore(pick.category!),
          //   onSeeAll: () => openExplore(ExploreCategory.exploreKl),
          // ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.page),
            child: AppBannerAd(),
          ),
        ],
      ),
    );
  }

  static void openSearch(BuildContext context, String query) {
    Navigator.of(context).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: '/search'),
        builder: (_) => SearchPage(initialQuery: query.isEmpty ? null : query),
      ),
    );
  }

  void _openEbook(BuildContext context, EbookItem ebook) {
    pushWithAd(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: '/ebook-reader'),
        builder: (_) =>
            PdfViewerPage(pdfUrl: ebook.pdfUrl, pdfTitle: ebook.title),
      ),
    );
  }
}
