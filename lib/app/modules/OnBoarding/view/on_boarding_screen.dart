import 'package:construction_technect/app/core/utils/imports.dart';

//import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/views/sign_up_details_view.dart';
import 'package:construction_technect/app/modules/OnBoarding/controller/on_boarding_controller.dart';
import 'package:flutter/scheduler.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OnBoardingController());

    return GestureDetector(
      onTap: hideKeyboard,
      child: Scaffold(
        backgroundColor: const Color(0xFFFFFAC8),
        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: Color(0xFFFFFAC8),
            statusBarIconBrightness: Brightness.dark,
          ),
          child: SafeArea(
            child: SizedBox(
              height: 100.h, // ✅ full screen height
              child: Stack(
                children: [

                  /// ✅ Background scrolling content
                  Column(
                    children: [
                      Gap(3.h),
                      const AutoScrollRow(
                        images: [
                          Asset.role1,
                          Asset.houseOwner,
                          Asset.architect
                        ],
                      ),
                      Gap(1.h),
                      const AutoScrollRow(
                        images: [
                          Asset.design,
                          Asset.contractor,
                          Asset.other
                        ],
                        reverse: true,
                      ),
                      Gap(1.h),
                      const AutoScrollRow(
                        images: [
                          Asset.role1,
                          Asset.houseOwner,
                          Asset.architect
                        ],
                      ),
                    ],
                  ),

                  /// ✅ Bottom Login Panel
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Stack(
                      alignment: Alignment.topCenter,
                      clipBehavior: Clip.none,
                      children: [

                        /// ✅ White Bottom Panel
                        Container(
                          margin: EdgeInsets.only(top: 8.h),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(25),
                              topRight: Radius.circular(25),
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 6.w, vertical: 3.h),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // SizedBox(height: 4.h), // space for logo
                                //
                                // Text(
                                //   "Connecting Construction Worldwide",
                                //   style: MyTexts.medium16,
                                //   textAlign: TextAlign.center,
                                // ),
                                //
                                Gap(2.h),

                                RoundedButton(
                                  height: 47,
                                  buttonName: 'Log in',
                                  onTap: () {
                                    controller.showLoginBottomSheet();
                                  },
                                ),

                                Gap(2.h),

                                GestureDetector(
                                  onTap: () => controller.openSelectLocationSheet(),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "Don't have an account? ",
                                        style: MyTexts.regular16,
                                      ),
                                      Text(
                                        "Sign-up",
                                        style: MyTexts.bold16.copyWith(
                                          color: MyColors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                Gap(2.h),
                              ],
                            ),
                          ),
                        ),

                        /// ✅ Floating Logo
                        Positioned(
                          top: -4.0.h,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(25),
                            child: Container(
                              padding: const EdgeInsets.all(15),
                              height: 16.h,
                              width: 18.h,
                              color: Colors.white,
                              child: Image.asset(
                                Asset.appLogo5,
                                fit: BoxFit.contain,
                                width: 20.h,
                                height: 20.h,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget getCarouselItems(String imagePath) {
    return Padding(
      padding: EdgeInsets.only(top: 1.h, right: 2.w),
      child: Container(
        width: 35.w,
        height: 5.h, // ✅ responsive
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          border: Border.all(color: Colors.grey.withOpacity(0.15)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: EdgeInsets.all(0.5.h), // ✅ responsive padding
          child: Center(
            child: Image.asset(
              imagePath,
              width: 20.w, // ✅ responsive
              height: 20.h, // ✅ responsive
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}

class AutoScrollRow extends StatefulWidget {
  final List<String> images;
  final bool reverse;

  const AutoScrollRow({super.key, required this.images, this.reverse = false});

  @override
  State<AutoScrollRow> createState() => _AutoScrollRowState();
}

class _AutoScrollRowState extends State<AutoScrollRow>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final ScrollController _controller = ScrollController();

  @override
  void initState() {
    super.initState();

    _ticker = createTicker((_) {
      if (!_controller.hasClients) return;

      final maxScroll = _controller.position.maxScrollExtent;
      final minScroll = _controller.position.minScrollExtent;

      double newOffset = _controller.offset +
          (widget.reverse ? -1.1 : 1.4); // 👈 slow speed

      if (newOffset >= maxScroll) {
        newOffset = minScroll;
      } else if (newOffset <= minScroll) {
        newOffset = maxScroll;
      }

      _controller.jumpTo(newOffset);
    });

    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 18.h,
      child: ListView.builder(
        controller: _controller,
        scrollDirection: Axis.horizontal,
        reverse: widget.reverse,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: widget.images.length * 20,
        itemBuilder: (context, index) {
          final image = widget.images[index % widget.images.length];

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Container(
              width: 30.w,
              height: 11.h, // 👈 pehle approx 18.h area me tha, ab 5.h kam
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFFFF5C0), // ✅ top left — light yellow
                    Color(0xFFFFFAC8), // ✅ bottom right — yellow
                  ],
                ),
                border: Border.all(color: Colors.white.withOpacity(0.8)),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: EdgeInsets.all(1.h),
                child: Center(child: Image.asset(image, fit: BoxFit.contain)),
              ),
            ),
          );
        },
      ),
    );
  }
}

/*
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/OnBoarding/controller/on_boarding_controller.dart';

class OnBoardingScreen extends GetView<OnBoardingController> {
  const OnBoardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pages = [
      {
        "image": Asset.ob1,
        "title": "Building the Future, Connecting the World",
        "desc":
            "Delivering Excellence in Construction Across Continents – One Project at a Time",
      },
      {
        "image": Asset.ob1,
        "title": "Smart Solutions for Modern Infrastructure",
        "desc": "Empowering businesses with advanced construction technology.",
      },
      {
        "image": Asset.ob1,
        "title": "Safety, Quality, and Reliability",
        "desc": "We ensure every project meets the highest global standards.",
      },
      {
        "image": Asset.ob1,
        "title": "Let’s Build Together!",
        "desc": "Join us and be part of the future of construction excellence.",
      },
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Obx(
                () => Align(
                  alignment: Alignment.topRight,
                  child: GestureDetector(
                    onTap: () {
                      if (controller.currentIndex.value < 3) {
                        controller.skip();
                      }
                    },
                    child: Text(
                      "Skip",
                      style: MyTexts.medium16.copyWith(
                        color: controller.currentIndex.value < 3
                            ? MyColors.primary
                            : Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              const Gap(20),
              Expanded(
                child: PageView.builder(
                  controller: controller.pageController,
                  itemCount: pages.length,
                  onPageChanged: controller.onPageChanged,
                  itemBuilder: (context, index) {
                    final page = pages[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(32),
                          child: Image.asset(
                            page["image"]!,
                            height: MediaQuery.of(context).size.height / 2,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          page["title"]!,
                          textAlign: TextAlign.center,
                          style: MyTexts.bold18.copyWith(
                            color: MyColors.gray2E,
                          ),
                        ),
                        const Gap(12),
                        Text(
                          page["desc"]!,
                          textAlign: TextAlign.center,
                          style: MyTexts.medium14.copyWith(
                            color: MyColors.gray2E,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const Gap(24),
              Obx(
                () => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    4,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 8,
                      width: controller.currentIndex.value == index ? 16 : 8,
                      decoration: BoxDecoration(
                        color: controller.currentIndex.value == index
                            ? MyColors.primary
                            : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ),
              const Gap(24),
              Obx(
                () => RoundedButton(
                  buttonName: controller.currentIndex.value == 3
                      ? "Get Started"
                      : "Next",
                  onTap: controller.nextPage,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
*/
