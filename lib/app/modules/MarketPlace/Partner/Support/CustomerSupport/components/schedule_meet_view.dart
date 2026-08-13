import 'package:construction_technect/app/core/utils/app_validate.dart';
import 'package:construction_technect/app/core/utils/common_appbar.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/core/widgets/commom_phone_field.dart';
import 'package:construction_technect/app/core/widgets/success_screen.dart';

class ScheduleMeetView extends StatefulWidget {
  const ScheduleMeetView({super.key});

  @override
  State<ScheduleMeetView> createState() => _ScheduleMeetViewState();
}

class _ScheduleMeetViewState extends State<ScheduleMeetView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _reasonController = TextEditingController();
  final _dateController = TextEditingController();
  final RxInt _isValid = (-1).obs;
  final RxBool _isLoading = false.obs;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: hideKeyboard,
      child: Scaffold(
        backgroundColor: MyColors.white,
        body: Stack(
          children: [
            // const CommonBgImage(),
            Obx(
              () => LoaderWrapper(
                isLoading: _isLoading,
                child: Column(
                  children: [
                    CommonAppBar(
                      backgroundColor: Colors.transparent,
                      title: const Text("Schedule a Meet"),
                      isCenter: false,
                      leading: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(
                          Icons.arrow_back_ios_new_sharp,
                          color: Colors.black,
                          size: 20,
                        ),
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Submit your details to schedule a meeting with our support team.",
                                style: MyTexts.regular14.copyWith(color: MyColors.grey),
                              ),
                              const Gap(24),
                              CommonTextField(
                                controller: _nameController,
                                headerText: 'Full Name',
                                hintText: "Enter your full name",
                                validator: (val) => Validate.validateNull(val, "Full Name"),
                              ),
                              const Gap(16),
                              CommonTextField(
                                controller: _emailController,
                                headerText: 'Email Address',
                                hintText: "Enter your email",
                                validator: (val) => Validate.validateEmail(val),
                              ),
                              const Gap(16),
                              CommonPhoneField(
                                headerText: 'Phone Number',
                                controller: _phoneController,
                                focusNode: FocusNode(),
                                isValid: _isValid,
                              ),
                              const Gap(16),
                              GestureDetector(
                                onTap: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now().add(const Duration(days: 1)),
                                    firstDate: DateTime.now(),
                                    lastDate: DateTime.now().add(const Duration(days: 30)),
                                  );
                                  if (date != null) {
                                    setState(() {
                                      _dateController.text =
                                          "${date.day}/${date.month}/${date.year}";
                                    });
                                  }
                                },
                                child: AbsorbPointer(
                                  child: CommonTextField(
                                    controller: _dateController,
                                    headerText: 'Preferred Date',
                                    hintText: "Select Date",
                                    suffixIcon: const Icon(Icons.calendar_today, size: 20),
                                    validator: (val) =>
                                        Validate.validateNull(val, "Preferred Date"),
                                  ),
                                ),
                              ),
                              const Gap(16),
                              CommonTextField(
                                controller: _reasonController,
                                headerText: 'Reason for Meeting',
                                hintText: "Briefly describe your query",
                                maxLine: 3,
                                validator: (val) => Validate.validateNull(val, "Reason"),
                              ),
                              const Gap(32),
                              RoundedButton(
                                buttonName: "Submit Request",
                                onTap: () async {
                                  if (_formKey.currentState!.validate()) {
                                    _isLoading.value = true;
                                    // Simulate API call
                                    await Future.delayed(const Duration(seconds: 2));
                                    _isLoading.value = false;

                                    Get.to(
                                      () => SuccessScreen(
                                        header: "Meeting request submitted successfully!",
                                        onTap: () {
                                          Get.back(); // Close SuccessScreen
                                          Get.back(); // Close ScheduleMeetView
                                        },
                                      ),
                                    );
                                  }
                                },
                              ),
                              const Gap(20),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
