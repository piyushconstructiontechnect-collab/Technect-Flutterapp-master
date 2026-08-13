import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/views/sign_up_details_view.dart';

class BasicInfoController extends GetxController {
  final formKey = GlobalKey<FormState>();

  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final designationController = TextEditingController(); // Used if 'Others' is selected
  final otherDesignationController = TextEditingController();

  final firstNameFocus = FocusNode();
  final lastNameFocus = FocusNode();
  final designationFocus = FocusNode();

  final List<String> designationOptions = [
    'manufacturer',
    'Architect',
    'designer',
    'Company',
    'Contractors',
    'Civil engineer',
    'House owner',
    'Others',
  ];

  final RxnString selectedDesignation = RxnString();
  final RxBool showOtherDesignation = false.obs;
  final isButtonEnabled = false.obs;

  @override
  void onInit() {
    super.onInit();

    firstNameController.addListener(_validateForm);
    lastNameController.addListener(_validateForm);
    otherDesignationController.addListener(_validateForm);
    ever(selectedDesignation, (_) => _validateForm());
  }

  void _validateForm() {
    bool isDesignationValid = false;
    if (selectedDesignation.value != null) {
      if (selectedDesignation.value == 'Others') {
        isDesignationValid = otherDesignationController.text.trim().isNotEmpty;
      } else {
        isDesignationValid = true;
      }
    }

    isButtonEnabled.value =
        firstNameController.text.trim().isNotEmpty &&
        lastNameController.text.trim().isNotEmpty &&
        isDesignationValid;
  }

  Future<void> onContinue() async {
    if (formKey.currentState!.validate()) {
      // Set the effective designation
      if (selectedDesignation.value != 'Others') {
        designationController.text = selectedDesignation.value ?? "";
      } else {
        designationController.text = otherDesignationController.text.trim();
      }

      myPref.setFirstName(firstNameController.text.trim());
      myPref.setLastName(lastNameController.text.trim());
      myPref.setDesignation(designationController.text.trim());

      if (Get.isOverlaysOpen) {
        Get.back();
        await Future.delayed(const Duration(milliseconds: 300));
      }

      Get.bottomSheet(
        const SignUpDetailsView(),
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
      );
    }
  }

  @override
  void onClose() {
    firstNameController.dispose();
    lastNameController.dispose();
    designationController.dispose();
    otherDesignationController.dispose();
    firstNameFocus.dispose();
    lastNameFocus.dispose();
    designationFocus.dispose();
    super.onClose();
  }
}
