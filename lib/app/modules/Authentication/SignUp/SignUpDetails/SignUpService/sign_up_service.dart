import "dart:developer";

import 'package:construction_technect/app/core/apiManager/endpoints.dart';
import 'package:construction_technect/app/core/apiManager/manage_api.dart';
import 'package:construction_technect/app/core/utils/custom_snackbar.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/model/aadhar_details_model.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/model/aadhar_sendotp_model.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/model/complete_signup_model.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/model/gst_details_model.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/model/verify_otp_model.dart';
import 'package:construction_technect/app/routes/app_pages.dart';
import 'package:get/get.dart';

class MainSignUpService extends GetxService {
  final ManageApi _manageApi = Get.find<ManageApi>();

  Future<void> tempSignUp(String mobileNumber, String email, String countryCode) async {
    try {
      final response = await _manageApi.postObjectBeforeSignUp(
        url: Endpoints.signUpUserPhone,
        body: {
          if (email.isNotEmpty) "email": email,
          if (mobileNumber.isNotEmpty) "phone": mobileNumber,
          if (mobileNumber.isNotEmpty && countryCode.isNotEmpty) "countryCode": countryCode,
        },
      );

      final data = response ?? {};
      if (data["success"] == true) {
        SnackBars.successSnackBar(content: "OTP sent Successfully");
        /*   if (signUpResponse.data?.token != null) {
          myPref.setToken(signUpResponse.data!.token!);
        }
        if (signUpResponse.data?.user != null) {
          myPref.setUserModel(signUpResponse.data!.user!);
        } */
        log("AllData $data");
        // if (Get.isBottomSheetOpen == true) {
        //   Get.back();
        // }
        Get.toNamed(Routes.OTP_Verification);
      }
      //
    } catch (e, st) {
      throw Exception('Error in Sign Up: $e , $st');
    }
  }

  Future<VerifyOTPModel> verifyOtp({
    required String countryCode,
    required String mobileNumber,
    required String otp,
  }) async {
    try {
      final response = await _manageApi.postObjectBeforeSignUp(
        url: Endpoints.verifyOTP,
        body: {"countryCode": countryCode, "phone": mobileNumber, "otp": otp},
      );

      return VerifyOTPModel.fromJson(response);
    } catch (e, st) {
      throw Exception('Error in verifyOtp: $e , $st');
    }
  }

  Future<DetailsGST> verifyGST({required String gstNumber}) async {
    try {
      final response = await _manageApi.postObject(
        url: Endpoints.verifyGST,
        body: {"gstNumber": gstNumber},
      );
      log("GST $response");
      return DetailsGST.fromJson(response);
    } catch (e, st) {
      throw Exception('Error in verifying GST: $e , $st');
    }
  }

  Future<CompleteSignUpModel> completeSignUp({
    required String roleName,
    required String firstName,
    required String lastName,
    required String password,
    required String confirmPassword,
    required String designation,
    Map<String, dynamic>? address,
    String? fcmToken,
    String? deviceType,
    String? deviceInfo,
    String? referralCode,
  }) async {
    try {
      final Map<String, dynamic> body = {
        "firstName": firstName,
        "lastName": lastName,
        "role": roleName,
        "designation": designation,
        "password": password,
        "confirmPassword": confirmPassword,
        "address": address ?? {},
        "referralCode": referralCode ?? "",
        "fcmToken": fcmToken ?? "",
        "deviceType": deviceType ?? "",
        "deviceInfo": deviceInfo ?? deviceType ?? "",
      };

      final response = await _manageApi.postObject(url: Endpoints.completeSignUp, body: body);
      log("Res123");
      log(response.toString());
      return CompleteSignUpModel.fromJson(response);
    } catch (e, st) {
      throw Exception('Error in Signing Up: $e , $st');
    }
  }

  Future<AadharSendOTPModel> sendAadharOTP({required String aadharNumber}) async {
    try {
      final response = await _manageApi.postObject(
        url: Endpoints.aadharVerify,
        body: {"aadharNumber": aadharNumber},
      );
      log("OTP , $response");
      return AadharSendOTPModel.fromJson(response);
    } catch (e, st) {
      throw Exception('Error in Sending OTP: $e , $st');
    }
  }

  Future<AadharDetailsModel> veriAadharOTP({required String otp}) async {
    try {
      final response = await _manageApi.postObject(
        url: Endpoints.aadharOTPVerify,
        body: {"otp": otp},
      );
      log("OTP 123 $response");
      return AadharDetailsModel.fromJson(response);
    } catch (e, st) {
      throw Exception('Error in Verifying OTP: $e , $st');
    }
  }

  Future<bool> checkEmailAvailability(String email) async {
    try {
      final response = await _manageApi.postObjectBeforeSignUp(
        url: Endpoints.checkEmail,
        body: {"email": email},
      );
      // If the response is not null and we don't get an error, it's typically a 201 Created as per the user
      return response != null && response["success"] == true;
    } catch (e) {
      log("checkEmailAvailability error: $e");
      return false;
    }
  }

  Future<dynamic> checkPhoneAvailability(String phone) async {
    try {
      final response = await _manageApi.postObjectBeforeSignUp(
        url: Endpoints.checkPhone,
        body: {"phone": phone},
      );
      
      if (response != null) {
        final data = response["data"];
        if (data is Map && data.containsKey("action")) {
            if (data["action"] == "reactivate") {
                return "Your account is deactivated. Please contact support to reactivate.";
            }
        }
        if (response["success"] == false) {
           return response["message"] ?? "This mobile number is already registered";
        }
        return true;
      }
      return false;
    } catch (e) {
      log("checkPhoneAvailability error: $e");
      return false;
    }
  }
}
