import 'dart:convert';
import 'dart:developer';

import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/model/complete_signup_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ConnectorProfile/models/PocModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/models/category_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/Home/models/hierarchy_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/AddDeliveryAddress/models/delivery_address_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/category_product_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/main_category_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/merchant_profile_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/persona_profile_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/subcategory_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Support/CustomerSupport/models/SupportTicketCategoriesModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Support/CustomerSupport/models/SupportTicketPrioritiesModel.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hive/hive.dart';

class AppHiveService extends GetxService {
  late Box _box;

  Future<AppHiveService> init() async {
    _box = Hive.box('appBox');
    return this;
  }

  // ================= AUTH =================

  String get token => _box.get('token', defaultValue: '') as String;
  Future<void> setToken(String value) async {
    await _box.put('token', value);
    await _box.flush();
  }

  String get tokenType => _box.get('tokenType', defaultValue: '') as String;
  Future<void> setTokenType(String value) async {
    await _box.put('tokenType', value);
    await _box.flush();
  }

  String get role => _box.get('role', defaultValue: '') as String;
  Future<void> setRole(String value) async {
    await _box.put('role', value);
    await _box.flush();
  }

  bool get isTeamLogin => _box.get('isTeamLogin', defaultValue: false) as bool;
  Future<void> setTeamLogin(bool value) async => await _box.put('isTeamLogin', value);

  bool get kycValid => _box.get('kyc', defaultValue: false) as bool;
  Future<void> setKyc(bool value) async => await _box.put('kyc', value);

  String get merchantID => _box.get('merchantID', defaultValue: '') as String;
  Future<void> setMerchantID(String value) async {
    await _box.put('merchantID', value);
    await _box.flush();
  }

  String get getNumber => _box.get('gst', defaultValue: '') as String;
  Future<void> setGstNumber(String value) async {
    await _box.put('gst', value);
    await _box.flush();
  }

  String get connectorProfileId => _box.get('isProfile', defaultValue: '') as String;
  Future<void> setProfileId(String value) async {
    await _box.put('isProfile', value);
  }
  // ================= USER =================

  UserMainModel? get user {
    final data = _box.get('userModel');
    if (data == null) return null;
    return UserMainModel.fromJson(_deepConvertMap(data as Map));
  }

  Future<void> setUser(UserMainModel? user) async {
    if (user == null) {
      await _box.delete('userModel');
    } else {
      await _box.put('userModel', user.toJson());
      await _box.flush();
    }
  }

  // ================= REMEMBER ME =================

  Future<void> saveCredentials(String mobile, String password, {bool remember = true}) async {
    await _box.put('savedMobileNumber', mobile);
    await _box.put('savedPassword', password);
    await _box.put('rememberMe', remember);
    await _box.flush();
  }

  Future<void> clearCredentials() async {
    await _box.delete('savedMobileNumber');
    await _box.delete('savedPassword');
    await _box.put('rememberMe', false);
    await _box.flush();
  }

  bool get rememberMe => _box.get('rememberMe', defaultValue: false) as bool;
  String get savedMobile => _box.get('savedMobileNumber', defaultValue: '') as String;
  String get savedPassword => _box.get('savedPassword', defaultValue: '') as String;

  // ================= CACHED API DATA =================

  Future<void> setCategories(List<SupportCategory> list) async {
    final json = list.map((e) => e.toJson()).toList();
    await _box.put('cachedCategories', jsonEncode(json));
  }

  List<SupportCategory>? getCategories() {
    try {
      final raw = _box.get('cachedCategories');
      if (raw == null) return null;
      final decoded = jsonDecode(raw) as List;
      return decoded.map((e) => SupportCategory.fromJson(e)).toList();
    } catch (e) {
      log('Category parse error: $e');
      return null;
    }
  }

  Future<void> setPriorities(List<SupportPriority> list) async {
    final json = list.map((e) => e.toJson()).toList();
    await _box.put('cachedPriorities', jsonEncode(json));
  }

  // ================= POC =================
  POC? get pocDetails {
    try {
      final data = _box.get('poc');
      if (data == null) return null;
      return POC.fromJson(_deepConvertMap(data as Map));
    } catch (e) {
      log("Error parsing POC: $e");
      return null;
    }
  }

  Future<void> setPOC(POC? pocDetails) async {
    try {
      if (pocDetails == null) {
        await _box.delete('poc');
      } else {
        await _box.put('poc', pocDetails.toJson());
        await _box.flush();
      }
    } catch (e) {
      log("Error in POC, $e");
    }
  }

  // ================= CONNECTOR POC =================
  PocModel? get connectorPOC {
    try {
      final data = _box.get('connectorPoc');
      if (data == null) return null;
      return PocModel.fromJson(_deepConvertMap(data as Map));
    } catch (e) {
      log("Error parsing Connector POC: $e");
      return null;
    }
  }

  Future<void> setConnectorPOC(PocModel? poc) async {
    try {
      if (poc == null) {
        await _box.delete('connectorPoc');
      } else {
        await _box.put('connectorPoc', poc.toJson());
        await _box.flush();
      }
    } catch (e) {
      log("Error in Connector POC, $e");
    }
  }

  // ================= PERSONA =================
  PersonaProfileModel? get personaDetail {
    try {
      final data = _box.get('persona');

      if (data == null) {
        log("⚠️ No Persona in Hive");
        return null;
      }

      log("📦 Raw Hive Data: $data");

      final parsed = PersonaProfileModel.fromJson(_deepConvertMap(data as Map));

      log("✅ Parsed Persona from Hive");

      return parsed;
    } catch (e) {
      log("❌ Error parsing PersonaProfileModel: $e");
      return null;
    }
  }

  Future<void> setPersonaDetail(PersonaProfileModel? persona) async {
    try {
      if (persona == null) {
        await _box.delete('persona');
        log("🗑️ Persona deleted from Hive");
      } else {
        final jsonData = persona.toJson();

        log("💾 Saving Persona to Hive: $jsonData");

        await _box.put('persona', jsonData);
        await _box.flush();

        log("✅ Persona saved successfully");
      }
    } catch (e) {
      log("❌ Error saving Persona: $e");
    }
  }

  // ================= Biz Hours =================

  MerchantBusninessHours? get merchnatBizHours {
    try {
      final data = _box.get('bizhours');
      if (data == null) return null;
      return MerchantBusninessHours.fromJson(_deepConvertMap(data as Map));
    } catch (e) {
      log("Error parsing Merchant Biz Hours: $e");
      return null;
    }
  }

  Future<void> setMerchantBizHours(MerchantBusninessHours? bizHours) async {
    try {
      if (bizHours == null) {
        await _box.delete('bizhours');
      } else {
        await _box.put('bizhours', bizHours.toJson());
        await _box.flush();
      }
    } catch (e) {
      log("Error in housrs, $e");
    }
  }

  // ================= POC =================

  // ================= Biz Details =================

  Map? get bizMetrics {
    try {
      final data = _box.get('bm') as Map?;
      if (data == null) return null;
      return data;
    } catch (e) {
      log("Error parsing Business Metrics: $e");
      return null;
    }
  }

  Future<void> setBM(Merchant mpm) async {
    try {
      await _box.put('bm', {
        "businessName": mpm.businessName,
        "businessType": mpm.businessType,
        "businessEmail": mpm.businessEmail,
        "businessWebsite": mpm.businessWebsite,
        "businessPhone": mpm.businessPhone,
        "alternateBusinessPhone": mpm.alternateBusinessPhone,
        "yearOfEstablish": mpm.yearOfEstablish,
        "image": mpm.logoKey?.url,
      });
      await _box.flush();
    } catch (e) {
      log("Error in POC, $e");
    }
  }

  // ================= Modules =================

  Future<void> setCatalogHierarchy(CatalogResponse? catalog) async {
    try {
      if (catalog == null) {
        await _box.delete('hierarchyModelData');
      } else {
        await _box.put('hierarchyModelData', catalog.toJson());
        await _box.flush();
      }
    } catch (e) {
      log("❌ Error saving hierarchy: $e");
    }
  }

  CatalogResponse? getCatalogHierarchy() {
    try {
      final data = _box.get('hierarchyModelData');
      if (data == null) return null;

      final Map<String, dynamic> map = _deepConvertMap(data as Map);
      if (map.isEmpty) return null; // ✅ Return null if map is empty

      return CatalogResponse.fromJson(map);
    } catch (e) {
      log("❌ Error parsing hierarchy: $e");
      return null;
    }
  }

  Module? get moduleDetails {
    try {
      final data = _box.get('module');
      if (data == null) return null;

      final Map<String, dynamic> json = _deepConvertMap(data is String ? jsonDecode(data) : data);

      return Module.fromJson(json);
    } catch (e) {
      log("❌ Error parsing module: $e");
      return null;
    }
  }

  Future<void> setModuleDetails(Module mm) async {
    try {
      await _box.put('module', mm.toJson());
      log("💾 Module saved");
    } catch (e) {
      log("❌ Error saving module: $e");
    }
  }

  // ================= Main Category =================
  MainCategoryModel? get mainCategoryDetails {
    try {
      final data = _box.get('mCat');

      if (data == null) return null;

      final Map<String, dynamic> safeMap = _deepConvertMap(data as Map);

      return MainCategoryModel.fromJson(safeMap);
    } catch (e) {
      log("❌ Error parsing MainCategory: $e");
      return null;
    }
  }

  Future<void> setMainCategory(MainCategoryModel mm) async {
    try {
      final jsonData = mm.toJson();

      await _box.put('mCat', jsonData);
      await _box.flush();

      log("💾 MainCategory SAVED in Hive");
      log("📦 Saved Data: $jsonData");
    } catch (e) {
      log("❌ Hive save error: $e");
    }
  }

  // =================  Category =================
  Map<String, List<CCategory>> get categoryDetails {
    try {
      final data = _box.get('cat');

      if (data == null) return {};

      final Map<String, dynamic> safeMap = _deepConvertMap(data as Map);

      return safeMap.map((key, value) {
        final list = (value as List? ?? [])
            .map((e) => CCategory.fromJson(_deepConvertMap(e as Map)))
            .toList();

        return MapEntry(key, list);
      });
    } catch (e) {
      log("❌ Error parsing categoryMap: $e");
      return {};
    }
  }

  Future<void> setCategory(Map<String, List<CCategory>> categoryMap) async {
    try {
      final Map<String, dynamic> jsonMap = {};

      categoryMap.forEach((key, value) {
        jsonMap[key] = value.map((e) => e.toJson()).toList();
      });

      await _box.put('cat', jsonMap);
      await _box.flush();

      log("💾 CategoryMap saved to Hive");
      log("📦 Saved Data: $jsonMap");
    } catch (e) {
      log("❌ Error saving categoryMap: $e");
    }
  }

  // =================  Sub Category =================

  FullSubCategoryModel? get subCategoryDetails {
    try {
      final data = _box.get('subCat');
      if (data == null) return null;
      return FullSubCategoryModel.fromJson(_deepConvertMap(data as Map));
    } catch (e) {
      log("Error parsing POC: $e");
      return null;
    }
  }

  Future<void> setSubCategory(FullSubCategoryModel? mm) async {
    try {
      if (mm == null) {
        await _box.delete('subCat');
      } else {
        await _box.put('subCat', mm.toJson());
        await _box.flush();
      }
    } catch (e) {
      log("Error in Module, $e");
    }
  }

  // =================  Sub Category =================

  CategoryProductModel? get categoryProdDetails {
    try {
      final data = _box.get('catProd');
      if (data == null) return null;
      return CategoryProductModel.fromJson(_deepConvertMap(data as Map));
    } catch (e) {
      log("Error parsing POC: $e");
      return null;
    }
  }

  Future<void> setCategoryProd(CategoryProductModel? mm) async {
    try {
      if (mm == null) {
        await _box.delete('catProd');
      } else {
        await _box.put('catProd', mm.toJson());
        await _box.flush();
      }
    } catch (e) {
      log("Error in Module, $e");
    }
  }

  T? read<T>(String key, {T? defaultValue}) {
    try {
      final value = _box.get(key, defaultValue: defaultValue);
      if (value == null) return defaultValue;

      if (value is Map) {
        final typeStr = T.toString();
        if (typeStr.contains('Map<String, dynamic>')) {
          return _deepConvertMap(value) as T;
        }
      }
      if (value is List) {
        final typeStr = T.toString();
        if (typeStr.contains('List<String>')) {
          return List<String>.from(value) as T;
        }
      }
      return value as T?;
    } catch (e) {
      log('Error reading Hive key $key: $e');
      return defaultValue;
    }
  }

  Map<String, dynamic> _deepConvertMap(Map map) {
    return map.map((key, value) {
      return MapEntry(
        key.toString(),
        (value is Map) ? _deepConvertMap(value) : (value is List ? _deepConvertList(value) : value),
      );
    });
  }

  List _deepConvertList(List list) {
    return list.map((value) {
      return (value is Map)
          ? _deepConvertMap(value)
          : (value is List ? _deepConvertList(value) : value);
    }).toList();
  }

  Future<void> write<T>(String key, T value) async {
    await _box.put(key, value);
    await _box.flush();
  }

  Future<void> delete(String key) async {
    await _box.delete(key);
    await _box.flush();
  }

  // Save addresses
  Future<void> setAddresses(List<DeliveryAddressData> list) async {
    final jsonString = jsonEncode(list.map((e) => e.toJson()).toList());

    await _box.put('addresses', jsonString);
    await _box.flush();
  }

  List<DeliveryAddressData> getAddresses() {
    try {
      final jsonString = _box.get('addresses', defaultValue: '[]') as String?;

      if (jsonString == null || jsonString.isEmpty || jsonString == "null") return [];

      final List decoded = jsonDecode(jsonString);

      return decoded.map((e) => DeliveryAddressData.fromJson(e)).toList();
    } catch (e) {
      log("Error fetching addresses from Hive: $e");
      return [];
    }
  }

  Future<void> clearAddresses() async {
    await _box.delete('addresses');
  }
  // ================= CLEAR =================

  Future<void> logout() async {
    final bool remember = rememberMe;
    final String mobile = savedMobile;
    final String password = savedPassword;

    await clearAll();

    if (remember) {
      await saveCredentials(mobile, password);
    }
  }

  Future<void> clearAll() async {
    await _box.clear();
    try {
      await GetStorage().erase();
    } catch (e) {
      log("Error clearing GetStorage: $e");
    }
  }
}
