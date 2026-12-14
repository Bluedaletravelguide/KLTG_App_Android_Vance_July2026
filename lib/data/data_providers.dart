import 'package:kltheguide/data/repositories/app_settings_repository.dart';
import 'package:kltheguide/data/repositories/auth_repository.dart';
import 'package:kltheguide/data/repositories/blog_repository.dart';
import 'package:kltheguide/data/repositories/content_repository.dart';
import 'package:kltheguide/data/repositories/currency_repository.dart';
import 'package:kltheguide/data/repositories/ebook_repository.dart';
import 'package:kltheguide/data/repositories/event_repository.dart';
import 'package:kltheguide/data/repositories/home_repository.dart';
import 'package:kltheguide/data/repositories/order_repository.dart';
import 'package:kltheguide/data/repositories/place_repository.dart';
import 'package:kltheguide/data/repositories/travel_buddy_repository.dart';
import 'package:kltheguide/data/repositories/voucher_repository.dart';
import 'package:kltheguide/data/repositories/weather_repository.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/data/services/api_client.dart';
import 'package:kltheguide/data/services/response_cache.dart';
import 'package:kltheguide/data/services/token_storage.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

/// The data layer, for the `MultiProvider` at the root of the app: the
/// [ApiClient], the [ResponseCache] and every repository. All are lazy, so
/// nothing is created until a view model first reads it.
///
/// View models get them with `context.read<PlaceRepository>()`.
///
/// [analytics] is created in `main()` (it is needed there for the
/// navigator observer and the consent check) and shared as-is.
List<SingleChildWidget> buildDataProviders({
  required AnalyticsService analytics,
}) =>
    [
      Provider<AnalyticsService>.value(value: analytics),
      Provider<ApiClient>(
        create: (_) => ApiClient(),
        dispose: (_, client) => client.close(),
      ),
      Provider<ResponseCache>(
        create: (_) => ResponseCache(),
        dispose: (_, cache) => cache.dispose(),
      ),
      Provider<TokenStorage>(create: (_) => TokenStorage()),
      Provider<AuthRepository>(
        create: (context) => AuthRepository(
          apiClient: context.read(),
          tokenStorage: context.read(),
        ),
        dispose: (_, repository) => repository.dispose(),
      ),
      Provider<PlaceRepository>(
        create: (context) => PlaceRepository(
          apiClient: context.read(),
          cache: context.read(),
        ),
      ),
      Provider<ContentRepository>(
        create: (context) => ContentRepository(
          apiClient: context.read(),
          cache: context.read(),
        ),
      ),
      Provider<VoucherRepository>(
        create: (context) => VoucherRepository(apiClient: context.read()),
      ),
      Provider<OrderRepository>(
        create: (context) => OrderRepository(apiClient: context.read()),
      ),
      Provider<TravelBuddyRepository>(
        create: (context) => TravelBuddyRepository(
          apiClient: context.read(),
          cache: context.read(),
        ),
      ),
      Provider<AppSettingsRepository>(
        create: (context) => AppSettingsRepository(apiClient: context.read()),
      ),
      Provider<BlogRepository>(
        create: (context) => BlogRepository(
          apiClient: context.read(),
          cache: context.read(),
        ),
      ),
      Provider<WeatherRepository>(
        create: (context) => WeatherRepository(apiClient: context.read()),
      ),
      Provider<CurrencyRepository>(
        create: (context) => CurrencyRepository(apiClient: context.read()),
      ),
      Provider<EventRepository>(
        create: (context) => EventRepository(
          apiClient: context.read(),
          cache: context.read(),
        ),
      ),
      Provider<EbookRepository>(
        create: (context) => EbookRepository(
          apiClient: context.read(),
          cache: context.read(),
        ),
      ),
      Provider<HomeRepository>(
        create: (context) => HomeRepository(
          apiClient: context.read(),
          cache: context.read(),
          content: context.read(),
        ),
      ),
    ];
