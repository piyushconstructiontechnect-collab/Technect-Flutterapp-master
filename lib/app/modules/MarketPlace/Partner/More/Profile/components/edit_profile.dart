import 'dart:io';

import 'package:construction_technect/app/core/utils/CommonConstant.dart';
import 'package:construction_technect/app/core/utils/common_appbar.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:image_picker/image_picker.dart';

// ─────────────────────────────────────────────────────────────
// EditProfile Widget
// Works for both merchant (partner) and connector roles.
// Sends firstName, lastName, and optional profile photo to
// POST /v1/api/auth/profiles/user-info  (multipart/form-data)
// ─────────────────────────────────────────────────────────────

class EditProfile extends StatelessWidget {
  final EditProfileController eController = Get.put(EditProfileController());

  @override
  Widget build(BuildContext context) {
    return LoaderWrapper(
      isLoading: eController.isLoading,
      child: GestureDetector(
        onTap: hideKeyboard,
        child: Scaffold(
          backgroundColor: Colors.white,
          resizeToAvoidBottomInset: true,
          body: Stack(
            children: [
              // Background image
              Container(
                width: double.infinity,
                height: double.infinity,
                decoration: const BoxDecoration(
                  image: DecorationImage(image: AssetImage(Asset.moreIBg), fit: BoxFit.cover),
                ),
              ),
              Column(
                children: [
                  CommonAppBar(
                    backgroundColor: Colors.transparent,
                    title: const Text('Edit Profile'),
                    isCenter: false,
                    leading: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Padding(
                        padding: EdgeInsets.zero,
                        child: Icon(Icons.arrow_back_ios_new_sharp, color: Colors.black, size: 20),
                      ),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Form(
                          key: eController.formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Gap(24),

                              // ── Profile Photo ──────────────────────────
                              Center(
                                child: Stack(
                                  alignment: Alignment.bottomRight,
                                  children: [
                                    GestureDetector(
                                      onTap: () => eController.pickImageBottomSheet(),
                                      child: Obx(() {
                                        // Show locally-picked image first
                                        if (eController.selectedImage.value != null) {
                                          return ClipOval(
                                            child: Image.file(
                                              eController.selectedImage.value!,
                                              width: 90,
                                              height: 90,
                                              fit: BoxFit.cover,
                                            ),
                                          );
                                        }

                                        // Fall back to existing remote / local image
                                        final imagePath = eController.image.value;
                                        if (imagePath.isEmpty) {
                                          return CircleAvatar(
                                            radius: 45,
                                            backgroundColor: MyColors.grayEA,
                                            child: SvgPicture.asset(
                                              Asset.add,
                                              height: 24,
                                              width: 24,
                                            ),
                                          );
                                        }

                                        return ClipOval(
                                          child: getImageView(
                                            finalUrl: imagePath,
                                            height: 90,
                                            width: 90,
                                            fit: BoxFit.cover,
                                          ),
                                        );
                                      }),
                                    ),

                                    // Edit icon badge
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: GestureDetector(
                                        onTap: () => eController.pickImageBottomSheet(),
                                        child: Container(
                                          height: 32,
                                          width: 32,
                                          decoration: const BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(4.0),
                                            child: SvgPicture.asset(
                                              Asset.edit,
                                              height: 12,
                                              width: 12,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              Gap(3.h),

                              // ── First Name ─────────────────────────────
                              CommonTextField(
                                hintText: "Enter your first name",
                                headerText: "First Name",
                                controller: eController.fNameController,
                                autofillHints: const [AutofillHints.givenName],
                                inputFormatters: [
                                  LengthLimitingTextInputFormatter(30),
                                  NameInputFormatter(),
                                ],
                                validator: (value) => validateName(value, fieldName: "first name"),
                              ),

                              Gap(2.h),

                              // ── Last Name ──────────────────────────────
                              CommonTextField(
                                hintText: "Enter your last name",
                                headerText: "Last Name",
                                controller: eController.lNameController,
                                autofillHints: const [AutofillHints.familyName],
                                inputFormatters: [
                                  LengthLimitingTextInputFormatter(30),
                                  NameInputFormatter(),
                                ],
                                validator: (value) => validateName(value, fieldName: "last name"),
                              ),

                              Gap(4.h),

                              // ── Update Button ──────────────────────────
                              Obx(() => RoundedButton(
                                isLoading: eController.isLoading.value,
                                buttonName: "Update",
                                onTap: () async {
                                  if (eController.formKey.currentState!.validate()) {
                                    await eController.updateProfile();
                                  }
                                },
                              )),

                              const Gap(40),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// EditProfileController
// ─────────────────────────────────────────────────────────────

class EditProfileController extends GetxController {
  final formKey = GlobalKey<FormState>();

  final fNameController = TextEditingController();
  final lNameController = TextEditingController();

  RxString image = "".obs;
  Rx<File?> selectedImage = Rx<File?>(null);

  final ImagePicker _picker = ImagePicker();
  final ApiManager _apiManager = ApiManager();
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Pre-fill from CommonController — works for both merchant & connector
    final common = Get.find<CommonController>();
    fNameController.text = common.userFirstName;
    lNameController.text = common.userLastName;
    image.value = common.userImage;
  }

  @override
  void onClose() {
    fNameController.dispose();
    lNameController.dispose();
    super.onClose();
  }

  // ── Image Picker ──────────────────────────────────────────

  void pickImageBottomSheet() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: MyColors.gray2E),
              title: Text("Camera", style: MyTexts.medium15.copyWith(color: MyColors.gray2E)),
              onTap: () {
                Get.back();
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo, color: MyColors.gray2E),
              title: Text("Gallery", style: MyTexts.medium15.copyWith(color: MyColors.gray2E)),
              onTap: () {
                Get.back();
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile == null) return;
    final compressedFile = await CommonConstant().compressImage(File(pickedFile.path));
    selectedImage.value = File(compressedFile.path);
  }

  // ── Update Profile ────────────────────────────────────────
  Future<bool> updateProfile() async {
    isLoading.value = true;

    try {
      final Map<String, dynamic> fields = {
        'firstName': fNameController.text.trim(),
        'lastName': lNameController.text.trim(),
      };

      List<MapEntry<String, String>>? files;

      if (selectedImage.value != null && selectedImage.value!.path.isNotEmpty) {
        files = [MapEntry('file', selectedImage.value!.path)];
      }

      final response = await _apiManager.patchMultipart(
        url: '/v1/api/auth/profiles/user-info',
        fields: fields,
        files: files,
      );

      // ✅ Check response (VERY IMPORTANT)
      if (response != null && response['success'] == true) {
        final common = Get.find<CommonController>();
        final userData = response['data']?['user'] ?? response['user'];

        if (userData != null) {
          common.updateLocalUserData(userData);
        }

        isLoading.value = false;
        Get.back(closeOverlays: true); // Force close overlays and navigate back
        return true;
      } else {
        SnackBars.errorSnackBar(content: "Update failed!");
        return false;
      }
    } catch (e, stackTrace) {
      print("ERROR: $e");
      print("STACKTRACE: $stackTrace");

      SnackBars.errorSnackBar(content: "Update failed: $e");
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
