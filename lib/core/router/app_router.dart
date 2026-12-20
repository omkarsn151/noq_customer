import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:noq/features/auth/request_otp/presentation/screens/login_screen.dart';
import 'package:noq/features/auth/verify_otp/presentation/screens/otp_verification_scren.dart';
import 'package:noq/features/auth/register/presentation/screens/register_screen.dart';
import 'package:noq/features/booking_detials/presentation/screens/booking_details_screen.dart';
import 'package:noq/features/bookings/data/booking_created_model.dart';
import 'package:noq/features/bookings/data/booking_tab.dart';
import 'package:noq/features/bookings/presentation/screens/booking_success_screen.dart';
import 'package:noq/features/bookings/presentation/screens/bookings_screen.dart';
import 'package:noq/features/business_list/presentation/screens/business_list_screen.dart';
import 'package:noq/features/business_details/presentation/screen/business_details_screen.dart';
import 'package:noq/features/cart/presentation/screens/cart_screen.dart';
import 'package:noq/features/categories/presentation/screens/categories_screen.dart';
import 'package:noq/features/favorites/presentation/screens/favorites_screen.dart';
import 'package:noq/features/home/presentation/screens/home_screen.dart';
import 'package:noq/features/main_screen/main_screen.dart';
import 'package:noq/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:noq/features/privacy/privacy_policy_screen.dart';
import 'package:noq/features/profile/presentation/screens/profile_screen.dart';
import 'package:noq/features/reviews/presentation/screens/reviews_screen.dart';
import 'package:noq/core/services/location_service.dart';
import 'package:noq/core/services/recent_searches_service.dart';
import 'package:noq/features/business_list/bloc/business_list_bloc.dart';
import 'package:noq/features/business_list/repository/business_list_repository.dart';
import 'package:noq/features/search/bloc/search_bloc.dart';
import 'package:noq/features/search/bloc/search_event.dart';
import 'package:noq/features/search/bloc/search_services_bloc.dart';
import 'package:noq/features/search/presentation/screens/search_screen.dart';
import 'package:noq/features/search/presentation/screens/search_services_screen.dart';
import 'package:noq/features/search/repository/search_repository.dart';
import 'package:noq/features/service_list/presentation/screens/service_list_screen.dart';
import 'package:noq/features/service/presentation/screens/service_details_screen.dart';
import 'package:noq/features/slot/bloc/slot_bloc.dart';
import 'package:noq/features/slot/presentation/screens/slot_screen.dart';
import 'package:noq/features/slot/repository/slot_repository.dart';
import 'package:noq/features/splash/splash_screen.dart';
import 'package:noq/features/tnc/tnc_screen.dart';
import 'package:noq/features/welcome/welcome_screen.dart';

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', redirect: (context, state) => '/splash'),
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/otp',
        builder: (context, state) {
          final phoneNumber = state.extra as String? ?? '';
          return OtpVerificationScren(phoneNumber: phoneNumber);
        },
      ),
      GoRoute(
        path: '/privacy',
        builder: (context, state) => const PrivacyPolicyScreen(),
      ),
      GoRoute(path: '/tnc', builder: (context, state) => const TncScreen()),
      GoRoute(
        path: '/business-details/:businessId',
        builder: (context, state) => BusinessDetailsScreen(
          businessId: state.pathParameters['businessId']!,
        ),
      ),
      GoRoute(
        path: '/business-details/:businessId/reviews',
        builder: (context, state) =>
            ReviewsScreen(businessId: state.pathParameters['businessId']!),
      ),

      GoRoute(
        path: '/business-details/:businessId/services',
        builder: (context, state) =>
            ServiceListScreen(businessId: state.pathParameters['businessId']!),
      ),

      GoRoute(
        path: '/search',
        // Scoped to the route: each visit starts with an empty box.
        builder: (context, state) => BlocProvider<SearchBloc>(
          create: (_) =>
              SearchBloc(SearchRepository(), RecentSearchesService())
                ..add(const SearchStarted()),
          child: const SearchScreen(),
        ),
      ),

      // "See all shops" for a search. Its own BusinessListBloc, so the
      // app-wide one (a category list further down the stack) is untouched.
      GoRoute(
        path: '/search/businesses',
        builder: (context, state) {
          final query = state.uri.queryParameters['q'] ?? '';
          return BlocProvider<BusinessListBloc>(
            create: (_) =>
                BusinessListBloc(BusinessListRepository(), LocationService()),
            child: BusinessListScreen(
              query: query,
              title: 'Shops for "$query"',
            ),
          );
        },
      ),

      GoRoute(
        path: '/search/services',
        builder: (context, state) => BlocProvider<SearchServicesBloc>(
          create: (_) => SearchServicesBloc(SearchRepository()),
          child: SearchServicesScreen(
            query: state.uri.queryParameters['q'] ?? '',
          ),
        ),
      ),

      GoRoute(
        path: '/favorites',
        builder: (context, state) => const FavoritesScreen(),
      ),

      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),

      GoRoute(
        path: '/business-details/:businessId/services/:serviceId',
        builder: (context, state) => ServiceDetailsScreen(
          businessId: state.pathParameters['businessId']!,
          serviceId: state.pathParameters['serviceId']!,
        ),
      ),

      GoRoute(
        path: '/slots/:businessId',
        builder: (context, state) =>
            SlotScreen(businessId: state.pathParameters['businessId']!),
      ),

      // A fresh SlotBloc per visit: the app-wide one belongs to the cart flow,
      // and a reschedule grid is a snapshot that must not leak into it (or vice
      // versa).
      GoRoute(
        path: '/reschedule/:bookingId',
        builder: (context, state) => BlocProvider<SlotBloc>(
          create: (_) => SlotBloc(SlotRepository()),
          child: SlotScreen.reschedule(
            bookingId: state.pathParameters['bookingId']!,
          ),
        ),
      ),

      GoRoute(
        path: '/booking-success',
        builder: (context, state) =>
            BookingSuccessScreen(booking: state.extra as BookingCreatedModel),
      ),

      GoRoute(
        path: '/booking-details/:id',
        builder: (context, state) =>
            BookingDetailsScreen(bookingId: state.pathParameters['id']!),
      ),

      GoRoute(
        path: '/categories',
        builder: (context, state) => const CategoriesScreen(),
      ),

      GoRoute(
        path: '/categories/:categoryId/businesses',
        builder: (context, state) => BusinessListScreen(
          categoryId: state.pathParameters['categoryId']!,
          title: state.extra as String? ?? 'Businesses',
        ),
      ),

      // Bottom nav shell
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainScreen(navigationShell: navigationShell);
        },
        branches: [
          // StatefulShellBranch(
          //   routes: [
          //     GoRoute(
          //       path: '/home',
          //       builder: (context, state) => const HomeScreen(),
          //       routes: [
          //         // nested screens within Home tab go here, e.g.:
          //         GoRoute(
          //           path: 'details/:id', // -> /home/details/123
          //           builder: (context, state) {
          //             final id = state.pathParameters['id']!;
          //             return HomeDetailsScreen(id: id);
          //           },
          //         ),
          //       ],
          //     ),
          //   ],
          // ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/bookings',
                builder: (context, state) => BookingsScreen(
                  initialTab:
                      BookingTab.fromValue(state.uri.queryParameters['tab']) ??
                      BookingTab.upcoming,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cart',
                builder: (context, state) => const CartScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
