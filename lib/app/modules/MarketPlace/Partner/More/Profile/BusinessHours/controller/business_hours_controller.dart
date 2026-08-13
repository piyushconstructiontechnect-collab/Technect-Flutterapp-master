import "dart:developer";

import 'package:construction_technect/app/core/utils/globals.dart';
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/merchant_profile_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/services/HomeService.dart';

class BusinessHoursController extends GetxController {
  RxBool isEnabled = true.obs;

  // final DashBoardController _dashBoardController = Get.find<DashBoardController>();
  Rx<MerchantBusninessHours?>? busninessHours1 = Rx<MerchantBusninessHours?>(
    null,
  );
  final HomeService _homeService = Get.find<HomeService>();

  Map<String, RxBool> daysEnabled = {
    "Monday": true.obs,
    "Tuesday": true.obs,
    "Wednesday": true.obs,
    "Thursday": true.obs,
    "Friday": true.obs,
    "Saturday": true.obs,
    "Sunday": false.obs,
  };

  void updateDaysFromApi(Map<String, dynamic> apiDays) {
    apiDays.forEach((day, value) {
      if (daysEnabled.containsKey(day)) {
        daysEnabled[day]!.value = value as bool;
      }
    });
  }

  final Map<String, TextEditingController> fromControllers = {};
  final Map<String, TextEditingController> toControllers = {};

  final Map<String, RxString> fromPeriods = {};
  final Map<String, RxString> toPeriods = {};
  @override
  void onInit() {
    super.onInit();
    log("SAtFRi ${storage.merchnatBizHours?.saturday}");
    busninessHours1?.value = storage.merchnatBizHours;
    log("Saturday ${busninessHours1?.value?.saturday}");

    daysEnabled = {
      "Monday": busninessHours1?.value?.monday?.closed?.obs ?? true.obs,
      "Tuesday": busninessHours1?.value?.tuesday?.closed?.obs ?? true.obs,
      "Wednesday": busninessHours1?.value?.wednesday?.closed?.obs ?? true.obs,
      "Thursday": busninessHours1?.value?.thursday?.closed?.obs ?? true.obs,
      "Friday": busninessHours1?.value?.friday?.closed?.obs ?? true.obs,
      "Saturday": busninessHours1?.value?.saturday?.closed?.obs ?? true.obs,
      "Sunday": busninessHours1?.value?.sunday?.closed?.obs ?? false.obs,
    };
    for (final day in daysEnabled.keys) {
      fromControllers[day] = TextEditingController();
      toControllers[day] = TextEditingController();
      fromPeriods[day] = "AM".obs;
      toPeriods[day] = "PM".obs;

      // Add listeners to update button state in real-time
      fromControllers[day]!.addListener(checkFormValidity);
      toControllers[day]!.addListener(checkFormValidity);
      // Listen to day toggle changes
      daysEnabled[day]!.listen((_) => checkFormValidity());
    }
    // Listen to master toggle
    isEnabled.listen((_) => checkFormValidity());

    loadPreviousHours();
  }

  @override
  void onClose() {
    for (final controller in fromControllers.values) {
      controller.dispose();
    }
    for (final controller in toControllers.values) {
      controller.dispose();
    }
    super.onClose();
  }

  void validateTimeInput(String value, String day, String type) {
    if (value.isNotEmpty) {
      final int? hour = int.tryParse(value);
      if (hour == null || hour < 0 || hour > 12) {
        if (type == 'from') {
          fromControllers[day]?.clear();
        } else {
          toControllers[day]?.clear();
        }
        SnackBars.errorSnackBar(
          content: "Please enter valid time (0-12 hours)",
          time: 2,
        );
      }
    }
  }

  void loadPreviousHours() {
    busninessHours1?.value = storage.merchnatBizHours;
    if (busninessHours1?.value != null) {
      daysEnabled = {
        "Monday": busninessHours1?.value?.monday?.closed?.obs ?? true.obs,
        "Tuesday": busninessHours1?.value?.tuesday?.closed?.obs ?? true.obs,
        "Wednesday": busninessHours1?.value?.wednesday?.closed?.obs ?? true.obs,
        "Thursday": busninessHours1?.value?.thursday?.closed?.obs ?? true.obs,
        "Friday": busninessHours1?.value?.friday?.closed?.obs ?? true.obs,
        "Saturday": busninessHours1?.value?.saturday?.closed?.obs ?? true.obs,
        "Sunday": busninessHours1?.value?.sunday?.closed?.obs ?? false.obs,
      };
      fromControllers["Monday"]!.text =
          convert24hToAmPm(busninessHours1?.value?.monday?.open, "Monday", "from") ?? "";
      fromControllers["Tuesday"]!.text =
          convert24hToAmPm(busninessHours1?.value?.tuesday?.open, "Tuesday", "from") ?? "";
      fromControllers["Wednesday"]!.text =
          convert24hToAmPm(busninessHours1?.value?.wednesday?.open, "Wednesday", "from") ?? "";
      fromControllers["Thursday"]!.text =
          convert24hToAmPm(busninessHours1?.value?.thursday?.open, "Thursday", "from") ?? "";
      fromControllers["Friday"]!.text =
          convert24hToAmPm(busninessHours1?.value?.friday?.open, "Friday", "from") ?? "";
      fromControllers["Saturday"]!.text =
          convert24hToAmPm(busninessHours1?.value?.saturday?.open, "Saturday", "from") ?? "";
      fromControllers["Sunday"]!.text =
          convert24hToAmPm(busninessHours1?.value?.sunday?.open, "Sunday", "from") ?? "";

      toControllers["Monday"]!.text =
          convert24hToAmPm(busninessHours1?.value?.monday?.close, "Monday", "to") ?? "";
      toControllers["Tuesday"]!.text =
          convert24hToAmPm(busninessHours1?.value?.tuesday?.close, "Tuesday", "to") ?? "";
      toControllers["Wednesday"]!.text =
          convert24hToAmPm(busninessHours1?.value?.wednesday?.close, "Wednesday", "to") ?? "";
      toControllers["Thursday"]!.text =
          convert24hToAmPm(busninessHours1?.value?.thursday?.close, "Thursday", "to") ?? "";
      toControllers["Friday"]!.text =
          convert24hToAmPm(busninessHours1?.value?.friday?.close, "Friday", "to") ?? "";
      toControllers["Saturday"]!.text =
          convert24hToAmPm(busninessHours1?.value?.saturday?.close, "Saturday", "to") ?? "";
      toControllers["Sunday"]!.text =
          convert24hToAmPm(busninessHours1?.value?.sunday?.close, "Sunday", "to") ?? "";
    }
    busninessHours1?.refresh();
    checkFormValidity();
  }

  String? convert24hToAmPm(String? time, String day, String type) {
    if (time != null) {
      final parts = time.split(":");
      if (parts.length < 2) return null;

      final int hour = int.tryParse(parts[0]) ?? 0;
      final int minute = int.tryParse(parts[1]) ?? 0;

      final period = hour >= 12 ? "PM" : "AM";
      final displayHour = hour % 12 == 0 ? 12 : hour % 12;
      final displayMinute = minute.toString().padLeft(2, '0');

      // Update the period Rx variable
      if (type == 'from') {
        fromPeriods[day]?.value = period;
      } else {
        toPeriods[day]?.value = period;
      }

      return "${displayHour.toString().padLeft(2, '0')}:$displayMinute";
    }
    return null;
  }

  void loadPreviousBusinessHours(List<Map<String, dynamic>> previousData) {
    log('📅 Loading previous business hours data');

    for (final dayData in previousData) {
      final dayName = dayData['day_name'] as String;
      final isOpen = dayData['is_open'] as bool;

      if (daysEnabled.containsKey(dayName)) {
        daysEnabled[dayName]!.value = isOpen;

        if (isOpen && dayData['open_time'] != 'Closed') {
          final openTime = dayData['open_time'] as String;
          final closeTime = dayData['close_time'] as String;

          final openHour = openTime.replaceAll(':00', '');
          final closeHour = closeTime.replaceAll(':00', '');
          String removeAmPm(String time) {
            return time
                .replaceAll(RegExp('(AM|PM)', caseSensitive: false), "")
                .trim();
          }

          fromControllers[dayName]?.text = removeAmPm(openHour);
          toControllers[dayName]?.text = removeAmPm(closeHour);

          log('📅 Restored $dayName: $openHour - $closeHour');
        } else {
          fromControllers[dayName]?.text = '';
          toControllers[dayName]?.text = '';
          log('📅 $dayName is closed');
        }
      }
    }
  }

  bool isValidTimeRange(String input) {
    final regex = RegExp(
      r'^([01]\d|2[0-3]):([0-5]\d)\s-\s([01]\d|2[0-3]):([0-5]\d)$',
    );

    if (!regex.hasMatch(input)) return false;

    final parts = input.split(' - ');
    final start = parts[0].split(':');
    final end = parts[1].split(':');

    final startMinutes = int.parse(start[0]) * 60 + int.parse(start[1]);
    final endMinutes = int.parse(end[0]) * 60 + int.parse(end[1]);

    return endMinutes > startMinutes;
  }

  String convertAmPmTo24Hour(String time) {
    final regex = RegExp(
      r'^(\d{1,2}):(\d{2})\s?(AM|PM)$',
      caseSensitive: false,
    );

    final match = regex.firstMatch(time.trim());
    if (match == null) {
      throw const FormatException("Invalid AM/PM time format");
    }

    int hour = int.parse(match.group(1)!);
    final int minute = int.parse(match.group(2)!);
    final String period = match.group(3)!.toUpperCase();

    if (hour < 1 || hour > 12 || minute < 0 || minute > 59) {
      throw const FormatException("Invalid time values");
    }

    if (period == "AM") {
      hour = hour == 12 ? 0 : hour;
    } else {
      hour = hour == 12 ? 12 : hour + 12;
    }

    return "${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}";
  }

  bool isTimeGreater24(String t1, String t2) {
    int toMinutes(String t) {
      final parts = t.split(':');
      return int.parse(parts[0]) * 60 + int.parse(parts[1]);
    }

    return toMinutes(t1) > toMinutes(t2);
  }

  Future<void> onHoursSubmit() async {
    try {
      if (!isEnabled.value) {
        SnackBars.errorSnackBar(content: "Please enable business hours");
        return;
      }

      // Validate that at least one day is enabled as "open"
      bool atLeastOneDayOpen = false;
      for (final day in daysEnabled.keys) {
        if (daysEnabled[day]!.value) {
          atLeastOneDayOpen = true;
          break;
        }
      }

      if (!atLeastOneDayOpen) {
        SnackBars.errorSnackBar(content: "Business hours are mandatory. Please set hours for at least one day.");
        return;
      }

      // Validate that open days have both from and to times filled
      for (final day in daysEnabled.keys) {
        final isOpen = daysEnabled[day]!.value;
        if (isOpen) {
          final fromText = fromControllers[day]!.text.trim();
          final toText = toControllers[day]!.text.trim();
          if (fromText.isEmpty || toText.isEmpty) {
            SnackBars.errorSnackBar(
              content: "Please set open and close time for $day",
            );
            return;
          }
        }
      }

      final Map<String, dynamic> addDays = {};

      for (final day in daysEnabled.keys) {
        final bool isOpen = daysEnabled[day]!.value;

        if (isOpen) {
          // Day is open — use the time values from controllers + periods
          final String openTimeText = fromControllers[day]!.text.trim();
          final String closeTimeText = toControllers[day]!.text.trim();
          
          final String openPeriod = fromPeriods[day]!.value;
          final String closePeriod = toPeriods[day]!.value;

          final String openTime = "$openTimeText $openPeriod";
          final String closeTime = "$closeTimeText $closePeriod";

          addDays[day.toLowerCase()] = {
            "open": openTime,
            "close": closeTime,
            "closed": false,
          };
        } else {
          // Day is closed
          addDays[day.toLowerCase()] = {
            "open": null,
            "close": null,
            "closed": true,
          };
        }
      }

      log('$addDays');
      final response = await _homeService.updateBusinessHours(
        storage.merchantID,
        addDays,
      );
      if (response) {
        // Clear merchant profile cache to ensure real-time update
        myPref.clearMerchantProfileData();

        Navigator.pop(Get.context!, true);
        
        await storage.setMerchantBizHours(
          MerchantBusninessHours.fromJson(addDays),
        );
        loadPreviousHours();
        SnackBars.successSnackBar(
          content: "Successfully updated Business Hours",
        );
      } else {
        SnackBars.errorSnackBar(content: "Business Hours Update Failed");
      }
    } catch (e) {
      log(e.toString());
      SnackBars.errorSnackBar(
        content: "Business Hours Update Failed, try again later",
      );
    }
  }

  void onSubmit() {
    if (!isEnabled.value) {
      SnackBars.errorSnackBar(content: "Please enable business hours");
      return;
    }

    bool hasValidHours = false;
    for (final day in daysEnabled.keys) {
      if (daysEnabled[day]!.value &&
          fromControllers[day]?.text.isNotEmpty == true &&
          toControllers[day]?.text.isNotEmpty == true) {
        final fromHour = int.tryParse(fromControllers[day]!.text);
        final toHour = int.tryParse(toControllers[day]!.text);

        if (fromHour != null &&
            toHour != null &&
            fromHour >= 1 &&
            fromHour <= 24 &&
            toHour >= 1 &&
            toHour <= 24) {
          hasValidHours = true;
        } else {
          SnackBars.errorSnackBar(
            content:
                "Invalid time format for $day. Please enter valid hours (1-24) and ensure 'From' time is before 'To' time",
            time: 4,
          );
          return;
        }
      }
    }

    if (!hasValidHours) {
      SnackBars.errorSnackBar(
        content: "Please set valid business hours for at least one day",
      );
      return;
    }

    final List<Map<String, dynamic>> businessHoursData = [];
    final Map<String, int> dayToWeekMap = {
      "Monday": 1,
      "Tuesday": 2,
      "Wednesday": 3,
      "Thursday": 4,
      "Friday": 5,
      "Saturday": 6,
      "Sunday": 0,
    };

    for (final day in daysEnabled.keys) {
      final dayOfWeek = dayToWeekMap[day]!;

      if (daysEnabled[day]!.value &&
          fromControllers[day]?.text.isNotEmpty == true &&
          toControllers[day]?.text.isNotEmpty == true) {
        businessHoursData.add({
          "day_of_week": dayOfWeek,
          "day_name": day,
          "is_open": true,
          "open_time":
              "${fromControllers[day]?.text.padLeft(2, '0')}:00 ${fromPeriods[day]!.value}",
          "close_time":
              "${toControllers[day]?.text.padLeft(2, '0')}:00 ${toPeriods[day]!.value}",
        });
      } else {
        businessHoursData.add({
          "day_of_week": dayOfWeek,
          "day_name": day,
          "is_open": false,
          "open_time": "",
          "close_time": "",
        });
      }
    }

    Get.back(result: businessHoursData);
  }

  RxBool isFormValid = false.obs;

  void checkFormValidity() {
    if (!isEnabled.value) {
      isFormValid.value = false;
      return;
    }

    bool atLeastOneOpen = false;
    bool allOpenDaysFilled = true;

    for (final day in daysEnabled.keys) {
      if (daysEnabled[day]!.value) {
        atLeastOneOpen = true;
        final fromText = fromControllers[day]?.text.trim() ?? "";
        final toText = toControllers[day]?.text.trim() ?? "";
        
        if (fromText.isEmpty || toText.isEmpty) {
          allOpenDaysFilled = false;
          break;
        }
      }
    }

    isFormValid.value = atLeastOneOpen && allOpenDaysFilled;
  }
}
