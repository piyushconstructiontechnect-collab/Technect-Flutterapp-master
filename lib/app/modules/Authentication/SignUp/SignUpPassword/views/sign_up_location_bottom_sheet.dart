import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpDetails/views/sign_up_details_view.dart';
import 'package:construction_technect/app/modules/Authentication/SignUp/SignUpPassword/controllers/sign_up_password_controller.dart';
import 'package:flutter/gestures.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';

class SignUpLocationBottomSheet extends StatelessWidget {
  SignUpLocationBottomSheet({super.key});

  final controller = Get.put(SignUpPasswordController(), permanent: true);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Get.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: Stack(
        children: [
          // Map Background
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
            child: Obx(
              () => GoogleMap(
                onMapCreated: controller.onMapCreated,
                onCameraMove: controller.onCameraMove,
                onCameraIdle: controller.onCameraIdle,
                gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                  Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer()),
                },
                initialCameraPosition: CameraPosition(
                  target: controller.currentPosition.value,
                  zoom: controller.mapZoom.value,
                ),
                myLocationEnabled: true,
                mapToolbarEnabled: false,
                zoomControlsEnabled: false,
                padding: const EdgeInsets.only(bottom: 300, top: 20),
              ),
            ),
          ),

          // Center Pin
          const Center(
            child: Padding(
              padding: EdgeInsets.only(bottom: 35),
              child: Icon(Icons.location_on, color: MyColors.primary, size: 45),
            ),
          ),

          // Draggable Bottom Sheet for Address Form
          DraggableScrollableSheet(
            initialChildSize: 0.45,
            minChildSize: 0.3,
            maxChildSize: 0.9,
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, spreadRadius: 5)],
                ),
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 50,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const Gap(24),
                      Text("Select location type", style: MyTexts.bold16),
                      const Gap(12),
                      Obx(
                        () => Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: controller.labelOptions.map((label) {
                            final isSelected = controller.selectedLabel.value == label;
                            return GestureDetector(
                              onTap: () => controller.selectedLabel.value = label,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isSelected ? MyColors.primary : MyColors.white,
                                  borderRadius: BorderRadius.circular(25),
                                  border: Border.all(
                                    color: isSelected ? MyColors.primary : MyColors.grayEA,
                                  ),
                                ),
                                child: Text(
                                  label.capitalizeFirst!,
                                  style: MyTexts.medium14.copyWith(
                                    color: isSelected ? Colors.white : MyColors.fontBlack,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      Obx(() {
                        if (controller.selectedLabel.value == 'other') {
                          return Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: CommonTextField(
                              headerText: "Location Name",
                              hintText: "e.g. Grandma's House",
                              controller: controller.othersLabelController,
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      }),
                      const Gap(24),
                      Text("Address Details", style: MyTexts.bold16),
                      const Gap(16),
                      CommonTextField(
                        headerText: "House no. and floor",
                        hintText: "Enter house no. and floor",
                        controller: controller.houseNoController,
                      ),
                      const Gap(16),
                      CommonTextField(
                        headerText: "Building and block number (Optional)",
                        hintText: "Enter building and block number",
                        controller: controller.buildingBlockController,
                      ),
                      const Gap(16),
                      CommonTextField(
                        headerText: "Landmark and Area name (Optional)",
                        hintText: "Enter landmark or area",
                        controller: controller.landmarkAreaController,
                      ),
                      const Gap(16),
                      Row(
                        children: [
                          Expanded(
                            child: CommonTextField(
                              headerText: "Pincode",
                              hintText: "Pincode",
                              controller: controller.pincodeController,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const Gap(16),
                          Expanded(
                            child: CommonTextField(
                              headerText: "City",
                              hintText: "City",
                              controller: controller.cityController,
                            ),
                          ),
                        ],
                      ),
                      const Gap(16),
                      Row(
                        children: [
                          Expanded(
                            child: CommonTextField(
                              headerText: "State",
                              hintText: "State",
                              controller: controller.stateController,
                            ),
                          ),
                          const Gap(16),
                          Expanded(
                            child: CommonTextField(
                              headerText: "Country",
                              hintText: "Country",
                              controller: controller.countryController,
                            ),
                          ),
                        ],
                      ),
                      const Gap(32),
                      Obx(
                        () => RoundedButton(
                          buttonName: 'Continue',
                          isLoading: controller.isLoading.value,
                          onTap: () {
                            if (controller.validateAddress()) {
                              Get.back(); // close location sheet
                              Get.bottomSheet(
                                const SignUpDetailsView(),
                                backgroundColor: Colors.transparent,
                                isScrollControlled: true,
                              );
                            }
                          },
                          height: 55,
                          borderRadius: 12,
                          color: MyColors.primary,
                        ),
                      ),
                      Gap(MediaQuery.of(context).viewInsets.bottom > 0 ? 300 : 50),
                    ],
                  ),
                ),
              );
            },
          ),

          // Floating Search Bar
          Positioned(
            top: 20,
            left: 16,
            right: 16,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: const [
                  BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4)),
                ],
              ),
              child: GooglePlaceAutoCompleteTextField(
                textEditingController: controller.searchController,
                googleAPIKey: "AIzaSyAgyOP5KnUC1XJlmp2q7lVBsWpaF6ZsT9Q",
                inputDecoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search, color: MyColors.primary),
                  hintText: 'Search for area, street name..',
                  hintStyle: MyTexts.regular14.copyWith(color: MyColors.darkGray),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
                countries: const ["in"],
                getPlaceDetailWithLatLng: (Prediction prediction) {
                  if (prediction.lat != null && prediction.lng != null) {
                    final LatLng newPosition = LatLng(
                      double.parse(prediction.lat!),
                      double.parse(prediction.lng!),
                    );
                    controller.isSearching.value = true;
                    controller.mapController.animateCamera(
                      CameraUpdate.newLatLngZoom(newPosition, 16.0),
                    );
                    controller.currentPosition.value = newPosition;
                    controller.selectedAddress.value = prediction.description ?? '';
                    controller.searchController.text = prediction.description ?? '';
                  }
                },
                itemClick: (Prediction prediction) {
                  controller.searchController.text = prediction.description ?? '';
                },
              ),
            ),
          ),

          // Current Location Button
          Positioned(
            bottom: Get.height * 0.45 + 20,
            right: 16,
            child: FloatingActionButton(
              onPressed: () => controller.getCurrentLocation(),
              backgroundColor: Colors.white,
              mini: true,
              child: const Icon(Icons.my_location, color: MyColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}
