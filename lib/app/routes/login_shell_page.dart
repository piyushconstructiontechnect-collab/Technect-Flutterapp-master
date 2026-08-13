import 'package:construction_technect/app/modules/Authentication/login/views/login_view.dart';
import 'package:construction_technect/app/modules/OnBoarding/view/on_boarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// A thin shell that shows the OnBoarding screen as background and
/// automatically opens the Login bottom sheet on top of it.
///
/// Using Routes.LOGIN with this widget means logout/forgot-password
/// always lands on the onboarding UI with the login sheet pre-opened,
/// instead of showing a full-screen login page.
class LoginShellPage extends StatefulWidget {
  const LoginShellPage({super.key});

  @override
  State<LoginShellPage> createState() => _LoginShellPageState();
}

class _LoginShellPageState extends State<LoginShellPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.bottomSheet(const LoginView(), backgroundColor: Colors.transparent, isScrollControlled: true);
    });
  }

  @override
  Widget build(BuildContext context) => const OnboardingScreen();
}
