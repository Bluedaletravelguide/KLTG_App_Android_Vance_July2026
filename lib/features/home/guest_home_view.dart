import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/features/auth/auth_flow.dart';
import 'package:kltheguide/features/events/weekly_events_view_model.dart';
import 'package:kltheguide/features/events/widgets/event_widgets.dart';
import 'package:kltheguide/features/explore/explore_category.dart';
import 'package:kltheguide/features/home/home_greeting.dart';
import 'package:kltheguide/features/home/home_view_model.dart';
import 'package:kltheguide/features/home/widgets/guest_home_sections.dart';
import 'package:kltheguide/features/home/widgets/home_banner_strip.dart';
import 'package:kltheguide/features/shell/shell_tab.dart';
import 'package:kltheguide/features/shell/shell_view_model.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:provider/provider.dart';

/// Home for guests (design: docs/design/home/06_home_guest.html): skyline
/// hero with search, the banner carousel, the membership card, the locked
/// free events card, the free and members-only preview grid and the e-book
/// card.
///
/// Shown while `AuthViewModel.status` is guest; once a sign-in succeeds
/// `HomePage` switches to the member layout by itself.
class GuestHomeView extends StatelessWidget {
  const GuestHomeView({
    super.key,
    this.scrollController,
    required this.onSearch,
  });

  final ScrollController? scrollController;

  /// Opens search with the typed query (may be empty).
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    final events = context.watch<WeeklyEventsViewModel>();
    final s = S.of(context);
    final shell = context.read<ShellViewModel>();

    // Every sign-in entry point opens the Sign In screen.
    void signIn() => showSignIn(context);

    const gap = SizedBox(height: AppSpacing.section);

    // Light status bar icons over the dark hero.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: RefreshIndicator(
        onRefresh: () => Future.wait([vm.load(), events.refresh()]),
        // Below the status bar, not over it.
        edgeOffset: MediaQuery.paddingOf(context).top,
        child: ListView(
          controller: scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 96), // clear of the FAB
          children: [
            GuestHero(
              greeting:
                  homeGreeting(s, vm.dayPeriod, firstName: s.guestExplorerName),
              weather: vm.weather,
              onSearch: onSearch,
            ),
            const SizedBox(height: AppSpacing.lg),
            // Paid client banners: not in the guest design, kept below the
            // hero (hidden when there are none).
            HomeBannerStrip(
              banners: vm.banners,
              onShown: vm.bannerShown,
              onTapped: vm.bannerTapped,
            ),
            const SizedBox(height: AppSpacing.sm),
            GuestPassportCard(onSignIn: signIn),
            gap,
            // This week's free events, locked: signing in swaps Home to the
            // member layout with the real row.
            GuestEventsLockedCard(count: events.guestCount, onSignIn: signIn),
            gap,
            GuestPreviewGrid(items: [
              GuestPreviewItem(
                icon: Icons.explore,
                title: s.exploreKL,
                status: s.guestOpenForGuests,
                locked: false,
                onTap: () => shell.openExplore(ExploreCategory.exploreKl),
              ),
              GuestPreviewItem(
                icon: Icons.quiz,
                title: s.guestDailyQuiz,
                // The quiz isn't built yet, for members either.
                status: s.profileComingSoon,
                locked: true,
                accent: true,
                onTap: signIn,
              ),
              // E-books are free for everyone: open, not locked.
              GuestPreviewItem(
                icon: Icons.menu_book,
                title: s.ebook,
                status: s.guestOpenForGuests,
                locked: false,
                onTap: () => shell.switchTo(ShellTab.ebook),
              ),
              GuestPreviewItem(
                icon: Icons.redeem,
                title: s.vouchers,
                status: s.guestSignInToUnlock,
                locked: true,
                accent: true,
                onTap: signIn,
              ),
            ]),
            gap,
            GuestEbookCard(
              coverUrl: vm.latestEbook?.image ?? '',
              onOpen: () => shell.switchTo(ShellTab.ebook),
            ),
          ],
        ),
      ),
    );
  }
}
