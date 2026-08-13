import 'dart:developer';

import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/splash/controllers/splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    log(controller.token ?? 'null');

    if (kIsWeb) {
      return Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(Asset.splashBg, fit: BoxFit.cover),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    Asset.logoWithoutBack,
                    fit: BoxFit.contain,
                    width: 250,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Welcome to Construction Technect (Web)',
                    style: MyTexts.light22,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    } else {
      return Scaffold(
        body: Stack(
          children: [
            // Positioned.fill(
            //   child: Image.asset(Asset.splashBg, fit: BoxFit.cover),
            // ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      Asset.appLogo4,
                      fit: BoxFit.contain,
                      width: 393,
                      height: 399,
                    ),
                    const Gap(5),
                    Text(
                      "",
                      style: MyTexts.medium18.copyWith(color: MyColors.gray2E),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }
  }
}
