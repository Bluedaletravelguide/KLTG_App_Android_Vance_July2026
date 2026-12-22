// ignore_for_file: constant_identifier_names
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:kltheguide/core/cache/legacy_cache_cleanup.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/core/widgets/skyline_background.dart';
import 'package:kltheguide/theme/app_component_colors.dart';
import 'package:kltheguide/app_routes.dart';
import 'package:kltheguide/blog_page.dart';
import 'package:kltheguide/ebook_page.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/widgets/app_bar_more.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:kltheguide/voucher.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'generated/l10n.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:kltheguide/maps_page.dart';
import 'package:kltheguide/data/services/launch_flow_store.dart';
import 'package:kltheguide/features/onboarding/launch_flow_view_model.dart';
import 'package:kltheguide/features/onboarding/splash_page.dart';
import 'package:kltheguide/features/shell/shell_page.dart';
import 'package:kltheguide/data/services/push_messaging_service.dart';
import 'package:kltheguide/features/events/weekly_events_view_model.dart';
import 'package:kltheguide/features/notifications/push_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kltheguide/theme/app_theme.dart';
import 'package:kltheguide/services/url_service.dart';
import 'package:kltheguide/services/locale_service.dart';
import 'package:kltheguide/services/theme_service.dart';
import 'package:kltheguide/services/accent_color_service.dart';
import 'package:kltheguide/services/preferences_service.dart';
import 'package:kltheguide/settings_page.dart';
import 'package:kltheguide/widgets/purchase_book_popup.dart';
import 'package:kltheguide/constants/app_config.dart';
import 'package:kltheguide/services/api_service.dart';
import 'package:kltheguide/services/ad_coordinator.dart';
import 'package:kltheguide/services/app_open_ad_manager.dart';
import 'package:kltheguide/services/interstitial_ad_manager.dart';
import 'package:kltheguide/widgets/ad_overlap.dart';
import 'package:kltheguide/widgets/kl_logo.dart';
import 'package:kltheguide/data/data_providers.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:kltheguide/data/services/sign_in_method_store.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/trip/trip_view_model.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:provider/provider.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // pdfrx: sets Pdfrx.getCacheDirectory (and asset loading) before any PDF
  // is opened; PdfDocument.openCustom/openFile need it.
  pdfrxFlutterInitialize();
  // Starts the 60s no-interstitial window. The AdMob SDK itself is
  // initialized after the consent check (see AdCoordinator.initialize below).
  AdCoordinator.instance.markAppLaunch();
  CachedNetworkImage.logLevel = CacheManagerLogLevel.debug;

  // Firebase (Analytics only for now). Collection is off until UMP consent
  // is known: see AnalyticsService.applyConsent below.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final analytics = AnalyticsService(FirebaseAnalytics.instance);

  // After the native splash. First launch: "Begin your KL journey" ->
  // Onboarding -> Sign In; later launches go straight to the shell (Sign
  // In once after an update from the old app or a log out).
  final launchFlowStore = LaunchFlowStore();
  final launchFlow = await LaunchFlowViewModel.load(launchFlowStore);

  // Push (FCM): data-only messages that arrive while the app is in the
  // background or closed are shown by this handler. Subscribing to the
  // weekly events topic, the permission prompt and taps are handled by
  // PushViewModel (never during the first-launch flow).
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  await FlutterDownloader.initialize(debug: true, ignoreSsl: true);

  final savedLocale = await LocaleService.loadSavedLocale();
  final savedThemeMode = await ThemeService.loadSavedThemeMode();
  final savedAccentPreset = await AccentColorService.loadSavedAccentPreset();

  runApp(MultiProvider(
    // ApiClient and repositories for the MVVM data layer (lazy: nothing is
    // created until a view model reads it), then app-wide view models.
    providers: [
      ...buildDataProviders(analytics: analytics),
      ChangeNotifierProvider<LaunchFlowViewModel>.value(value: launchFlow),
      // Not lazy: created at launch so the saved-session check runs once.
      ChangeNotifierProvider<AuthViewModel>(
        create: (context) =>
            AuthViewModel(
          context.read(),
          analytics: analytics,
          methodStore: SignInMethodStore(),
          launchFlowStore: launchFlowStore,
        )..checkSession(),
        lazy: false,
      ),
      // Not lazy: keeps the weekly events push topic in step with the
      // session, and catches the notification tap that launched the app.
      ChangeNotifierProvider<PushViewModel>(
        create: (context) => PushViewModel(
          repository: context.read(),
          auth: context.read<AuthViewModel>(),
        )..init(),
        lazy: false,
      ),
      // This week's free events (members) or their count (guests): Home
      // and the All events page.
      ChangeNotifierProvider<WeeklyEventsViewModel>(
        create: (context) => WeeklyEventsViewModel(
          repository: context.read(),
          auth: context.read<AuthViewModel>(),
        )..init(),
      ),
      // Not lazy: loads the trip and reschedules its saved reminders at
      // launch; My Trip and Place Detail share it.
      ChangeNotifierProvider<TripViewModel>(
        create: (context) => TripViewModel(
          repository: context.read(),
          reminders: context.read(),
        )..init(),
        lazy: false,
      ),
    ],
    child: MyApp(
      initialLocale: savedLocale,
      initialThemeMode: savedThemeMode,
      initialAccentPreset: savedAccentPreset,
      showOnboarding: launchFlow.isFirstLaunch,
      analyticsObserver: analytics.observer,
    ),
  ));

  // UMP consent (form only if the user's region needs it), then
  // MobileAds.initialize(), then the admobrandomswitch remote switch. The ad
  // managers and banners wait for it before loading anything. Runs after
  // runApp so the consent form shows over the app, without delaying it.
  InterstitialAdManager.instance.start();
  AppOpenAdManager.instance.start();
  AdCoordinator.instance.initialize();
  // Analytics follows the same UMP choice as ads.
  AdCoordinator.instance.consentGathered.then((_) => analytics.applyConsent());

  // One-off: delete the old default image/PDF cache, after the first frame
  // so launch isn't delayed. Not awaited; errors are swallowed inside.
  WidgetsBinding.instance
      .addPostFrameCallback((_) => LegacyCacheCleanup.run());
}

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.initialLocale,
    this.initialThemeMode,
    this.initialAccentPreset,
    this.showOnboarding = false,
    this.analyticsObserver,
  });

  final Locale? initialLocale;
  final ThemeMode? initialThemeMode;
  final AccentPreset? initialAccentPreset;

  /// First launch: start on "Begin your KL journey" (then onboarding and
  /// Sign In) instead of the shell.
  final bool showOnboarding;

  /// Logs a `screen_view` for every named route.
  final NavigatorObserver? analyticsObserver;

  static void setLocale(BuildContext context, Locale newLocale) {
    _MyAppState? state = context.findAncestorStateOfType<_MyAppState>();
    state?.changeLocale(newLocale);
  }

  static void setThemeMode(BuildContext context, ThemeMode newMode) {
    _MyAppState? state = context.findAncestorStateOfType<_MyAppState>();
    state?.changeThemeMode(newMode);
  }

  static ThemeMode themeModeOf(BuildContext context) {
    _MyAppState? state = context.findAncestorStateOfType<_MyAppState>();
    return state?._themeMode ?? ThemeMode.system;
  }

  static void setAccentColor(BuildContext context, AccentPreset preset) {
    _MyAppState? state = context.findAncestorStateOfType<_MyAppState>();
    state?.changeAccentColor(preset);
  }

  static AccentPreset accentColorOf(BuildContext context) {
    _MyAppState? state = context.findAncestorStateOfType<_MyAppState>();
    return state?._accentPreset ?? AccentPreset.blue;
  }

  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale? _locale;
  ThemeMode _themeMode = ThemeMode.system;
  AccentPreset _accentPreset = AccentPreset.blue;
  // Physical-copy popup on every page the user opens (see
  // purchase_book_popup.dart for when it's skipped).
  final PurchaseBookPopupObserver _purchasePopupObserver =
      PurchaseBookPopupObserver(
    frequency: PurchasePopupFrequency.oncePerPageVisit,
  );

  @override
  void initState() {
    super.initState();
    _locale = widget.initialLocale;
    _themeMode = widget.initialThemeMode ?? ThemeMode.system;
    _accentPreset = widget.initialAccentPreset ?? AccentPreset.blue;
  }

  @override
  void dispose() {
    InterstitialAdManager.instance.dispose();
    AppOpenAdManager.instance.dispose();
    super.dispose();
  }

  void changeLocale(Locale locale) {
    setState(() {
      _locale = locale;
    });
    LocaleService.saveLocale(locale);
  }

  void changeThemeMode(ThemeMode mode) {
    setState(() {
      _themeMode = mode;
    });
    ThemeService.saveThemeMode(mode);
  }

  void changeAccentColor(AccentPreset preset) {
    setState(() {
      _accentPreset = preset;
    });
    AccentColorService.saveAccentPreset(preset);
  }

  @override
  Widget build(BuildContext context) {
    return AccentScope(
      preset: _accentPreset,
      child: MaterialApp(
        title: 'KL The Guide',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: _themeMode,
        locale: _locale,
        supportedLocales: S.delegate.supportedLocales,
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        // home: const Scaffold(body: SkylineBackground()),
        // The native splash stays only until this first frame (no extra
        // delay). First launch: "Begin your KL journey" -> Onboarding ->
        // shell, which shows Sign In once when due (see FirstLaunchSignIn).
        // Otherwise straight to the 5-tab shell.
        // (MyHomePage below is the old main screen, kept until cleanup.)
        home: widget.showOnboarding
            ? const SplashPage()
            : const ShellPage(),
        routes: appRoutes,
        // Re-checks that floating buttons never cover an AdMob banner
        // whenever anything scrolls or resizes (see ad_overlap.dart).
        builder: (context, child) =>
            AdOverlapScope(child: child ?? const SizedBox.shrink()),
        // App-wide "Purchase the Book" popup (see purchase_book_popup.dart).
        // AdCoordinator's observer tracks dialogs / the purchase flow so ads
        // never cover them.
        navigatorObservers: [
          _purchasePopupObserver,
          AdCoordinator.instance.routeObserver,
          if (widget.analyticsObserver != null) widget.analyticsObserver!,
        ],
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> with WidgetsBindingObserver {
  int currentPageIndex = 0;

  /// Bumped on every tab switch, so a pending physical-copy popup for a tab
  /// the user has already left is dropped.
  int _tabVisit = 0;

  /// Home tab's scroll position: the AppBar logo scrolls it back to the top,
  /// and the AppBar shows a divider once it's scrolled.
  final ScrollController _homeScrollController = ScrollController();
  bool _homeScrolled = false;

  void _onHomeScroll() {
    final scrolled = _homeScrollController.hasClients &&
        _homeScrollController.offset > 0;
    if (scrolled != _homeScrolled) setState(() => _homeScrolled = scrolled);
  }

  void _scrollHomeToTop() {
    if (!_homeScrollController.hasClients) return;
    _homeScrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
    );
  }

  final String desiredVersion = '1.5.0';

  DateTime? currentBackPressTime;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _homeScrollController.addListener(_onHomeScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkVersionAndShowDialog();
      _showLaunchPopups();
    });
  }

  // Launch popups, one at a time: the physical-copy popup (only while
  // AppConfig.enableBookPopup is on), then — only if new vouchers were
  // added — the voucher popup, so they never stack. With the book popup
  // off, the voucher popup shows directly.
  Future<void> _showLaunchPopups() async {
    if (AppConfig.enableBookPopup) {
      await PurchaseBookDialog.showForVisit(
        context,
        stillVisible: () => mounted,
      );
    }
    if (mounted) await _checkAndShowVoucherPopup();
  }

  Future<void> _checkAndShowVoucherPopup() async {
    try {
      if (!await PreferencesService.getShowPromoPopups()) return;

      final vouchers = await fetchVouchers();
      final currentIds = vouchers.map((v) => v.voucher).toSet();

      final prefs = await SharedPreferences.getInstance();
      final seenIds = (prefs.getStringList('seen_voucher_ids') ?? []).toSet();
      final hasNewVoucher = currentIds.difference(seenIds).isNotEmpty;

      await prefs.setStringList('seen_voucher_ids', currentIds.toList());

      // Only pop up if we've checked before (skip the very first launch) and
      // a voucher genuinely wasn't in the last-seen set.
      if (hasNewVoucher && seenIds.isNotEmpty && mounted) {
        _showVoucherPopup();
      }
    } catch (_) {
      // Couldn't verify vouchers right now; skip the popup rather than
      // risk showing it (or not) incorrectly.
    }
  }

  void _showVoucherPopup() {
    final palette = HomePalette.of(context);
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: palette.card,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: palette.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.local_offer,
                  color: palette.accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'New Vouchers Available!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: palette.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            'New vouchers have been added. Check them out!',
            style: TextStyle(fontSize: 15, color: palette.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Cancel',
                style: TextStyle(color: palette.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _navigateToVoucherScreen();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: palette.accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: const Text('View'),
            ),
          ],
        );
      },
    );
  }

  void _navigateToVoucherScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const VoucherScreen()),
    );
  }

  Future<void> _checkVersionAndShowDialog() async {
    if (Platform.isAndroid) {
      try {
        AppUpdateInfo updateInfo = await InAppUpdate.checkForUpdate();
        if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
          if (updateInfo.immediateUpdateAllowed) {
            InAppUpdate.performImmediateUpdate();
          } else if (updateInfo.flexibleUpdateAllowed) {
            InAppUpdate.startFlexibleUpdate().then((_) {
              InAppUpdate.completeFlexibleUpdate();
            });
          }
        }
      } catch (e) {
        print("Error checking for updates: $e");
      }
    }

    final packageInfo = await PackageInfo.fromPlatform();
    final currentVersion = packageInfo.version;
    final currentBuildNumber = packageInfo.buildNumber;

    final desiredVersionAndBuild = await _fetchDesiredVersionAndBuild();
    final String desiredVersion = desiredVersionAndBuild['version']!;
    final String desiredBuildNumber = desiredVersionAndBuild['buildNumber']!;

    if (_isUpdateRequired(currentVersion, desiredVersion, currentBuildNumber,
        desiredBuildNumber)) {
      _showUpdateDialog(context);
    }
  }

  Future<Map<String, String>> _fetchDesiredVersionAndBuild() async {
    final jsonData = await fetchAdsSettings();
    return {
      'version': jsonData['desiredVersion'],
      'buildNumber': jsonData['desiredBuildNumber'],
    };
  }

  bool _isUpdateRequired(String currentVersion, String desiredVersion,
      String currentBuildNumber, String desiredBuildNumber) {
    List<int> currentVersionParts =
        currentVersion.split('.').map(int.parse).toList();
    List<int> desiredVersionParts =
        desiredVersion.split('.').map(int.parse).toList();

    for (int i = 0; i < currentVersionParts.length; i++) {
      if (currentVersionParts[i] < desiredVersionParts[i]) {
        return true;
      } else if (currentVersionParts[i] > desiredVersionParts[i]) {
        return false;
      }
    }

    return int.parse(currentBuildNumber) < int.parse(desiredBuildNumber);
  }

  @override
  void dispose() {
    _homeScrollController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      currentBackPressTime = null;
    }
  }

  void _showUpdateDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.system_update,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Update Required',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: const Text(
            'A new version of the app is available. Please update to enjoy new features of the app.',
            style: TextStyle(fontSize: 15),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Update Later',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                UrlService.launchURL(
                    'https://play.google.com/store/apps/details?id=my.com.kltheguide&hl=en&gl=US');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: const Text('Update Now'),
            ),
          ],
        );
      },
    );
  }

  Future<bool> _onWillPop() async {
    final now = DateTime.now();
    if (currentBackPressTime == null ||
        now.difference(currentBackPressTime!) > Duration(seconds: 2)) {
      currentBackPressTime = now;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.info_outline, color: Colors.white),
              SizedBox(width: 12),
              Text('Press back again to exit'),
            ],
          ),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return false;
    }
    return true;
  }

  BoxDecoration? _navTopBorder(BuildContext context) {
    final color =
        Theme.of(context).extension<AppComponentColors>()!.navTopBorder;
    if (color == null) return null;
    return BoxDecoration(border: Border(top: BorderSide(color: color)));
  }

  @override
  Widget build(BuildContext context) {
    // One minimal bar for every tab: the KL The Guide logo on the left,
    // settings and more on the right. Each tab's body renders its own title.
    final homePalette = HomePalette.of(context);

    // Responsive AppBar logo: 44 in landscape, 56 on narrow phones (<360),
    // 64 otherwise. The bar is the logo + 16 (KlLogo's 8px top/bottom
    // padding), so the logo is never shrunk or clipped.
    final size = MediaQuery.of(context).size;
    final isLandscape = size.width > size.height;
    final logoHeight = isLandscape
        ? 44.0
        : (size.width < 360 ? 56.0 : 64.0);
    final barHeight = logoHeight + 16;

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          // Same colour as the page; no shadow. On Home, a subtle 1px
          // divider appears once the page is scrolled.
          backgroundColor: homePalette.background,
          iconTheme: IconThemeData(color: homePalette.accent),
          elevation: 0,
          shape: currentPageIndex == 0 && _homeScrolled
              ? Border(
                  bottom: BorderSide(
                    color: Theme.of(context)
                        .extension<AppComponentColors>()!
                        .appBarDivider,
                  ),
                )
              : null,
          // Logo on the left on every tab. On Home, tapping it scrolls Home
          // to the top; on the other tabs it is just the logo.
          // Bar sized to the logo (aspect ratio kept); AppBar centers the
          // logo vertically with the action icons.
          toolbarHeight: barHeight,
          titleSpacing: 12,
          title: currentPageIndex == 0
              ? KlLogo(
                  height: logoHeight,
                  onTap: _scrollHomeToTop,
                  tapHint: 'Scroll to top',
                )
              : KlLogo(height: logoHeight),
          actions: <Widget>[
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              color: homePalette.accent,
              tooltip: S.of(context).settings,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsPage()),
              ),
            ),
            AppBarMore(iconColor: homePalette.accent),
          ],
        ),
        // Colors come from AppTheme.navigationBarTheme. The optional 1px top
        // border (dark mode only) comes from AppComponentColors and is a
        // foreground decoration so it doesn't change the bar's height.
        bottomNavigationBar: Container(
          foregroundDecoration: _navTopBorder(context),
          child: NavigationBar(
            onDestinationSelected: (int index) {
              if (index == currentPageIndex) return; // re-tap, not a visit
              // Natural break: interstitial first if one is due (it is
              // skipped instantly if not), then switch tabs.
              InterstitialAdManager.instance.showThen(context, () {
                if (!mounted) return;
                setState(() {
                  currentPageIndex = index;
                  // Home is rebuilt at the top when you come back to it.
                  _homeScrolled = false;
                });
                if (!AppConfig.enableBookPopup) return;
                // Physical-copy popup on every tab visit (option 1).
                final visit = ++_tabVisit;
                PurchaseBookDialog.showForVisit(
                  context,
                  stillVisible: () =>
                      mounted &&
                      visit == _tabVisit &&
                      currentPageIndex == index,
                );
              });
            },
            selectedIndex: currentPageIndex,
            destinations: <Widget>[
              NavigationDestination(
                selectedIcon: Icon(Icons.home),
                icon: Icon(Icons.home_outlined),
                label: S.of(context).home,
              ),
              NavigationDestination(
                selectedIcon: Icon(Icons.article),
                icon: Icon(Icons.article_outlined),
                label: S.of(context).blog,
              ),
              NavigationDestination(
                selectedIcon: Icon(Icons.map),
                icon: Icon(Icons.map_outlined),
                // If you want i18n later, add a `maps` key to your ARB files; for now, literal is fine:
                label: 'Maps',
              ),
              NavigationDestination(
                selectedIcon: Icon(Icons.menu_book),
                icon: Icon(Icons.menu_book_outlined),
                label: S.of(context).ebook,
              ),
              NavigationDestination(
                selectedIcon: Icon(Icons.discount),
                icon: Icon(Icons.discount_outlined),
                label: S.of(context).Contest,
              ),
            ],
          ),
        ),
        body: [
          HomeScreenV2(scrollController: _homeScrollController),
          const BlogListScreen(),
          const MapsPage(),
          Ebook(),
          const VoucherScreen(),
        ][currentPageIndex],
      ),
    );
  }

}
