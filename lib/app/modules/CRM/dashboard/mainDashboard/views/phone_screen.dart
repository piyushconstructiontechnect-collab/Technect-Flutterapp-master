import 'package:construction_technect/app/core/utils/imports.dart';

class CallScreen extends StatefulWidget {
  final String fullName;
  final String phoneNumber;

  const CallScreen({
    required this.fullName,
    required this.phoneNumber,
  });

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  @override
  void initState() {
    super.initState();
    // Auto close after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      Get.back();
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Phone icon
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: MyColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.call,
                  color: MyColors.primary,
                  size: 50,
                ),
              ),
              const Gap(30),

              // Full Name
              Text(
                widget.fullName,
                style: MyTexts.bold20.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const Gap(20),

              // Phone Number with size 34
              Text(
                widget.phoneNumber,
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2196F3),
                  letterSpacing: 2,
                ),
                textAlign: TextAlign.center,
              ),
              const Gap(40),

              // Calling text
              Text(
                'Calling...',
                style: MyTexts.medium14.copyWith(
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