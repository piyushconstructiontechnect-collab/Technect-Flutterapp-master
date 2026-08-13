import 'package:construction_technect/app/core/utils/imports.dart';

class AddLeadSuccessScreen extends StatelessWidget {
  const AddLeadSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final arguments = Get.arguments as Map<String, dynamic>?;
    final leadId = arguments?['leadId']?.toString() ?? 'N/A';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('Lead Created', style: MyTexts.bold20.copyWith(color: Colors.black)),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle_outline, size: 96, color: MyColors.primary),
              const Gap(24),
              Text('Lead created successfully!', style: MyTexts.bold18),
              const Gap(12),
              Text('Lead ID: $leadId', style: MyTexts.medium16.copyWith(color: MyColors.gray5D)),
              const Gap(24),
              RoundedButton(
                buttonName: 'Back to Leads',
                onTap: () => Get.offAllNamed(Routes.CRM_MAIN),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
