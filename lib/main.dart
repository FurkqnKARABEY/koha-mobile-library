import 'package:flutter/material.dart';

import 'screens/book_detail_screen.dart';
import 'screens/book_search_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/my_loans_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/security_info_screen.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const KohaMobileApp());
}

class KohaMobileApp extends StatelessWidget {
  const KohaMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Koha Mobil Kütüphane',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      initialRoute: SplashScreen.routeName,
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case SplashScreen.routeName:
            return MaterialPageRoute(builder: (_) => const SplashScreen());
          case LoginScreen.routeName:
            return MaterialPageRoute(builder: (_) => const LoginScreen());
          case HomeScreen.routeName:
            return MaterialPageRoute(builder: (_) => const HomeScreen());
          case BookSearchScreen.routeName:
            return MaterialPageRoute(builder: (_) => const BookSearchScreen());
          case BookDetailScreen.routeName:
            final args = settings.arguments;
            if (args is BookDetailArgs) {
              return MaterialPageRoute(
                builder: (_) => BookDetailScreen(book: args.book),
              );
            }
            return _badRoute('Missing book details.');
          case MyLoansScreen.routeName:
            return MaterialPageRoute(builder: (_) => const MyLoansScreen());
          case NotificationsScreen.routeName:
            return MaterialPageRoute(
              builder: (_) => const NotificationsScreen(),
            );
          case SecurityInfoScreen.routeName:
            return MaterialPageRoute(
              builder: (_) => const SecurityInfoScreen(),
            );
          default:
            return _badRoute('Unknown route: ${settings.name}');
        }
      },
    );
  }
}

MaterialPageRoute<void> _badRoute(String message) {
  return MaterialPageRoute(
    builder: (_) => Scaffold(
      appBar: AppBar(title: const Text('Koha Mobil Kütüphane')),
      body: Padding(padding: const EdgeInsets.all(16), child: Text(message)),
    ),
  );
}
