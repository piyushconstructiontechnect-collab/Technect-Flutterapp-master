import 'dart:developer';

import 'package:construction_technect/app/core/services/app_service.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/model/complete_signup_model.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpRole/views/sign_up_role_bottom_sheet.dart';
import 'package:construction_technect/app/modules/Authentication/login/controllers/login_controller.dart';
import 'package:construction_technect/app/modules/CRM/bottom/controllers/bottom_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ConnectorProfile/controllers/connector_profile_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ConnectorProfile/services/AddKycService.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ConnectorSelectedProduct/services/ConnectorSelectedProductServices.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/models/profile_model.dart'
    as connector;
import 'package:construction_technect/app/modules/MarketPlace/Connector/WishList/services/WishListService.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/ConstructionService/services/ConstructionLineServices.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/AddDeliveryAddress/models/delivery_address_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/AddDeliveryAddress/services/delivery_address_service.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/ProfileModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/services/HomeService.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/TeamAndRole/RoleManagement/models/GetTeamListModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/TeamAndRole/RoleManagement/services/GetAllRoleService.dart';
import 'package:construction_technect/app/modules/vrm/bottom/controllers/bottom_controller.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class CommonController extends GetxController {
  final AppHiveService _appHiveService = Get.find<AppHiveService>();
  final hasProfileComplete = false.obs;
  final isLoading = false.obs;
  Rx<ProfileModel> profileData = ProfileModel().obs;
  Rx<connector.ProfileModel> profileDataM = connector.ProfileModel().obs;
  RxBool isCrm = true.obs;
  final _userMainModelRx = Rxn<UserMainModel>();
  UserMainModel? get userMainModel => _userMainModelRx.value;
  RxList<DeliveryAddressData> addresses = <DeliveryAddressData>[].obs;
  RxBool isLoadingAddresses = false.obs;
  Rx<LatLng> currentPosition = const LatLng(21.1702, 72.8311).obs;
  RxString selectedAddress = ''.obs;
  RxSet<String> wishlistedProductIds = <String>{}.obs;
  final profileTimestamp = 0.obs;
  final isMockMode = kDebugMode.obs; // Defaults to true only in debug mode
  final isGuestMode = false.obs;

  bool checkGuestAndRedirect(BuildContext context) {
    if (isGuestMode.value) {
      Get.dialog(
        AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text("Login Required", style: TextStyle(fontWeight: FontWeight.bold)),
          content: const Text(
            "Please login to your account to perform this action and access full features.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                Get.back();
                // Clear guest token and redirect to role selection
                myPref.setToken("");
                _appHiveService.setToken("");
                isGuestMode.value = false;
                Get.offAllNamed(Routes.ON_BOARDING);
                Future.delayed(const Duration(milliseconds: 300), () {
                  Get.bottomSheet(
                    SignUpRoleBottomSheet(),
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                  );
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B2F62),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text("Login Now", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
      return true;
    }
    return false;
  }

  void switchToCrm(bool inScreen) {
    if (isCrm.value) {
      Get.offAllNamed(Routes.CRM_MAIN);
      if (inScreen) {
        Get.lazyPut(() => CRMBottomController());
        Get.find<CRMBottomController>().changeTab(1);
      }
      log('Navigated to CRM Main');
    } else {
      Get.offAllNamed(Routes.VRM_MAIN);

      if (inScreen) {
        Get.lazyPut(() => VRMBottomController());
        Get.find<VRMBottomController>().changeTab(1);
      }
      log('Navigated to VRM Main');
    }
  }

  Future<void> getCurrentLocation() async {
    try {
      isLoading.value = true;

      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        SnackBars.errorSnackBar(
          content: 'Location services are disabled. Please enable location services.',
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          SnackBars.errorSnackBar(content: 'Location permissions are denied.');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        SnackBars.errorSnackBar(content: 'Location permissions are permanently denied.');
        return;
      }

      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );

      currentPosition.value = LatLng(position.latitude, position.longitude);
      _getAddressFromCoordinates(position.latitude, position.longitude);
    } catch (e) {
      SnackBars.errorSnackBar(content: 'Error getting current location: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _getAddressFromCoordinates(double lat, double lng) async {
    try {
      final List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final Placemark place = placemarks[0];
        final String address =
            '${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.country}';
        selectedAddress.value = address;
      }
    } catch (e) {
      selectedAddress.value = 'Address not found';
    }
  }

  void switchToCrmMain() {
    if (isCrm.value) {
      Get.lazyPut(() => CRMBottomController());

      Get.find<CRMBottomController>().changeTab(1);
      log('Navigated to CRM Screen');
    } else {
      Get.lazyPut(() => VRMBottomController());
      Get.find<VRMBottomController>().changeTab(1);
      log('Navigated to VRM Screen');
    }
  }

  RxString getCurrentAddress() {
    // 1. Check for Default Address first
    if (myPref.role.val == "partner") {
      final addressesList = profileData.value.data?.addresses;
      if (addressesList != null && addressesList.isNotEmpty) {
        final defaultAddr = addressesList.firstWhereOrNull((e) => e.isDefault == true);
        if (defaultAddr != null) {
          return '${defaultAddr.fullAddress}, ${defaultAddr.landmark ?? ''}'.obs;
        }
      }
    } else {
      final siteLocations = profileData.value.data?.siteLocations;
      if (siteLocations != null && siteLocations.isNotEmpty) {
        final defaultSite = siteLocations.firstWhereOrNull((e) => e.isDefault == true);
        if (defaultSite != null) {
          return '${defaultSite.fullAddress}, ${defaultSite.landmark ?? ''}'.obs;
        }
      }
    }

    // 2. Fallback: Check if there's any address in the list at all (take the first one)
    if (addresses.isNotEmpty) {
      final firstAddr = addresses[0];
      return firstAddr.fullAddress.obs;
    }

    // 3. Fallback to GPS locally selected address
    if (selectedAddress.value.isNotEmpty) {
      return selectedAddress.value.obs;
    }

    return 'No address found'.obs;
  }

  RxString getDeliveryLocation() {
    final siteLocations = profileData.value.data?.siteLocations;
    if (siteLocations != null && siteLocations.isNotEmpty) {
      final int index = siteLocations.indexWhere((e) => e.isDefault == true);
      final address = index != -1 ? siteLocations[index] : siteLocations[0];

      return '${address.fullAddress}, ${address.landmark ?? ''}'.obs;
    }
    return 'No address found'.obs;
  }

  RxString getManufacturerAddress() {
    final addresses = profileData.value.data?.addresses;
    if (addresses != null && addresses.isNotEmpty) {
      final int index = addresses.indexWhere((e) => e.isDefault == true);
      final address = index != -1 ? addresses[index] : addresses[0];

      return '${address.fullAddress}, ${address.landmark ?? ''}'.obs;
    }
    return 'No manufacturer address found'.obs;
  }

  Future<void> refreshProfile() async {
    profileTimestamp.value = DateTime.now().millisecondsSinceEpoch;
    if (isGuestMode.value) {
      log("Skipping refreshProfile: Guest Mode");
      return;
    }

    if (myPref.role.val == "partner") {
      await fetchProfileData();
    } else {
      await fetchProfileDataM();
      try {
        log("🌐 Refreshing POC/Persona data for Connector");
        final personaResponse = await AddKycService().getProfileId();
        myPref.setPersonaData(personaResponse.toJson());

        // Find profileId and fetch point of contact details if available
        final connectorProfile = personaResponse.profiles?.firstWhereOrNull(
          (e) => (e.profileType ?? "").toLowerCase() == "connector",
        );
        if (connectorProfile?.profileId != null) {
          myPref.setProfileId(connectorProfile!.profileId!);
          // This call populates the POC data which point_of_contact views rely on
          final pocResponse = await AddKycService().getPointOfContact(connectorProfile.profileId!);

          // If ConnectorProfileController is already in memory, update its Rx variables
          if (Get.isRegistered<ConnectorProfileController>()) {
            final procController = Get.find<ConnectorProfileController>();
            procController.personaData.value = personaResponse;
            procController.profileDatas.value = pocResponse;
          }
        }
      } catch (e) {
        log("Error refreshing POC during profile refresh: $e");
      }
    }
  }

  final HomeService homeService = Get.find<HomeService>();

  void clearProfileCache() {
    myPref.setProfileData({});
    profileData.value = ProfileModel();
    log("🗑️ Profile cache cleared globally");
  }

  Future<void> fetchProfileData({bool forceRefresh = false}) async {
    if (myPref.getToken().isEmpty || isGuestMode.value) {
      log("Skipping fetchProfileData: No token or Guest Mode");
      return;
    }
    try {
      final cachedData = myPref.getProfileData();
      if (cachedData == null || forceRefresh) {
        isLoading.value = true;
        final profileResponse = await homeService.getProfile();
        log("Fetching");
        if (profileResponse.success == true && profileResponse.data?.user != null) {
          profileData.value = profileResponse;
          profileTimestamp.value = DateTime.now().millisecondsSinceEpoch;
          log('🌐profileData : ${profileData.value.data}');

          myPref.setProfileData(profileResponse.toJson());
          if (profileResponse.data?.merchantProfile?.id != null) {
            myPref.setProfileId(profileResponse.data!.merchantProfile!.id!.toString());
          }
          if (profileResponse.data?.user != null) {
            final user = profileResponse.data!.user!;
            myPref.setUserModel(
              UserMainModel(
                id: user.id?.toString(),
                firstName: user.firstName,
                lastName: user.lastName,
                email: user.email,
                phone: user.phone,
              ),
            );
          }
          log("profileData.value.data?.isTeamLogin: ${profileData.value.data?.isTeamLogin}");
          if (profileData.value.data?.isTeamLogin == true) {
            myPref.setIsTeamLogin(true);
            final permissionsValue = extractPermissions(profileResponse.data?.teamMember);
            myPref.setPermissions(permissionsValue);
          }
          final isComplete = profileData.value.data?.connectorProfile?.isProfileComplete ?? false;
          hasProfileComplete.value = isComplete;
          log("Profile Status: ${isComplete ? "Complete" : "Incomplete"}");
          log(profileData.value.toString());
          // if(myPref.getIsTeamLogin()==false){
          loadTeamFromStorage();
          // }
        }
      } else {
        profileData.value = ProfileModel.fromJson(cachedData);
      }
    } catch (e) {
      log('Error fetching profile: $e');
    } finally {
      isLoading.value = false;
      log("Fetched");
    }
  }

  Future<void> fetchProfileDataM({bool forceRefresh = false}) async {
    if (myPref.getToken().isEmpty || isGuestMode.value) {
      log("Skipping fetchProfileDataM: No token or Guest Mode");
      return;
    }
    try {
      final cachedData = myPref.getProfileDataM();
      if (cachedData == null || forceRefresh) {
        isLoading.value = true;
        final profileResponse = await homeService.getProfileM();
        log("Fetching");
        if (profileResponse.success == true && profileResponse.user != null) {
          profileDataM.value = profileResponse;
          profileTimestamp.value = DateTime.now().millisecondsSinceEpoch;
          log('🌐profileData : ${profileDataM.value.merchantProfile != null}');

          myPref.setProfileDataM(profileResponse.toJson());
          if (profileResponse.merchantProfile?.id != null) {
            myPref.setProfileId(profileResponse.merchantProfile!.id!.toString());
          } else if (profileResponse.connectorProfile?.id != null) {
            myPref.setProfileId(profileResponse.connectorProfile!.id!.toString());
          }
          if (profileResponse.user != null) {
            final user = profileResponse.user!;
            myPref.setUserModel(
              UserMainModel(
                id: user.id?.toString(),
                firstName: user.firstName,
                lastName: user.lastName,
                email: user.email,
                phone: user.phone?.toString(),
              ),
            );
          }
          final isTeamLogin = profileData.value.data?.isTeamLogin ?? false;
          if (isTeamLogin) {
            myPref.setIsTeamLogin(true);
            final permissionsValue = extractPermissions(profileData.value.data?.teamMember);
            myPref.setPermissions(permissionsValue);
          }
          log("isTeamLogin: $isTeamLogin");
          log("merchantProfile: ${profileResponse.merchantProfile}");
          log("businessWebsite: ${profileResponse.merchantProfile?.businessWebsite}");

          final isComplete = profileResponse.merchantProfile?.profileStatus == "completed";
          hasProfileComplete.value = isComplete;
          log("Profile Status (M): ${isComplete ? "Complete" : "Incomplete"}");
          loadTeamFromStorage();
        }
      } else {
        profileDataM.value = connector.ProfileModel.fromJson(cachedData);
      }
    } catch (e) {
      log('Error fetching profile: $e');
    } finally {
      isLoading.value = false;
      log("Fetched");
    }
  }

  void updateLocalUserData(Map<String, dynamic> userDataJson) {
    try {
      // 1. Get existing data (from current member or storage)
      final existingUser = _userMainModelRx.value ?? myPref.getUserModel();
      final Map<String, dynamic> mergedJson = existingUser?.toJson() ?? {};

      // 2. Merge with new data (API response)
      userDataJson.forEach((key, value) {
        if (value != null) {
          mergedJson[key] = value;
        }
      });

      // Special handling for nested image keys
      if (userDataJson.containsKey('image')) {
        mergedJson['image'] = userDataJson['image'];
      }

      final newUser = UserMainModel.fromJson(mergedJson);

      // 3. Update persistent storage
      myPref.setUserModel(newUser);

      // 4. Update in-memory observable state
      _userMainModelRx.value = newUser;

      // 5. Trigger updates in role-specific profile objects
      if (profileData.value.data != null) {
        profileData.value.data!.user = newUser;
        profileData.refresh();
      }

      if (profileDataM.value.user != null) {
        profileDataM.value.user = newUser;
        profileDataM.refresh();
      }

      // Sync persistent profile data
      if (profileData.value.data != null) {
        myPref.setProfileData(profileData.value.toJson());
      }
      if (profileDataM.value.user != null) {
        myPref.setProfileDataM(profileDataM.value.toJson());
      }

      // Update timestamp to refresh images
      profileTimestamp.value = DateTime.now().millisecondsSinceEpoch;

      log("Local user data updated and merged successfully");
    } catch (e) {
      log("Error updating local user data: $e");
    }
  }

  Future<void> updateLocalMerchantProfile(Map<String, dynamic> merchantJson) async {
    try {
      // 1. Update Partner Profile (if exists)
      if (profileData.value.data != null) {
        // Merge with existing JSON to avoid overwriting missing fields with null
        final existingJson = profileData.value.data!.merchantProfile?.toJson() ?? {};
        final mergedJson = {...existingJson, ...merchantJson};

        profileData.value.data!.merchantProfile = MerchantProfile.fromJson(mergedJson);
        profileData.refresh();
        myPref.setProfileData(profileData.value.toJson());
      }

      // 2. Update Connector Profile (profileDataM)
      if (profileDataM.value.merchantProfile != null || profileDataM.value.user != null) {
        final existingJson = profileDataM.value.merchantProfile?.toJson() ?? {};
        final mergedJson = {...existingJson, ...merchantJson};

        profileDataM.value.merchantProfile = connector.MerchantProfileM.fromJson(mergedJson);
        profileDataM.refresh();
        myPref.setProfileDataM(profileDataM.value.toJson());
      }

      // 3. Update Merchant Profile Data Cache (used by HomeService and other controllers)
      final existingMerchantData = myPref.getMerchantProfileData() ?? {};
      final existingMerchant = existingMerchantData['merchant'] is Map
          ? Map<String, dynamic>.from(existingMerchantData['merchant'] as Map)
          : <String, dynamic>{};
      final mergedMerchant = {...existingMerchant, ...merchantJson};
      myPref.setMerchantProfileData({
        ...existingMerchantData,
        'merchant': mergedMerchant,
        'success': true,
      });

      log("Local merchant profile updated and merged successfully");

      // Update timestamp to refresh images
      profileTimestamp.value = DateTime.now().millisecondsSinceEpoch;
    } catch (e) {
      log("Error updating local merchant profile: $e");
    }
  }

  Future<void> updateLocalConnectorProfile(Map<String, dynamic> connectorJson) async {
    try {
      final newConnector = connector.ConnectorProfileM.fromJson(connectorJson);

      // Update Connector View profile (profileDataM)
      if (profileDataM.value.user != null) {
        profileDataM.value.connectorProfile = newConnector;
        profileDataM.refresh();
        myPref.setProfileDataM(profileDataM.value.toJson());
      }

      // Also update Partner View profile (if exists and contains connector data)
      if (profileData.value.data != null) {
        // We need to map connector.ConnectorProfileM to the other model if they differ slightly
        // But usually they share the same JSON structure
        profileData.value.data!.connectorProfile = ConnectorProfile.fromJson(connectorJson);
        profileData.refresh();
        myPref.setProfileData(profileData.value.toJson());
      }

      log("Local connector profile updated successfully");
      profileTimestamp.value = DateTime.now().millisecondsSinceEpoch;
    } catch (e) {
      log("Error updating local connector profile: $e");
    }
  }

  RxList<TeamListData> teamList = <TeamListData>[].obs;

  Future<void> loadTeamFromStorage() async {
    // await fetchTeamList();

    final cachedTeamModel = myPref.getTeamModelData();
    if (cachedTeamModel != null &&
        cachedTeamModel.teamMembers != null &&
        cachedTeamModel.teamMembers!.isNotEmpty) {
      teamList.assignAll(cachedTeamModel.teamMembers!);
      if (cachedTeamModel.statistics != null) {
        teamStatistics.value = cachedTeamModel.statistics!;
      }
    } else {
      await fetchTeamList(); // Fetch from server if no cache found
    }
  }

  GetAllRoleService roleService = GetAllRoleService();

  Future<void> fetchTeamList() async {
    try {
      log("Fetching Team");
      isLoading.value = true;
      final TeamListModel result = await roleService.fetchAllTeam();
      teamList.clear();
      teamList.addAll(result.teamMembers ?? []);

      if (result.statistics != null) {
        teamStatistics.value = result.statistics!;
      }
      myPref.setTeamModelData(result);
    } catch (e) {
      // ignore: avoid_print
    } finally {
      isLoading.value = false;
      log("Fetching Team123");
    }
  }

  Future<void> refreshTeamList() async {
    await fetchTeamList();
  }

  Rx<TeamStatistics> teamStatistics = TeamStatistics().obs;

  void loadCachedProfile() {
    try {
      final role = myPref.role.val;
      if (role == "partner") {
        final cachedData = myPref.getProfileData();
        if (cachedData != null) {
          final profile = ProfileModel.fromJson(cachedData);
          profileData.value = profile;
          hasProfileComplete.value = profile.data?.merchantProfile?.isProfileComplete ?? false;
        }
      } else if (role == "connector") {
        final cachedDataM = myPref.getProfileDataM();
        if (cachedDataM != null) {
          final profile = connector.ProfileModel.fromJson(cachedDataM);
          profileDataM.value = profile;
          hasProfileComplete.value = profile.connectorProfile?.isProfileComplete ?? false;
        }
      }
      log("Loaded profile from cache. hasProfileComplete: ${hasProfileComplete.value}");
    } catch (e) {
      log("Error loading cached profile: $e");
    }
  }

  RxInt marketPlace = 0.obs;

  Future<void> notifyMeApi({dynamic mID, VoidCallback? onSuccess}) async {
    try {
      final res = await ConnectorSelectedProductServices().notifyMe(mID: mID);
      if (res.success == true) {
        SnackBars.successSnackBar(content: "You’ll be notified when it’s restocked!");
        if (onSuccess != null) onSuccess();
      }
    } catch (e) {
      SnackBars.errorSnackBar(content: "Something went wrong. Please try again.");
    } finally {}
  }

  Future<void> addToConnectApi({
    dynamic mID,
    dynamic pID,
    String? message,
    String? uom,
    String? quantity,
    String? radius,
    String? date,
    VoidCallback? onSuccess,
  }) async {
    try {
      final res = await ConnectorSelectedProductServices().addToConnect(
        mID: mID,
        message: message,
        radius: radius,
        date: date,
        pID: pID,
        uom: uom,
        quantity: quantity,
      );
      if (res.success == true) {
        if (onSuccess != null) onSuccess();
        // SnackBars.successSnackBar(content: "Request sent successfully!");
      }
    } catch (e) {
      SnackBars.errorSnackBar(content: "Unable to send connection request.");
    }
  }

  Future<void> addServiceToConnectApi({
    dynamic mID,
    dynamic sID,
    String? message,
    String? date,
    String? radius,
    VoidCallback? onSuccess,
  }) async {
    try {
      final res = await ConstructionLineServices().addServiceToConnect(
        mID: mID,
        sID: sID,
        message: message,
        radius: radius,
        date: date,
      );
      if (res.success == true) {
        if (onSuccess != null) onSuccess();
        SnackBars.successSnackBar(content: "Connection request sent successfully!");
      }
    } catch (e) {
      SnackBars.errorSnackBar(content: "Unable to send connection request.");
    }
  }

  // Triggering IDE cache refresh
  Future<void> wishListApi({
    required dynamic mID,
    required String status,
    String? moduleType,
    VoidCallback? onSuccess,
  }) async {
    try {
      final role = myPref.role.val;
      if (role == "connector") {
        final connectorProfileId = profileDataM.value.connectorProfile?.id?.toString();
        if (connectorProfileId == null) {
          SnackBars.errorSnackBar(content: "Connector profile not found.");
          return;
        }
        final res = await WishListServices().wishList(
          wishlistItemId: mID.toString(),
          connectorProfileId: connectorProfileId,
          moduleType: moduleType ?? "product",
          isAdd: status == "add",
        );
        // Treat as success if res.success is true OR if it's a valid response object (backend sometimes omits success flag)
        if (res.success == true || (res.message == "" && status == "add")) {
          if (status == "add") {
            wishlistedProductIds.add(mID.toString());
            SnackBars.successSnackBar(content: "Added to Wishlist");
          } else {
            wishlistedProductIds.remove(mID.toString());
            SnackBars.successSnackBar(content: "Removed from Wishlist");
          }
          if (onSuccess != null) onSuccess();
        } else {
          SnackBars.errorSnackBar(
            content: res.message.isNotEmpty ? res.message : "Unable to update wishlist.",
          );
        }
      } else {
        debugPrint("Wishlist for role $role not implemented.");
      }
    } catch (e) {
      debugPrint("Error in wishListApi: $e");
      String errorMessage = e.toString();
      if (errorMessage.startsWith("Exception: ")) {
        errorMessage = errorMessage.replaceFirst("Exception: ", "");
      }
      // Strip common AppException prefixes for a cleaner UI
      errorMessage = errorMessage.replaceFirst("Invalid Request: ", "");
      errorMessage = errorMessage.replaceFirst("Error During Communication: ", "");
      errorMessage = errorMessage.replaceFirst("Unauthorised: ", "");

      SnackBars.errorSnackBar(
        content: errorMessage.isNotEmpty ? errorMessage : "Unable to update wishlist.",
      );
    }
  }

  Future<void> syncWishlistIds() async {
    try {
      if (myPref.getToken().isEmpty) return;

      if (profileDataM.value.connectorProfile?.id == null) {
        debugPrint("🔍 [WishlistSync] Profile missing, fetching fresh profile data...");
        await fetchProfileDataM();
      }

      int retries = 0;
      while (profileDataM.value.connectorProfile?.id == null && retries < 3) {
        debugPrint(
          "🔍 [WishlistSync] Connector profile ID not found, waiting... (try ${retries + 1})",
        );
        await Future.delayed(const Duration(milliseconds: 500));
        retries++;
      }

      final connectorProfileId = profileData.value.data?.connectorProfile?.id?.toString();
      debugPrint("🔍 [WishlistSync] Syncing for connectorProfileId: $connectorProfileId");
      if (connectorProfileId == null) {
        debugPrint("🔍 [WishlistSync] Connector profile ID still not found, skipping sync.");
        return;
      }

      // final res = await WishListServices().allWishList(connectorProfileId: connectorProfileId);
      // debugPrint(
      //   "🔍 [WishlistSync] API Response - Success: ${res.success}, Data Count: ${res.data?.length}",
      // );

      // if (res.success == true) {
      //   final Set<String> collectedIds = {};
      //   for (final p in (res.data ?? [])) {
      //     final pid = p.id?.toString();
      //     if (pid != null) collectedIds.add(pid);
      //   }
      //   if (res.wishlistItemIds != null) {
      //     collectedIds.addAll(res.wishlistItemIds!);
      //   }

      //   wishlistedProductIds.assignAll(collectedIds);
      //   debugPrint("🔍 [WishlistSync] Updated wishlistedProductIds: $wishlistedProductIds");
      // }
    } catch (e) {
      debugPrint("🔍 [WishlistSync] Error during sync: $e");
    }
  }

  Future<void> editAddress(String addressId) async {
    try {
      final address = addresses.firstWhereOrNull((addr) => addr.id.toString() == addressId);
      if (address == null) {
        log("❌ [CommonController] Address with ID $addressId not found.");
        return;
      }

      await Get.toNamed(
        Routes.ADD_DELIVERY_ADDRESS,
        arguments: {
          'isEdit': true,
          'addressId': addressId,
          'label': address.label,
          'addressLine1': address.addressLine1,
          'addressLine2': address.addressLine2,
          'pincode': address.pincode,
          'city': address.city,
          'state': address.state,
          'country': address.country,
          'fullAddress': address.fullAddress,
          'latitude': address.latitude,
          'longitude': address.longitude,
        },
      );
    } catch (e) {
      log("Address not found for editing: $addressId");
    }
  }

  void deleteAddress(String addressId) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.white,
        titlePadding: const EdgeInsets.all(20),
        contentPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        title: Container(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFF9D0CB)),
            color: const Color(0xFFFCECE9),
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Center(
            child: Text(
              'Delete Address',
              style: MyTexts.medium15.copyWith(color: MyColors.gray2E),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        content: Text(
          'Are you sure you want to delete this address? This action cannot be undone.',
          style: MyTexts.medium14.copyWith(color: MyColors.gray54),
          textAlign: TextAlign.center,
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: RoundedButton(
                  onTap: () => Get.back(),
                  buttonName: 'Cancel',
                  borderRadius: 12,
                  verticalPadding: 0,
                  height: 45,
                  color: MyColors.grayCD,
                ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: RoundedButton(
                  onTap: () => deleteDeliveryAddress(addressId),
                  buttonName: 'Delete',
                  borderRadius: 12,
                  verticalPadding: 0,
                  height: 45,
                  color: const Color(0xFFE53D26),
                ),
              ),
            ],
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  Future<void> deleteDeliveryAddress(String addressId) async {
    try {
      await DeliveryAddressService.deleteAddress(addressId);
      await fetchAddresses(forceRefresh: true);
      SnackBars.successSnackBar(content: "Address deleted successfully");
    } catch (e) {
      log('Failed to delete address: $e');
      SnackBars.errorSnackBar(content: "Failed to delete address: $e");
    }
  }

  Future<void> setDefaultAddress(String addressId, {VoidCallback? onSuccess}) async {
    try {
      await DeliveryAddressService.setDefaultAddress(addressId);
      await fetchAddresses(forceRefresh: true);
      SnackBars.successSnackBar(content: "Default address updated");

      if (onSuccess != null) onSuccess();
    } catch (e) {
      log('Failed to update default address: $e');
      SnackBars.errorSnackBar(content: "Failed to set default address: $e");
    }
  }

  Future<void> fetchAddresses({bool forceRefresh = false}) async {
    try {
      isLoadingAddresses.value = true;
      final AppHiveService appHiveService = Get.find<AppHiveService>();

      // 1. Instant Load from Cache
      // This provides UI feedback immediately while we decide to fetch from API
      if (addresses.isEmpty) {
        final cached = appHiveService.getAddresses();
        if (cached.isNotEmpty) {
          addresses.assignAll(cached);
          log("📦 Loaded from cache: ${cached.length}");
        }
      }

      // 2. Decide if we can skip the API call
      // Only skip if NOT forced AND we already have data in memory
      if (!forceRefresh && addresses.isNotEmpty) {
        log("⏭️ Skipping API fetch: Addresses present and no force refresh");
        return;
      }

      if (myPref.getToken().isEmpty) {
        log("❌ Skipping fetchAddresses: No token");
        return;
      }

      // 3. Sync with Server
      log("🌐 Syncing addresses with server... (forceRefresh: $forceRefresh)");
      final response = await DeliveryAddressService.getAddresses();

      if (response.success == true) {
        final list = response.addresses ?? [];

        addresses.assignAll(list);

        // 4. Update Cache
        await appHiveService.setAddresses(list);

        log("💾 Server sync complete: ${list.length} addresses cached");
      }
    } catch (e) {
      log('❌ Error fetching addresses: $e');
    } finally {
      isLoadingAddresses.value = false;
    }
  }

  bool get isPartner => myPref.role.val == "partner";

  // Unified Profile Getters
  String get userName {
    final profile = profileData.value.data;
    final profileM = profileDataM.value;

    // =========================
    // ✅ TEAM LOGIN
    // =========================
    if (profile?.isTeamLogin == true) {
      final team = profile?.teamMember;
      final name = "${team?.firstName ?? ""} ${team?.lastName ?? ""}".trim();

      if (name.isNotEmpty) return name;
    }

    // =========================
    // ✅ ROLE BASED (PRIMARY DATA)
    // =========================
    if (myPref.role.val == "partner") {
      final user = profile?.user;

      final name = "${user?.firstName ?? ""} ${user?.lastName ?? ""}".trim();

      if (name.isNotEmpty) return name;
    } else {
      final user = profileM.user;

      final name = "${user?.firstName ?? ""} ${user?.lastName ?? ""}".trim();

      if (name.isNotEmpty) return name;
    }

    // =========================
    // ✅ FALLBACK (LOCAL STORAGE)
    // =========================
    if (_userMainModelRx.value != null) {
      return "${_userMainModelRx.value?.firstName ?? ""} ${_userMainModelRx.value?.lastName ?? ""}"
          .trim();
    }

    // =========================
    // ✅ FINAL FALLBACK
    // =========================
    return "";
  }

  String get userFirstName {
    if (myPref.getIsTeamLogin()) {
      return profileData.value.data?.teamMember?.firstName ?? "";
    }
    String? firstName;
    if (myPref.role.val == "partner") {
      firstName = profileData.value.data?.user?.firstName;
    } else {
      firstName = profileDataM.value.user?.firstName;
    }

    return (firstName == null || firstName.isEmpty)
        ? (_userMainModelRx.value?.firstName ?? "")
        : firstName;
  }

  String get userLastName {
    if (myPref.getIsTeamLogin()) {
      return profileData.value.data?.teamMember?.lastName ?? "";
    }
    String? lastName;
    if (myPref.role.val == "partner") {
      lastName = profileData.value.data?.user?.lastName;
    } else {
      lastName = profileDataM.value.user?.lastName;
    }

    return (lastName == null || lastName.isEmpty)
        ? (_userMainModelRx.value?.lastName ?? "")
        : lastName;
  }

  String get userImage {
    String? image;
    if (myPref.getIsTeamLogin()) {
      image = profileData.value.data?.teamMember?.profilePhoto;
    } else if (myPref.role.val == "partner") {
      image = profileData.value.data?.user?.image;
    } else {
      image = profileDataM.value.user?.image;
    }

    if (image == null || image.isEmpty) {
      image = _userMainModelRx.value?.image ?? myPref.getUserModel()?.image;
    }

    if (image != null && image.isNotEmpty && profileTimestamp.value > 0) {
      image = "$image?t=${profileTimestamp.value}";
    }
    return image ?? "";
  }

  String get userEmail {
    String? email;
    if (myPref.role.val == "partner") {
      email = profileData.value.data?.user?.email;
    } else {
      email = profileDataM.value.user?.email;
    }

    if (email == null || email.isEmpty) {
      email = _userMainModelRx.value?.email ?? myPref.getUserModel()?.email;
    }

    return email ?? "";
  }

  String get userPhone {
    String? phone;
    if (myPref.role.val == "partner") {
      phone = profileData.value.data?.user?.phone;
    } else {
      phone = profileDataM.value.user?.phone?.toString();
    }

    if (phone == null || phone.isEmpty) {
      phone = _userMainModelRx.value?.phone ?? myPref.getUserModel()?.phone;
    }

    return phone ?? "";
  }

  String get userDesignation {
    String? designation;
    if (myPref.role.val == "partner") {
      designation =
          profileData.value.data?.user?.roleName ?? profileData.value.data?.user?.designation;
    } else {
      designation = profileDataM.value.user?.roleName ?? profileDataM.value.user?.designation;
    }

    if (designation == null || designation.isEmpty) {
      designation = _userMainModelRx.value?.roleName ?? _userMainModelRx.value?.designation;
    }

    return designation ?? "";
  }

  String get bizName {
    if (myPref.role.val == "partner") {
      return profileData.value.data?.merchantProfile?.businessName ?? "";
    } else {
      return profileDataM.value.merchantProfile?.businessName ?? "";
    }
  }

  String get gstCompanyName {
    if (myPref.role.val == "partner") {
      final details = profileData.value.data?.merchantProfile?.verificationDetails;
      return details?.legalName ?? "";
    } else {
      final merchant = profileDataM.value.merchantProfile;
      final details = merchant?.verificationDetails;
      if (details is Map) {
        return details['legalName']?.toString() ?? merchant?.businessName ?? "";
      } else if (details != null) {
        try {
          return (details as dynamic).legalName?.toString() ?? merchant?.businessName ?? "";
        } catch (_) {}
      }
      return merchant?.businessName ?? "";
    }
  }

  String get bizLogo {
    if (myPref.role.val == "partner") {
      return profileData.value.data?.merchantProfile?.merchantLogo?.toString() ?? "";
    } else {
      return profileDataM.value.merchantProfile?.logo?.toString() ?? "";
    }
  }

  String get bizGst {
    String? gst;
    if (myPref.role.val == "partner") {
      final merchant = profileData.value.data?.merchantProfile;
      gst = merchant?.gstinNumber;
      if (gst == null || gst.isEmpty) {
        gst = merchant?.verificationDetails?.gstNumber;
      }
    } else {
      final details = profileDataM.value.merchantProfile?.verificationDetails;
      if (details is Map) {
        gst = details['gstNumber']?.toString();
      } else if (details != null) {
        try {
          gst = (details as dynamic).gstNumber?.toString();
        } catch (_) {}
      }
    }
    return gst ?? "";
  }

  String get gstValidated {
    String? gst;
    if (myPref.role.val == "partner") {
      final merchant = profileData.value.data?.merchantProfile;
      gst = merchant?.gstinNumber;
      if (gst == null || gst.isEmpty) {
        gst = merchant?.verificationDetails?.gstNumber;
      }
    } else {
      final details = profileDataM.value.merchantProfile?.verificationDetails;
      if (details is Map) {
        gst = details['gstNumber']?.toString();
      } else if (details != null) {
        try {
          gst = (details as dynamic).gstNumber?.toString();
        } catch (_) {}
      }
      if (gst == null || gst.isEmpty) {
        gst = profileDataM.value.merchantProfile?.businessName; // Fallback
      }
    }
    return gst ?? "";
  }

  String get aadhaarNumber {
    if (myPref.role.val == "partner") {
      return profileData.value.data?.connectorProfile?.aadhaarNumber ?? "";
    } else {
      return profileDataM.value.connectorProfile?.aadhaarNumber ?? "";
    }
  }

  String get aadhaarAddress {
    dynamic details;
    if (myPref.role.val == "partner") {
      details = profileData.value.data?.connectorProfile?.verificationDetails;
    } else {
      details = profileDataM.value.connectorProfile?.verificationDetails;
    }

    if (details is Map) {
      return details['address']?.toString() ?? "";
    } else if (details != null) {
      try {
        return (details as dynamic).address?.toString() ?? "";
      } catch (_) {}
    }
    return "";
  }

  String get bizAddress {
    if (myPref.role.val == "partner") {
      final merchant = profileData.value.data?.merchantProfile;
      final verificationDetails = merchant?.verificationDetails;
      if (verificationDetails != null && verificationDetails.address != null) {
        return verificationDetails.address!;
      }
      return merchant?.businessAddress ?? "";
    } else {
      final merchant = profileDataM.value.merchantProfile;
      final verificationDetails = merchant?.verificationDetails;
      if (verificationDetails is Map) {
        return verificationDetails['address']?.toString() ?? merchant?.businessAddress ?? "";
      } else if (verificationDetails != null) {
        try {
          return (verificationDetails as dynamic).address?.toString() ??
              merchant?.businessAddress ??
              "";
        } catch (_) {}
      }
      return merchant?.businessAddress ?? "";
    }
  }

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    // Check if current token is a guest token
    if (myPref.getToken().startsWith("guest_token_")) {
      isGuestMode.value = true;
    }
    log("Oninit");

    loadCachedProfile();

    // Fetch profile immediately so hasProfileComplete and addresses
    // are ready before any screen checks them (e.g. + button tap).
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (myPref.role.val == "partner") {
        await fetchProfileData();
        await fetchAddresses();
      } else if (myPref.role.val == "connector") {
        await fetchProfileDataM();
        await fetchAddresses();
      }
    });

    getCurrentLocation();
    final savedToken = _appHiveService.token;
    //myPref.getToken();
    final savedTokenType = _appHiveService.tokenType;
    //myPref.getTokenType();
    log("Saved $savedTokenType");
    if (savedTokenType == "ACCESS") {
      log("HeyToke");
      _userMainModelRx.value = _appHiveService.user;
      //myPref.getUserModel();
      log("First Name ${_userMainModelRx.value?.firstName}");

      if (savedToken.isNotEmpty) {
        Future.delayed(const Duration(seconds: 1), () async {
          if (_appHiveService.token.isNotEmpty && myPref.role.val == "connector") {
            await fetchProfileDataM();
            await fetchAddresses();
            // await syncWishlistIds();
          } else if (_appHiveService.token.isNotEmpty && myPref.role.val == "partner") {
            await fetchProfileData();
            await fetchAddresses();
            // await syncWishlistIds();
          }
        });
        if (myPref.getIsTeamLogin() == false) {
          loadTeamFromStorage();
        }
      }
    }
  }

  Future<void> addAddressLocally(DeliveryAddressData newAddress) async {
    addresses.insert(0, newAddress);
    await _appHiveService.setAddresses(addresses);
    log("✅ Address added locally and cached. Total: ${addresses.length}");
  }

  Future<void> updateAddressLocally(DeliveryAddressData updatedAddress) async {
    final index = addresses.indexWhere((a) => a.id == updatedAddress.id);
    if (index != -1) {
      addresses[index] = updatedAddress;
      await _appHiveService.setAddresses(addresses);
      log("✅ Address updated locally and cached.");
    }
  }

  // ==========================================
  // 🌳 PRODUCT HIERARCHY (CATALOG)
  // ==========================================
}
