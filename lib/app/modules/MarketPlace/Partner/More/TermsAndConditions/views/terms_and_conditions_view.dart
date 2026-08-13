import 'package:construction_technect/app/core/utils/imports.dart';

import 'package:construction_technect/app/modules/MarketPlace/Partner/More/TermsAndConditions/controllers/terms_and_conditions_controller.dart';

class TermsAndConditionsView extends GetView<TermsAndConditionsController> {
  const TermsAndConditionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Terms and Conditions',
          style: MyTexts.bold18.copyWith(color: MyColors.black),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: MyColors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),

      body:
      Obx(() {
        // if (controller.isLoading.value) {
        //   return const Center(child: CircularProgressIndicator());
        // }
        //
        // if (controller.termsText.value.isEmpty) {
        //   return const Center(child: Text("No Data Found"));
        // }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // _buildMainTitle('TERMS AND CONDITIONS'),
              // const SizedBox(height: 16),
              _buildBodyText(
                '${controller.termsText.value}This document is an electronic record in terms of the Information Technology Act, 2000 and rules made thereunder as applicable and the amended provisions pertaining to electronic records in various statutes as amended by the Information Technology Act, 2000.',
              ),
              const SizedBox(height: 12),
              _buildBodyText(
                'This document is published in accordance with the provisions of Rule 3 (1) of the Information Technology (Intermediary Guidelines and Digital Media Ethics Code) Rules, 2021 that require publishing the rules and regulations, privacy policy and Terms of Use for access or usage of the Construction Technect mobile application and web platform (hereinafter referred to as the “Platform”).',
              ),
              const SizedBox(height: 24),

              _buildSection(
                '1. Terms of Use',
                'These Terms of Use (“Terms”) govern your use of the Construction Technect website, mobile application, and related services (collectively referred to as the “Platform”).\n\n'
                    'By accessing, registering, or using the Platform, you agree to be bound by these Terms, our Privacy Policy, Refund & Cancellation Policy (if applicable), and other policies as may be updated from time to time.\n\n'
                    'If you do not agree to these Terms, you must not use the Platform.',
              ),

              _buildSection(
                '2. About Construction Technect',
                'Construction Technect is a construction-focused SaaS platform that connects manufacturers, suppliers, contractors, builders, engineers, architects, project owners, equipment providers, and logistics stakeholders in a unified digital ecosystem.\n\n'
                    'The Platform provides marketplace functionality, project management tools, CRM features, ERP workflows, financial tracking, communication tools, portfolio management, and analytics dashboards.\n\n'
                    'Construction Technect acts solely as a technology platform and does not directly engage in construction contracts, supply agreements, or service execution between users.',
              ),

              _buildSection(
                '3. User Eligibility',
                'By using the Platform, you represent and warrant that:\n\n'
                    '● You are at least 18 years of age.\n'
                    '● You are legally competent to enter into a binding agreement.\n'
                    '● If registering on behalf of a company, you are authorized to act on its behalf.\n'
                    '● All information provided is accurate and complete.',
              ),

              _buildSection(
                '4. User Accounts & Verification',
                'Users may register under different roles including but not limited to:\n\n'
                    '● Admin\n'
                    '● Merchant (Manufacturer / Service Provider)\n'
                    '● Connector (Builder / Buyer / Individual User)\n\n'
                    'Construction Technect reserves the right to:\n\n'
                    '● Approve or reject any registration.\n'
                    '● Request additional verification documents.\n'
                    '● Suspend or terminate accounts found to provide false or misleading information.\n\n'
                    'Users are responsible for maintaining confidentiality of their login credentials.',
              ),

              _buildSection(
                '5. Marketplace & Transactions Disclaimer',
                'The Platform enables users to connect and collaborate.\n\n'
                    'Construction Technect:\n\n'
                    '● Is not a contractor, supplier, or agent.\n'
                    '● Does not guarantee performance, quality, or delivery of services.\n'
                    '● Is not responsible for disputes between users.\n\n'
                    'All commercial agreements, payments, contracts, and project responsibilities are solely between the respective users.',
              ),

              _buildSection(
                '6. Subscription & Payments',
                'Certain features of the Platform may be available on a subscription basis.\n\n'
                    'Users agree that:\n\n'
                    '● Subscription fees are payable as per the selected plan.\n'
                    '● Fees are non-refundable unless otherwise stated.\n'
                    '● Non-payment may result in suspension of services.\n\n'
                    'Construction Technect reserves the right to modify pricing or plans with reasonable notice.',
              ),

              _buildSection(
                '7. User Conduct',
                'Users agree not to:\n\n'
                    '● Post false, misleading, or fraudulent information.\n'
                    '● Upload unlawful, defamatory, or harmful content.\n'
                    '● Violate intellectual property rights.\n'
                    '● Attempt unauthorized access to other accounts.\n'
                    '● Disrupt or interfere with Platform security.\n\n'
                    'Violation may result in immediate termination.',
              ),

              _buildSection(
                '8. Intellectual Property',
                'All content, software, branding, logos, UI design, and system architecture of Construction Technect are the intellectual property of Construction Technect and are protected under applicable laws.\n\n'
                    'Users retain ownership of the content they upload but grant the Platform a non-exclusive license to display and process such content for operational purposes.',
              ),

              _buildSection(
                '9. Limitation of Liability',
                'To the maximum extent permitted by law, Construction Technect shall not be liable for:\n\n'
                    '● Project delays\n'
                    '● Financial losses\n'
                    '● Business interruption\n'
                    '● Data loss\n'
                    '● Indirect or consequential damages\n'
                    '● Disputes between users\n\n'
                    'Use of the Platform is at your own risk.',
              ),

              _buildSection(
                '10. Data & Privacy',
                'Your use of the Platform is also governed by our Privacy Policy.\n\n'
                    'We implement reasonable security measures; however, no system is completely secure.\n\n'
                    'Users are responsible for protecting account credentials.',
              ),

              _buildSection(
                '11. Termination',
                'Construction Technect reserves the right to suspend or terminate accounts if:\n\n'
                    '● Terms are violated\n'
                    '● Fraudulent activity is detected\n'
                    '● Legal compliance issues arise\n'
                    '● Subscription payments are not made\n\n'
                    'Users may request account deletion subject to applicable retention laws.',
              ),

              _buildSection(
                '12. Governing Law & Jurisdiction',
                'These Terms shall be governed by and construed in accordance with the laws of India.\n\n'
                    'Any disputes arising out of or in connection with these Terms shall be subject to the exclusive jurisdiction of the courts located in [Insert City, State].',
              ),

              _buildSection(
                '13. Grievance Officer (As per IT Rules 2021)',
                'In accordance with the Information Technology Act, 2000 and applicable rules, the name and contact details of the Grievance Officer are provided below:\n\n'
                    'Name: Construction Technect\n'
                    'Email: constructiontechnect@gmail.com\n\n'
                    'Users may contact the Grievance Officer for complaints, policy violations, or content-related concerns.',
              ),

              _buildSection(
                '14. Changes to Terms',
                'Construction Technect reserves the right to modify these Terms at any time.\n\n'
                    'Updated Terms will be published on the Platform. Continued use constitutes acceptance.',
              ),

              const SizedBox(height: 40),
            ],
          ),
        );
      })

    );
  }

  Widget _buildMainTitle(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: MyColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: MyColors.primary.withOpacity(0.3)),
      ),
      child: Text(
        title,
        style: MyTexts.bold16.copyWith(color: MyColors.primary),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(
          title,
          style: MyTexts.bold15.copyWith(color: MyColors.black, fontSize: 16),
        ),
        const SizedBox(height: 12),
        _buildBodyText(content),
      ],
    );
  }

  Widget _buildBodyText(String text) {
    return Text(
      text,
      style: MyTexts.medium12.copyWith(
        color: MyColors.gra54,
        height: 1.6,
        fontSize: 14,
      ),
      textAlign: TextAlign.justify,
    );
  }
}
