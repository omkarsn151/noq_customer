import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:noq/core/auth/auth_session.dart';
import 'package:noq/core/services/notifications/push_message_handler.dart';
import 'package:noq/core/services/notifications/push_token_service.dart';
import 'package:noq/core/services/secure_storage_service.dart';
import 'package:noq/features/notifications/bloc/notifications_event.dart';
import 'package:noq/features/notifications/bloc/notifications_bloc.dart';
import 'package:noq/features/notifications/bloc/unread_badge_cubit.dart';
import 'package:noq/features/notifications/repository/notifications_repository.dart';
import 'package:sizer/sizer.dart';
import 'package:noq/core/router/app_router.dart';
import 'package:noq/core/themes/app_theme.dart';
import 'package:noq/features/auth/register/bloc/register_bloc.dart';
import 'package:noq/features/auth/register/repository/register_repository.dart';
import 'package:noq/features/auth/request_otp/bloc/request_otp_bloc.dart';
import 'package:noq/features/auth/request_otp/repository/request_otp_repository.dart';
import 'package:noq/features/auth/verify_otp/bloc/verify_otp_bloc.dart';
import 'package:noq/features/auth/verify_otp/reopsitory/verify_otp_repository.dart';
import 'package:noq/features/booking_detials/bloc/booking_details_bloc.dart';
import 'package:noq/features/booking_detials/repository/booking_details_repository.dart';
import 'package:noq/features/bookings/bloc/bookings_bloc.dart';
import 'package:noq/features/bookings/bloc/cancel_booking_bloc.dart';
import 'package:noq/features/bookings/repository/bookings_repository.dart';
import 'package:noq/features/business_details/bloc/business_details_bloc.dart';
import 'package:noq/features/business_details/repository/business_details_repository.dart';
import 'package:noq/features/cart/bloc/add_to_cart_bloc.dart';
import 'package:noq/features/cart/bloc/cart_bloc.dart';
import 'package:noq/features/cart/repository/cart_repository.dart';
import 'package:noq/features/favorites/bloc/favorite_bloc.dart';
import 'package:noq/features/favorites/repository/favorites_repository.dart';
import 'package:noq/core/services/location_service.dart';
import 'package:noq/features/business_list/bloc/business_list_bloc.dart';
import 'package:noq/features/business_list/repository/business_list_repository.dart';
import 'package:noq/features/categories/bloc/categories_bloc.dart';
import 'package:noq/features/categories/repository/categories_repository.dart';
import 'package:noq/features/home/bloc/home_bloc.dart';
import 'package:noq/features/home/repository/home_repository.dart';
import 'package:noq/features/promo/bloc/promo_bloc.dart';
import 'package:noq/features/promo/repository/promo_repository.dart';
import 'package:noq/features/reviews/bloc/reviews_bloc.dart';
import 'package:noq/features/reviews/repository/reviews_repository.dart';
import 'package:noq/features/service/bloc/service_details_bloc.dart';
import 'package:noq/features/service/repository/service_details_repository.dart';
import 'package:noq/features/service_list/bloc/service_list_bloc.dart';
import 'package:noq/features/service_list/repository/service_list_repository.dart';
import 'package:noq/features/slot/bloc/slot_bloc.dart';
import 'package:noq/features/slot/repository/slot_repository.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppLifecycleListener _lifecycleListener;

  // Owned here rather than created by providers, so code without a BuildContext
  // (logout, and the push handler later) can reach them.
  final _notificationsRepository = NotificationsRepository();
  late final UnreadBadgeCubit _badge = UnreadBadgeCubit(_notificationsRepository);
  late final NotificationsBloc _feed = NotificationsBloc(_notificationsRepository, _badge);

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(onResume: _onAppResumed);
    AuthSession.registerLogoutHandler(_onLoggedOut);
    // The push handler has no BuildContext; it reaches the badge and feed through this.
    PushMessageHandler().attach(badge: _badge, feed: _feed);
  }

  @override
  void dispose() {
    PushMessageHandler().detach();
    _lifecycleListener.dispose();
    _feed.close();
    _badge.close();
    super.dispose();
  }

  /// Runs every time the app returns to the foreground.
  void _onAppResumed() {
    // Re-register for push: cheap (server upserts) and repairs any failed registration.
    unawaited(PushTokenService().registerCurrentDevice());
    unawaited(_refreshBadgeIfLoggedIn());
  }

  /// The server is always right about the count; re-read it after time away.
  Future<void> _refreshBadgeIfLoggedIn() async {
    // Without a session the call would 401 and trigger a forced logout.
    final accessToken = await SecureStorageService().getAccessToken();
    if (accessToken == null || accessToken.isEmpty) return;
    // Read state may have changed on another device; reload an open list silently.
    _feed.add(const NotificationsPushReceived());
    await _badge.refresh();
  }

  /// Forget this account's notifications so the next person never sees them.
  void _onLoggedOut() {
    _badge.clear();
    _feed.add(const NotificationsReset());
    PushMessageHandler().clearSession();
    AppRouter.router.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<UnreadBadgeCubit>.value(value: _badge),
        BlocProvider<NotificationsBloc>.value(value: _feed),
        BlocProvider<RequestOtpBloc>(
          create: (_) => RequestOtpBloc(RequestOtpRepository()),
        ),
        BlocProvider<VerifyOtpBloc>(
          create: (_) => VerifyOtpBloc(VerifyOtpRepository()),
        ),
        BlocProvider<RegisterBloc>(
          create: (_) => RegisterBloc(RegisterRepository()),
        ),
        BlocProvider<AddToCartBloc>(
          create: (_) => AddToCartBloc(CartRepository()),
        ),
        BlocProvider<CartBloc>(create: (_) => CartBloc(CartRepository())),
        BlocProvider<FavoriteBloc>(
          create: (_) => FavoriteBloc(FavoritesRepository()),
        ),
        BlocProvider<BookingsBloc>(
          create: (_) => BookingsBloc(BookingsRepository()),
        ),
        BlocProvider<CancelBookingBloc>(
          create: (_) => CancelBookingBloc(BookingsRepository()),
        ),
        BlocProvider<BusinessDetailsBloc>(
          create: (_) => BusinessDetailsBloc(BusinessDetailsRepository()),
        ),
        BlocProvider<SlotBloc>(create: (_) => SlotBloc(SlotRepository())),
        BlocProvider<PromoBloc>(create: (_) => PromoBloc(PromoRepository())),
        BlocProvider<BusinessListBloc>(
          create: (_) =>
              BusinessListBloc(BusinessListRepository(), LocationService()),
        ),
        BlocProvider<CategoriesBloc>(
          create: (_) => CategoriesBloc(CategoriesRepository()),
        ),
        BlocProvider<HomeBloc>(
          create: (_) => HomeBloc(HomeRepository(), LocationService()),
        ),
        BlocProvider<ReviewsBloc>(
          create: (_) => ReviewsBloc(ReviewsRepository()),
        ),
        BlocProvider<ServiceListBloc>(
          create: (_) => ServiceListBloc(ServiceListRepository()),
        ),
        BlocProvider<ServiceDetailsBloc>(
          create: (_) => ServiceDetailsBloc(ServiceDetailsRepository()),
        ),
        BlocProvider<BookingDetailsBloc>(
          create: (_) =>
              BookingDetailsBloc(BookingDetailsRepository(), LocationService()),
        ),
      ],
      child: Sizer(
        builder: (context, orientation, deviceType) {
          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            title: 'NoQ',
            theme: AppTheme.appTheme,
            routerConfig: AppRouter.router,
          );
        },
      ),
    );
  }
}
