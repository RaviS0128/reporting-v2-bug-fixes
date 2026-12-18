import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/cColors.dart';
import '../constants/image_constants.dart';
import '../resourses/text_styles.dart';
import '../routes/app_routes.dart';
import '../utils/display_utils.dart';
import '../utils/local_storage_dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.elasticOut,
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeIn,
      ),
    );

    _animationController.forward();

    getValidation();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(
              ImageConstants.bgImagePng,
            ),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return Opacity(
                  opacity: _fadeAnimation.value,
                  child: Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          ImageConstants.appIcon,
                          width: 180,
                          height: 180,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Reporting",
                              style: TextStyles.getSubTital24(
                                  textColor: cWhiteColor, fontSize: 35),
                            ),
                            hGap(5),
                            Text(
                              "+",
                              style: TextStyles.getSubTital24(
                                  fontWeight: FontWeight.w700,
                                  textColor: cRedColor,
                                  fontSize: 40),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  getValidation() async {
    try {
      // Fetch RId from Preferences
      final RId = Preferences.getRId();

      // Validate RId and navigate accordingly
      if (RId != null && RId.isNotEmpty) {
        Timer(Duration(seconds: 3), () {
          Get.offAllNamed(AppRoutes.btmNavigationScreen);
        });
      } else {
        Timer(Duration(seconds: 3), () {
          Get.offAllNamed(AppRoutes.loginScreen);
        });
      }
    } catch (e) {
      // Log errors for debugging
      print('Error in getValidation: $e');
      // Navigate to login screen as a fallback
      Get.offAllNamed(AppRoutes.loginScreen);
    }
  }
}
