import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
// Naye typography k liye google_fonts.
import 'package:google_fonts/google_fonts.dart';

// Screens import kar rahe hain.
import 'features/home/main_layout.dart';
import 'features/settings/settings_screen.dart';
import 'features/pairing/pairing_screen.dart';
import 'features/chat/chat_screen.dart';
import 'features/calls/calls_screen.dart';
import 'features/contacts/contacts_screen.dart';
import 'features/contacts/contact_profile_screen.dart';
import 'core/notifications/notification_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Auth screens
import 'features/auth/splash_screen.dart';
import 'features/auth/welcome_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/otp_screen.dart';
import 'features/auth/profile_setup_screen.dart';
import 'features/chat/chats_list_screen.dart';
import 'providers/auth_provider.dart';

// main() function jahan se app start hoti hai.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Firebase Initialize karna internet sync k liye.
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint("Firebase init failed (options missing?): $e");
  }

  // Notification service shuru karna takay background me messages milen.
  await NotificationService().init();

  // ProviderScope Riverpod state management ka starting point hai.
  runApp(
    const ProviderScope(
      child: OWhatsAppApp(),
    ),
  );
}

// Stream helper class for GoRouter refresh notifier
class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
          (dynamic _) => notifyListeners(),
        );
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

// GoRouter ka setup jisme hum redirect logic lagayenge session check karne k liye.
final routerProvider = Provider<GoRouter>((ref) {
  // AuthService use karenge current user aur changes stream check krne k liye
  final authService = ref.watch(authServiceProvider);

  return GoRouter(
    initialLocation: '/', // Default start at Splash Screen.
    refreshListenable: GoRouterRefreshStream(authService.authStateChanges),
    redirect: (context, state) {
      final isAuth = authService.currentUser != null;
      final isAuthRoute = state.matchedLocation == '/' ||
                          state.matchedLocation == '/welcome' || 
                          state.matchedLocation == '/login' || 
                          state.matchedLocation == '/otp' || 
                          state.matchedLocation == '/profile_setup';

      // Agar user login nahi hai aur kisi andar k page pe jana chahraha hai, usay welcome pe bhejo.
      if (!isAuth && !isAuthRoute) return '/welcome';
      
      // Agar user logged in hai aur login/welcome screen kholi hai, usay direct chats pe bhejo.
      if (isAuth && (state.matchedLocation == '/welcome' || state.matchedLocation == '/login')) return '/chats';

      return null;
    },
    routes: [
      // --- Splash & Auth Routes ---
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/welcome', builder: (context, state) => const WelcomeScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/otp', builder: (context, state) => OtpScreen(verificationId: state.extra as String)),
      GoRoute(path: '/profile_setup', builder: (context, state) => const ProfileSetupScreen()),

      // --- Main App Tabs (Chats, Calls, Settings) ---
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainLayout(navigationShell: navigationShell, child: navigationShell);
        },
        branches: [
          // 1. Chats Tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/chats',
                builder: (context, state) => const ChatsListScreen(), // Main Chats List tab
              ),
            ],
          ),
          // 2. Calls Tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/calls',
                builder: (context, state) => const CallsScreen(),
              ),
            ],
          ),
          // 3. Settings Tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),

      // --- Standalone Pages (Accessed via FAB or clicks) ---
      GoRoute(
        path: '/contacts',
        builder: (context, state) => const ContactsScreen(),
      ),
      GoRoute(
        path: '/pairing',
        builder: (context, state) => const PairingScreen(),
      ),
      GoRoute(
        path: '/chat/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          final type = state.uri.queryParameters['type'] ?? 'p2p';
          return ChatScreen(peerId: id, isInternetChat: type == 'internet');
        },
      ),
      GoRoute(
        path: '/contact_profile',
        builder: (context, state) => const ContactProfileScreen(),
      ),
    ],
  );
});

// Ye hamari root/main app class hai.
class OWhatsAppApp extends ConsumerWidget {
  const OWhatsAppApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    // MaterialApp k badle hum MaterialApp.router use kar rahe kyu k go_router laga hai.
    return MaterialApp.router(
      title: 'OWhatsApp Premium',
      debugShowCheckedModeBanner: false, // Right side pe jo 'DEBUG' banner aata hai wo hata dia clean look k liye.
      theme: ThemeData(
        // ColorScheme.fromSeed primary color k hisaab se puri app k colours set karta hai. (Mockup wala green #006A4E jesa).
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF006A4E)),
        // Naya Material Design 3 style.
        useMaterial3: true, 
        // TextTheme ko Google Fonts k 'Inter' font se replace kia ta k modern look aaye.
        textTheme: GoogleFonts.interTextTheme(Theme.of(context).textTheme),
      ),
      routerConfig: router, // GoRouter ko app ke sath jorr dia.
    );
  }
}
