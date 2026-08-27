import '../providers/theme_provider.dart';
import 'dart:async';
import 'package:braza_advmobprog_longexam1/constants.dart';
import 'package:braza_advmobprog_longexam1/services/user_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeIn),
    );

    _scaleAnim = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.elasticOut),
    );

    _animController.forward();
    _checkSession();
  }

  Future<void> _checkSession() async {
    // Wait at least 3 seconds for the splash to show, and also check session.
    final results = await Future.wait([
      Future.delayed(const Duration(seconds: 3)),
      UserService.restoreSession(),
    ]);

    if (!mounted) return;

    final isLoggedIn = results[1] as bool;

    if (isLoggedIn) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      body: Container(
        width: double.infinity,
        height: ScreenUtil().screenHeight,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0E0F10), Color(0xFF1a0a14), Color(0xFF0E0F10)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: FadeTransition(
          opacity: _fadeAnim,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: _scaleAnim,
                child: Column(
                  children: [
                    // App Icon
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: context.primary.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                        border: Border.all(color: context.primary, width: 2),
                      ),
                      child: Icon(
                        Icons.pets,
                        size: 52,
                        color: context.primary,
                      ),
                    ),
                    SizedBox(height: ScreenUtil().setHeight(20)),
                    // App Name
                    Text(
                      'Joshua Book',
                      style: TextStyle(
                        fontFamily: 'Klavika',
                        fontSize: ScreenUtil().setSp(32),
                        fontWeight: FontWeight.bold,
                        color: context.textWhite,
                        letterSpacing: 1.2,
                      ),
                    ),
                    SizedBox(height: ScreenUtil().setHeight(8)),
                    Text(
                      'Connect with friends',
                      style: TextStyle(
                        fontSize: ScreenUtil().setSp(14),
                        color: Colors.grey.shade500,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: ScreenUtil().setHeight(80)),
              // Loading indicator
              SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(context.primary),
                ),
              ),
              SizedBox(height: ScreenUtil().setHeight(16)),
              Text(
                'Loading...',
                style: TextStyle(
                  fontSize: ScreenUtil().setSp(12),
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
