import 'package:construction_technect/app/core/utils/imports.dart';

import 'package:construction_technect/app/modules/MarketPlace/Partner/More/PrivacyPolicy/controllers/privacy_policy_controller.dart';

class PrivacyPolicyView extends GetView<PrivacyPolicyController> {
  const PrivacyPolicyView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Privacy Policy',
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
        body: Obx(() {
          // if (controller.isLoading.value) {
          //   return const Center(child: CircularProgressIndicator());
          // }
          //
          // if (controller.privacyText.value.isEmpty) {
          //   return const Center(child: Text("No Data Found"));
          // }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // _buildMainTitle('PRIVACY POLICY'),
                // const SizedBox(height: 16),
                Text(
                  'Construction Technect',
                  style: MyTexts.bold16.copyWith(color: MyColors.black),
                ),
                const SizedBox(height: 4),
                Text(
                  'Effective Date: 01 March 2026',
                  style: MyTexts.medium12.copyWith(color: MyColors.gra54),
                ),
                const SizedBox(height: 16),
                _buildBodyText(
                  'Construction Technect ("we", "our", or "us") operates the Construction Technect mobile application (the "App"). This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you use our App.',
                ),
                const SizedBox(height: 12),
                _buildBodyText(
                  '${controller.privacyText.value}By using the App, you agree to the collection and use of information in accordance with this policy.',
                ),

                _buildSection(
                  '1. Information We Collect',
                  'a) Personal Information (Login Information)\n'
                      'When you register or log in, we may collect:\n'
                      '● Full Name\n'
                      '● Email Address\n'
                      '● Phone Number\n'
                      '● Password (encrypted and securely stored)\n\n'
                      'b) Device & Technical Information\n'
                      'We may automatically collect:\n'
                      '● Device model and manufacturer\n'
                      '● Operating system version\n'
                      '● IP address\n'
                      '● Unique device identifiers\n'
                      '● Mobile network information\n\n'
                      'c) Usage Information\n'
                      '● Pages visited\n'
                      '● Features used\n'
                      '● Time spent in the app\n'
                      '● Crash reports and performance data',
                ),

                _buildSection(
                  '2. How We Use Your Information',
                  'We use the collected information to:\n'
                      '● Create and manage user accounts\n'
                      '● Provide and maintain app functionality\n'
                      '● Improve user experience\n'
                      '● Display relevant advertisements\n'
                      '● Analyze usage and improve performance\n'
                      '● Respond to customer support inquiries\n'
                      '● Prevent fraud and enhance security',
                ),

                _buildSection(
                  '3. Firebase Services',
                  'We use Firebase services provided by Google for:\n'
                      '● Authentication (Login Management)\n'
                      '● Analytics\n'
                      '● Crash Reporting\n'
                      '● Cloud Database (if applicable)\n\n'
                      'Firebase may collect certain device and usage data in accordance with Google’s Privacy Policy.\n'
                      'Learn more: https://policies.google.com/privacy',
                ),

                _buildSection(
                  '4. Advertising (AdMob)',
                  'Our App uses Google AdMob to display advertisements.\n'
                      'AdMob may collect:\n'
                      '● Device identifiers\n'
                      '● Advertising ID\n'
                      '● Usage data\n'
                      '● IP address\n\n'
                      'This helps deliver personalized and non-personalized ads. You can opt out of personalized ads through your device settings.',
                ),

                _buildSection(
                  '5. Data Sharing and Disclosure',
                  'We do not sell or rent your personal information. We may share information with:\n'
                      '● Google services (Firebase, AdMob)\n'
                      '● Service providers who help operate the app\n'
                      '● Legal authorities if required by law',
                ),

                _buildSection(
                  '6. Data Security',
                  'We implement appropriate technical and organizational security measures to protect your personal data. However, no electronic transmission or storage system is 100% secure.',
                ),

                _buildSection(
                  '7. Data Retention',
                  'We retain your information as long as your account is active or as necessary to provide services. You may request deletion of your account at any time.',
                ),

                _buildSection(
                  '8. Children’s Privacy',
                  'Our App is not directed to children under 13. We do not knowingly collect personal information from children under 13. If we become aware that such information has been collected, we will delete it immediately.',
                ),

                _buildSection(
                  '9. Your Rights',
                  'You have the right to:\n'
                      '● Access your data\n'
                      '● Correct inaccurate data\n'
                      '● Request deletion of your data\n'
                      '● Withdraw consent\n\n'
                      'To request data deletion, contact us using the email below.',
                ),

                _buildSection(
                  '10. Changes to This Policy',
                  'We may update this Privacy Policy from time to time. Changes will be posted with an updated effective date.',
                ),

                _buildSection(
                  '11. Contact Us',
                  'If you have any questions about this Privacy Policy, contact us at:\n'
                      '📧 Email: constructiontechnect@gmail.com',
                ),

                const SizedBox(height: 40),
              ],
            ),
          );
        }),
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
