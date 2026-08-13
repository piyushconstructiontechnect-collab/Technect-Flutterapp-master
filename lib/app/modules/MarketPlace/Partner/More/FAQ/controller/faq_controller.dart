import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/FAQ/model/faq_model.dart';


class FAQController extends GetxController {
  final isLoading = false.obs;

  final RxList<FAQ> faqList = <FAQ>[].obs;
  RxList selectedIndex = [].obs;
  final faqError = "".obs;

  final RxList<FAQ> staticFaqs = [
    FAQ(
      question: 'What is Construction Technect?',
      answer:
          'Construction Technec is an informational mobile application designed to provide construction-related information, guidance, and technical resources to users.',
    ),
    FAQ(
      question: 'Do I need to create an account?',
      answer:
          'Yes. Users must register with their name, email address, and phone number to access app features and personalized content.',
    ),
    FAQ(
      question: 'Why do you collect my personal information?',
      answer:
          'We collect basic information (name, email, phone number) to:\n● Create and manage your account\n● Provide app functionality\n● Improve user experience\n● Ensure security and prevent misuse\nWe do not sell your personal data.',
    ),
    FAQ(
      question: 'Does the app show advertisements?',
      answer:
          'Yes. The app displays advertisements through Google AdMob. Ads help us keep the app free for users. You can manage ad personalization through your device settings.',
    ),
    FAQ(
      question: 'Does the app use Firebase?',
      answer:
          'Yes. We use Firebase services for:\n● Secure login authentication\n● Analytics\n● Crash reporting\n● Performance monitoring\nFirebase is a Google service and follows Google’s privacy standards.',
    ),
    FAQ(
      question: 'Is my data secure?',
      answer:
          'Yes. We use industry-standard security measures and encryption in transit to protect your information. However, no system is 100% secure.',
    ),
    FAQ(
      question: 'Can I delete my account?',
      answer:
          'Yes. You can request account deletion by contacting us via email. Once verified, your account and associated data will be permanently deleted.\nContact Email: constructiontechnect@gmail.com',
    ),
    FAQ(
      question: 'Do you share my personal data?',
      answer:
          'We do not sell or rent your data. Limited data may be shared with trusted service providers like Google Firebase and AdMob to operate the app.',
    ),
    FAQ(
      question: 'Is this app suitable for children?',
      answer:
          'Construction Technect is not intended for children under 13 years of age. We do not knowingly collect data from children.',
    ),
    FAQ(
      question: 'How can I contact support?',
      answer:
          'You can contact us via email:\n📧 constructiontechnect@gmail.com\nWe aim to respond within 48 hours.',
    ),
    FAQ(
      question: 'How do I manage my data or withdraw consent?',
      answer:
          'You can:\n● Request data access\n● Request correction\n● Request account deletion\n● Withdraw consent\nBy contacting our support email.',
    ),
  ].obs;

  Future<void> fetchFaqs() async {
    try {
      isLoading.value = true;
      faqError.value = "";

      // Check cache first (Local Storage)
      final cachedData = myPref.getFAQData();
      if (cachedData != null &&
          cachedData.data != null &&
          cachedData.data!.isNotEmpty) {
        faqList.assignAll(cachedData.data ?? []);
      }

      // Mock Test Response
      final mockJson = {
        "success": true,
        "data": [
          {
            "id": "f16bffdd-2323-4833-a8ca-0cb25ad6d3eb",
            "question": "how can i login?",
            "answer": "just enter complete your all detailes.",
            "category": null,
            "isActive": true,
            "createdAt": "2026-03-13T04:51:11.110Z",
            "updatedAt": "2026-03-13T04:51:11.110Z"
          }
        ]
      };

      await Future.delayed(const Duration(seconds: 1)); // Simulate network request

      final FAQModel response = FAQModel.fromJson(mockJson);

      if (response.success == true && response.data != null) {
        faqList.assignAll(response.data!);
        // Store in local storage ok
        myPref.setFAQData(response);
      } else {
        if (faqList.isEmpty) {
          faqError.value = "Failed to load FAQs. Please try again later.";
        }
      }
    } catch (e) {
      if (faqList.isEmpty) {
        faqError.value = "An error occurred while fetching FAQs.";
      }
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchFaqs();
  }
}
