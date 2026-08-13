import 'package:construction_technect/app/core/utils/common_appbar.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/core/widgets/common_dropdown.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/Profile/components/add_certificate.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Support/CustomerSupport/controller/create_new_ticket_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Support/CustomerSupport/models/SupportTicketCategoriesModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Support/CustomerSupport/models/SupportTicketPrioritiesModel.dart';

class CreatNewTicket extends GetView<CreateNewTicketController> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: hideKeyboard,
      child: LoaderWrapper(
        isLoading: controller.isLoading,
        child: Scaffold(
          backgroundColor: MyColors.white,
          body: Stack(
            children: [
              const CommonBgImage(),
              Column(
                children: [
                  CommonAppBar(
                    backgroundColor: Colors.transparent,
                    title: const Text("Create New Ticket"),
                    isCenter: false,
                    leading: GestureDetector(
                      onTap: () {
                        Get.back();
                      },
                      child: const Padding(
                        padding: EdgeInsets.zero,
                        child: Icon(
                          Icons.arrow_back_ios_new_sharp,
                          color: Colors.black,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Form(
                              key: controller.formKey,
                              child: Column(
                                children: [
                                  CommonDropdown<SupportCategory>(
                                    headerText: 'Select Category',
                                    itemLabel: (item) => item.name,
                                    items: controller.categories,
                                    selectedValue: controller.selectedCategory,
                                    onChanged: controller.onCategorySelected,
                                    hintText: 'Select Category',
                                    validator: (val) {
                                      if (val == null) {
                                        return 'Please select a category';
                                      }
                                      return null;
                                    },
                                  ),

                                  SizedBox(height: 2.h),
                                  CommonDropdown<SupportPriority>(
                                    headerText: 'Select Priority',
                                    itemLabel: (item) => item.name,
                                    items: controller.priorities,
                                    selectedValue: controller.selectedPriority,
                                    onChanged: controller.onPrioritySelected,
                                    hintText: 'Select Priority',
                                    validator: (val) {
                                      if (val == null) {
                                        return 'Please select a priority';
                                      }
                                      return null;
                                    },
                                  ),

                                  SizedBox(height: 2.h),
                                  CommonTextField(
                                    headerText: 'Subject',
                                    controller: controller.subjectController,
                                    keyboardType: TextInputType.text,
                                    hintText: "Enter your subject",
                                    validator: (value) {
                                      if ((value ?? "").isEmpty) {
                                        return "Please enter a subject";
                                      } else if (value!.length < 5) {
                                        return "Subject must be at least 5 characters long";
                                      }
                                      return null;
                                    },
                                  ),
                                  SizedBox(height: 2.h),
                                  CommonTextField(
                                    headerText: 'Description',
                                    hintText: "Enter your description",
                                    controller:
                                        controller.descriptionController,
                                    maxLine: 3,
                                    validator: (value) {
                                      if ((value ?? "").isEmpty) {
                                        return "Please enter a description";
                                      } else if (value!.length < 10) {
                                        return "Description must be at least 10 characters long";
                                      }
                                      return null;
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 30),
            child: Obx(
              () => RoundedButton(
                buttonName: 'Submit',
                onTap: controller.isSubmitting.value
                    ? null
                    : () async {
                        if (controller.formKey.currentState!.validate()) {
                          await controller.submitTicket();
                        }
                      },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
