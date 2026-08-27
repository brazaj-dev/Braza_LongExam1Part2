import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:braza_advmobprog_longexam1/providers/theme_provider.dart';
import 'package:braza_advmobprog_longexam1/screens/home_screen.dart';
import 'package:braza_advmobprog_longexam1/screens/newsfeed_screen.dart';
import 'package:braza_advmobprog_longexam1/screens/profile_screen.dart';
import 'package:braza_advmobprog_longexam1/screens/signin_screen.dart';
import 'package:braza_advmobprog_longexam1/screens/splash_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const BrazaFacebook(),
    ),
  );
}

class BrazaFacebook extends StatelessWidget {
  const BrazaFacebook({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(412, 715),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) {
        return Consumer<ThemeProvider>(
          builder: (context, themeProvider, _) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'Joshua Book',
              themeMode: themeProvider.mode,
              theme: themeProvider.lightTheme,
              darkTheme: themeProvider.darkTheme,
              initialRoute: '/splash',
              routes: {
                '/splash': (context) => const SplashScreen(),
                '/newsfeed': (context) => const NewsFeedScreen(),
                '/home': (context) => const HomeScreen(),
                '/profile': (context) => const ProfileScreen(),
                '/login': (context) => const SignInScreen(),
                '/register': (context) => const RegisterScreen(),
              },
            );
          },
        );
      },
    );
  }
}
