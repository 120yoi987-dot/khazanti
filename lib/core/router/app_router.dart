import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/onboarding/presentation/account_type_screen.dart';
import '../../features/onboarding/presentation/city_selection_screen.dart';
import '../../features/auth/presentation/customer_auth_screen.dart';
import '../../features/auth/presentation/merchant_auth_screen.dart';
import '../../features/market/presentation/market_screen.dart';
import '../../features/product_details/presentation/product_details_screen.dart';
import '../../features/basket/presentation/basket_screen.dart';
import '../../features/virtual_fitting/presentation/virtual_fitting_screen.dart';
import '../../features/merchant/presentation/merchant_dashboard_screen.dart';
import '../../features/merchant/presentation/add_product_screen.dart';
import '../../features/merchant/presentation/merchant_orders_screen.dart';
import '../../features/shops/presentation/shop_details_screen.dart';
import '../../features/favorites/presentation/favorites_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/orders/presentation/orders_history_screen.dart';
import '../../features/compare/presentation/compare_screen.dart';
import '../../features/chat/presentation/chat_list_screen.dart';
import '../../features/chat/presentation/chat_detail_screen.dart';
import '../../features/help/presentation/help_center_screen.dart';
import '../../features/courier/presentation/courier_delivery_screen.dart';
import '../../features/admin/presentation/admin_dashboard_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/market/presentation/ai_stylist_screen.dart';
import '../../features/profile/presentation/digital_closet_screen.dart';
import '../widgets/ar_mirror_view.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/account-type',
      builder: (context, state) => const AccountTypeScreen(),
    ),
    GoRoute(
      path: '/city-select',
      builder: (context, state) => const CitySelectionScreen(),
    ),
    GoRoute(
      path: '/customer-auth',
      builder: (context, state) => const CustomerAuthScreen(),
    ),
    GoRoute(
      path: '/merchant-auth',
      builder: (context, state) => const MerchantAuthScreen(),
    ),
    GoRoute(
      path: '/shop',
      builder: (context, state) => const MarketScreen(),
    ),
    GoRoute(
      path: '/shop-details/:name',
      builder: (context, state) {
        final name = state.pathParameters['name'] ?? 'نَسج';
        return ShopDetailsScreen(shopName: name);
      },
    ),
    GoRoute(
      path: '/favorites',
      builder: (context, state) => const FavoritesScreen(),
    ),
    GoRoute(
      path: '/product/:id',
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
        return ProductDetailsScreen(id: id);
      },
    ),
    GoRoute(
      path: '/bag',
      builder: (context, state) => const BasketScreen(),
    ),
    GoRoute(
      path: '/virtual-fitting',
      builder: (context, state) {
        final productIdStr = state.uri.queryParameters['productId'];
        final productId = productIdStr != null ? int.tryParse(productIdStr) : null;
        return VirtualFittingScreen(initialProductId: productId);
      },
    ),
    GoRoute(
      path: '/merchant-dashboard',
      builder: (context, state) => const MerchantDashboardScreen(),
    ),
    GoRoute(
      path: '/merchant-add-product',
      builder: (context, state) => const AddProductScreen(),
    ),
    GoRoute(
      path: '/merchant-orders',
      builder: (context, state) => const MerchantOrdersScreen(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/orders-history',
      builder: (context, state) => const OrdersHistoryScreen(),
    ),
    GoRoute(
      path: '/compare',
      builder: (context, state) => const CompareProductsScreen(),
    ),
    GoRoute(
      path: '/chat',
      builder: (context, state) => const ChatListScreen(),
    ),
    GoRoute(
      path: '/chat/:shopName',
      builder: (context, state) {
        final shop = state.pathParameters['shopName'] ?? 'نَسج';
        return ChatDetailScreen(shopName: shop);
      },
    ),
    GoRoute(
      path: '/help-center',
      builder: (context, state) => const HelpCenterScreen(),
    ),
    GoRoute(
      path: '/courier',
      builder: (context, state) => const CourierDeliveryScreen(),
    ),
    GoRoute(
      path: '/admin',
      builder: (context, state) => const AdminDashboardScreen(),
    ),
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationsScreen(),
    ),
    GoRoute(
      path: '/ai-stylist',
      builder: (context, state) => const AiStylistScreen(),
    ),
    GoRoute(
      path: '/digital-closet',
      builder: (context, state) => const DigitalClosetScreen(),
    ),
    GoRoute(
      path: '/ar-mirror',
      builder: (state, context) => const ArMirrorView(
        garmentName: 'قميص كتّان 3D',
        garmentColor: Color(0xffb95236),
      ),
    ),
  ],
);
