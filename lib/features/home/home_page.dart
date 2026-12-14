import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/data/models/ebook_item.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/ebook_page.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/auth/sign_in_prompt.dart';
import 'package:kltheguide/features/explore/explore_category.dart';
import 'package:kltheguide/features/home/home_greeting.dart';
import 'package:kltheguide/features/home/home_view_model.dart';
import 'package:kltheguide/features/home/widgets/home_banner_strip.dart';
import 'package:kltheguide/features/home/widgets/home_header.dart';
import 'package:kltheguide/features/home/widgets/home_sections.dart';
import 'package:kltheguide/features/home/widgets/passport_card.dart';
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

/// The Home tab (design: docs/design/home/07_home_member.html).
class HomePage extends StatelessWidget {
  const HomePage({super.key, this.scrollController});

  /// Lets the shell scroll Home to the top when its tab is tapped again.
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => HomeViewModel(
        home: context.read(),
        events: context.read(),
        ebooks: context.read(),
        content: context.read(),
        analytics: context.read<AnalyticsService>(),
      )..load(),
      child: _HomeView(scrollController: scrollController),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView({this.scrollController});

  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    final auth = context.watch<AuthViewModel>();
    final s = S.of(context);

    final firstName =
        auth.isAuthenticated ? auth.member?.firstName : null;

    void openExplore(ExploreCategory category) =>
        context.read<ShellViewModel>().openExplore(category);

    final highlightTitles = [s.klAtAGlance, s.gettingAroundKL, s.travelTips];
    const highlightKeys = ['glance', 'getaround', 'traveltips'];

    const gap = SizedBox(height: AppSpacing.section);

    return RefreshIndicator(
      onRefresh: vm.load,
      child: ListView(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 96), // clear of the FAB
        children: [
          HomeHeader(
            greeting: homeGreeting(s, vm.dayPeriod, firstName: firstName),
            weather: vm.weather,
            onSearch: (query) => _openSearch(context, query),
          ),
          const SizedBox(height: AppSpacing.lg),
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
            PassportCard.guest(onSignUp: () => showSignInPrompt(context)),
          gap,
          HomeEventsSection(
            status: vm.eventsStatus,
            events: vm.eventsThisWeek,
            onOpen: (event) => showEventSheet(context, event),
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
          gap,
          HomeInsiderPicksSection(
            status: vm.picksStatus,
            picks: vm.insiderPicks,
            titleOf: (pick) =>
                pick.category?.label(context) ?? pick.titleKey,
            onOpen: (pick) => openExplore(pick.category!),
            onSeeAll: () => openExplore(ExploreCategory.exploreKl),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.page),
            child: AppBannerAd(),
          ),
        ],
      ),
    );
  }

  void _openSearch(BuildContext context, String query) {
    Navigator.of(context).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: '/search'),
        builder: (_) =>
            SearchPage(initialQuery: query.isEmpty ? null : query),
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
