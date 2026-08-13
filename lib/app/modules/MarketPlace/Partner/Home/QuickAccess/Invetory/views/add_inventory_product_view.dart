// import 'dart:io';

// import 'package:construction_technect/app/core/utils/common_appbar.dart';
// import 'package:construction_technect/app/core/utils/common_fun.dart';
// import 'package:construction_technect/app/core/utils/imports.dart';
// import 'package:construction_technect/app/core/utils/input_field.dart';
// import 'package:construction_technect/app/core/widgets/success_screen.dart';
// import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/AddDeliveryAddress/models/delivery_address_model.dart';
// import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/QuickAccess/Invetory/controllers/add_inventory_controller.dart';
// import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/QuickAccess/Invetory/model/marketplace_category_models.dart';

// class AddInventoryProductView extends GetView<AddInventoryController> {
//   const AddInventoryProductView({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return PopScope(
//       canPop: false,
//       onPopInvokedWithResult: (didPop, result) {
//         if (!didPop) {
//           final currentPage = controller.pageController.page?.toInt() ?? 0;
//           if (currentPage == 0 || currentPage == 5) {
//             controller.clearProductData();
//             Get.back();
//           } else {
//             hideKeyboard();
//             controller.goBack();
//           }
//         }
//       },
//       child: Obx(
//         () => LoaderWrapper(
//           isLoading: controller.isLoading,
//           child: GestureDetector(
//             onTap: hideKeyboard,
//             child: Scaffold(
//               backgroundColor: Colors.white,
//               appBar: CommonAppBar(
//                 leading: GestureDetector(
//                   onTap: () {
//                     final currentPage = controller.pageController.page?.toInt() ?? 0;
//                     if (currentPage == 0 || currentPage == 5) {
//                       controller.clearProductData();
//                       Get.back();
//                     } else {
//                       hideKeyboard();
//                       controller.goBack();
//                     }
//                   },
//                   behavior: HitTestBehavior.translucent,
//                   child: const Padding(
//                     padding: EdgeInsets.only(left: 20.0),
//                     child: Icon(Icons.arrow_back_ios, color: Colors.black),
//                   ),
//                 ),
//                 title: Text(
//                   controller.isEditMode.value ? "Edit Material Product" : "Add Material Product",
//                 ),
//                 isCenter: false,
//               ),
//               body: Column(
//                 children: [
//                   Obx(() => _buildProgressBar(controller.currentStep.value)),
//                   Expanded(
//                     child: PageView(
//                       controller: controller.pageController,
//                       physics: const NeverScrollableScrollPhysics(),
//                       onPageChanged: (index) {
//                         controller.currentStep.value = index;
//                       },
//                       children: [
//                         _buildStep1(context),
//                         _buildStep2(context),
//                         _buildStep3(context),
//                         _buildStep4(context),
//                         _buildPreviewStep(context),
//                         _buildSuccessPage(),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//               bottomNavigationBar: Obx(() {
//                 final step = controller.currentStep.value;
//                 if (step == 5) return const SizedBox.shrink(); // Success
//                 return ColoredBox(
//                   color: Colors.white,
//                   child: SafeArea(
//                     child: Padding(
//                       padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
//                       child: Row(
//                         children: [
//                           if (step > 0)
//                             Expanded(
//                               child: OutlinedButton(
//                                 onPressed: () => controller.goBack(),
//                                 style: OutlinedButton.styleFrom(
//                                   padding: const EdgeInsets.symmetric(vertical: 12),
//                                   side: const BorderSide(color: MyColors.primary),
//                                   shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(12),
//                                   ),
//                                 ),
//                                 child: Text(
//                                   'Back',
//                                   style: MyTexts.medium16.copyWith(color: MyColors.primary),
//                                 ),
//                               ),
//                             ),
//                           if (step > 0) const Gap(16),
//                           Expanded(
//                             child: ElevatedButton(
//                               onPressed: () {
//                                 if (step == 4) {
//                                   if (controller.isEditMode.value) {
//                                     controller.updateProduct();
//                                   } else {
//                                     controller.createProduct();
//                                   }
//                                 } else {
//                                   controller.goNext();
//                                 }
//                               },
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: MyColors.primary,
//                                 padding: const EdgeInsets.symmetric(vertical: 12),
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(12),
//                                 ),
//                               ),
//                               child: Text(
//                                 step == 3
//                                     ? 'Preview'
//                                     : (step == 4
//                                           ? (controller.isEditMode.value ? "Update" : "Add Product")
//                                           : 'Next'),
//                                 style: MyTexts.medium16.copyWith(color: Colors.white),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 );
//               }),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildProgressBar(int currentStep) {
//     if (currentStep >= 4) return const SizedBox.shrink();

//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
//       color: MyColors.white,
//       child: Column(
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text("Product", style: MyTexts.medium14.copyWith(color: MyColors.black)),
//               Text(
//                 "${currentStep + 1}/4 Steps",
//                 style: MyTexts.medium14.copyWith(color: MyColors.black),
//               ),
//             ],
//           ),
//           const Gap(10),
//           ClipRRect(
//             borderRadius: BorderRadius.circular(10),
//             child: LinearProgressIndicator(
//               value: (currentStep + 1) / 4,
//               backgroundColor: MyColors.grayEA,
//               valueColor: const AlwaysStoppedAnimation<Color>(Colors.orange),
//               minHeight: 6,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildStep1(BuildContext context) {
//     return SingleChildScrollView(
//       padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
//       child: Form(
//         key: controller.formKey1,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // ─── Category Hierarchy ───────────────────────────
//             _sectionTitle("Category"),
//             const Gap(12),
//             // Inventory Type (required enum by API)
//             Obx(
//               () => Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text("Inventory Type", style: MyTexts.medium14.copyWith(color: MyColors.grey)),
//                   const Gap(6),
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 12),
//                     decoration: BoxDecoration(
//                       color: MyColors.grayF7,
//                       border: Border.all(color: MyColors.grayEA),
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: DropdownButtonHideUnderline(
//                       child: DropdownButton<String>(
//                         isExpanded: true,
//                         value: controller.selectedInventoryType.value,
//                         items: AddInventoryController.inventoryTypeOptions
//                             .map(
//                               (t) => DropdownMenuItem(
//                                 value: t,
//                                 child: Text(t, style: MyTexts.medium14),
//                               ),
//                             )
//                             .toList(),
//                         onChanged: (v) {
//                           if (v != null) controller.selectedInventoryType.value = v;
//                         },
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const Gap(12),
//             Obx(
//               () => _buildDropdown<MarketplaceModule>(
//                 label: "Module",
//                 value: controller.modules.firstWhereOrNull(
//                   (e) => e.id == controller.selectedModuleId.value,
//                 ),
//                 items: controller.modules,
//                 onChanged: (v) => controller.onModuleSelected(v?.id, v?.name),
//                 itemLabel: (e) => e.name,
//               ),
//             ),
//             const Gap(12),
//             Obx(
//               () => _buildDropdown<MarketplaceMainCategory>(
//                 label: "Main Category",
//                 value: controller.mainCategories.firstWhereOrNull(
//                   (e) => e.id == controller.selectedMainCategoryId.value,
//                 ),
//                 items: controller.mainCategories,
//                 onChanged: (v) => controller.onMainCategorySelected(v?.id),
//                 itemLabel: (e) => e.name,
//               ),
//             ),
//             const Gap(12),
//             Obx(
//               () => _buildDropdown<MarketplaceCategory>(
//                 label: "Category",
//                 value: controller.categories.firstWhereOrNull(
//                   (e) => e.id == controller.selectedCategoryId.value,
//                 ),
//                 items: controller.categories,
//                 onChanged: (v) => controller.onCategorySelected(v?.id),
//                 itemLabel: (e) => e.name,
//               ),
//             ),
//             const Gap(12),
//             Obx(
//               () => _buildDropdown<MarketplaceSubCategory>(
//                 label: "Sub Category",
//                 value: controller.subCategories.firstWhereOrNull(
//                   (e) => e.id == controller.selectedSubCategoryId.value,
//                 ),
//                 items: controller.subCategories,
//                 onChanged: (v) => controller.onSubCategorySelected(v?.id),
//                 itemLabel: (e) => e.name,
//               ),
//             ),
//             const Gap(12),
//             Obx(
//               () => _buildDropdown<MarketplaceCategoryProduct>(
//                 label: "Product Name",
//                 value: controller.categoryProducts.firstWhereOrNull(
//                   (e) => e.id == controller.selectedCategoryProductId.value,
//                 ),
//                 items: controller.categoryProducts,
//                 onChanged: (v) => controller.selectedCategoryProductId.value = v?.id,
//                 itemLabel: (e) => e.name,
//               ),
//             ),

//             const Gap(12),
//             Obx(
//               () => _buildDropdown<DeliveryAddressData>(
//                 label: "Warehouse/Dispatch Address *",
//                 value: controller.addresses.firstWhereOrNull(
//                   (e) => e.id == controller.selectedAddressId.value,
//                 ),
//                 items: controller.addresses,
//                 onChanged: (v) => controller.selectedAddressId.value = v?.id,
//                 itemLabel: (e) => e.label ?? e.fullAddress,
//               ),
//             ),
//             const Gap(24),
//             // ─── Basic Details ─────────────────────────────────
//             _sectionTitle("Basic Details"),
//             const Gap(12),
//             CommonTextField(
//               controller: controller.nameController,
//               hintText: "Display Name *",
//               validator: (val) => (val == null || val.isEmpty) ? "Enter name" : null,
//             ),
//             const Gap(12),
//             CommonTextField(controller: controller.brandController, hintText: "Brand"),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildStep2(BuildContext context) {
//     return SingleChildScrollView(
//       padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
//       child: Form(
//         key: controller.formKey2,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // ─── Pricing ───────────────────────────────────────
//             _sectionTitle("Pricing"),
//             const Gap(12),
//             Row(
//               children: [
//                 Expanded(
//                   child: CommonTextField(
//                     controller: controller.priceController,
//                     hintText: "Price *",
//                     keyboardType: TextInputType.number,
//                   ),
//                 ),
//                 const Gap(12),
//                 Expanded(
//                   child: CommonTextField(
//                     controller: controller.gstPercentageController,
//                     hintText: "GST % *",
//                     keyboardType: TextInputType.number,
//                   ),
//                 ),
//               ],
//             ),
//             const Gap(12),
//             Row(
//               children: [
//                 Expanded(
//                   child: CommonTextField(
//                     controller: controller.gstAmountController,
//                     hintText: "GST Amount *",
//                     keyboardType: TextInputType.number,
//                   ),
//                 ),
//                 const Gap(12),
//                 Expanded(
//                   child: CommonTextField(
//                     controller: controller.finalPriceController,
//                     hintText: "Final Price *",
//                     keyboardType: TextInputType.number,
//                   ),
//                 ),
//               ],
//             ),

//             const Gap(24),
//             // ─── Stock & Availability ──────────────────────────
//             _sectionTitle("Stock & Availability"),
//             const Gap(12),
//             CommonTextField(
//               controller: controller.stockController,
//               hintText: "Stock Quantity *",
//               keyboardType: TextInputType.number,
//             ),
//             const Gap(12),
//             CommonTextField(
//               controller: controller.warehouseDetailsController,
//               hintText: "Warehouse Details *",
//               maxLine: 2,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildStep3(BuildContext context) {
//     return SingleChildScrollView(
//       padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
//       child: Form(
//         key: controller.formKey3,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // ─── Specifications ────────────────────────────────
//             _sectionTitle("Specifications"),
//             const Gap(12),
//             Row(
//               children: [
//                 Expanded(
//                   child: CommonTextField(
//                     controller: controller.uomController,
//                     hintText: "UOM (e.g. kg, m) *",
//                   ),
//                 ),
//                 const Gap(12),
//                 Expanded(
//                   child: CommonTextField(
//                     controller: controller.uocController,
//                     hintText: "UOC (e.g. bag, ton) *",
//                   ),
//                 ),
//               ],
//             ),
//             const Gap(12),
//             Row(
//               children: [
//                 Expanded(
//                   child: CommonTextField(
//                     controller: controller.packageTypeController,
//                     hintText: "Package Type *",
//                   ),
//                 ),
//                 const Gap(12),
//                 Expanded(
//                   child: CommonTextField(
//                     controller: controller.shapeController,
//                     hintText: "Shape *",
//                   ),
//                 ),
//               ],
//             ),
//             const Gap(12),
//             Row(
//               children: [
//                 Expanded(
//                   child: CommonTextField(
//                     controller: controller.textureController,
//                     hintText: "Texture *",
//                   ),
//                 ),
//                 const Gap(12),
//                 Expanded(
//                   child: CommonTextField(
//                     controller: controller.colourController,
//                     hintText: "Colour *",
//                   ),
//                 ),
//               ],
//             ),
//             const Gap(12),
//             CommonTextField(controller: controller.sizeController, hintText: "Size *"),

//             const Gap(24),
//             // ─── Additional Properties (Optional) ─────────────
//             _sectionTitle("Additional Properties (Optional)"),
//             const Gap(12),
//             Row(
//               children: [
//                 Expanded(
//                   child: CommonTextField(
//                     controller: controller.specificGravityController,
//                     hintText: "Specific Gravity",
//                     keyboardType: TextInputType.number,
//                   ),
//                 ),
//                 const Gap(12),
//                 Expanded(
//                   child: CommonTextField(
//                     controller: controller.bulkDensityController,
//                     hintText: "Bulk Density",
//                     keyboardType: TextInputType.number,
//                   ),
//                 ),
//               ],
//             ),
//             const Gap(12),
//             Row(
//               children: [
//                 Expanded(
//                   child: CommonTextField(
//                     controller: controller.waterAbsorptionController,
//                     hintText: "Water Absorption",
//                     keyboardType: TextInputType.number,
//                   ),
//                 ),
//                 const Gap(12),
//                 Expanded(
//                   child: CommonTextField(
//                     controller: controller.moistureContentController,
//                     hintText: "Moisture Content",
//                     keyboardType: TextInputType.number,
//                   ),
//                 ),
//               ],
//             ),
//             const Gap(12),
//             Row(
//               children: [
//                 Expanded(
//                   child: CommonTextField(
//                     controller: controller.clayDustContentController,
//                     hintText: "Clay Dust Content",
//                     keyboardType: TextInputType.number,
//                   ),
//                 ),
//                 const Gap(12),
//                 Expanded(
//                   child: CommonTextField(
//                     controller: controller.siltContentController,
//                     hintText: "Silt Content",
//                     keyboardType: TextInputType.number,
//                   ),
//                 ),
//               ],
//             ),
//             const Gap(12),
//             CommonTextField(
//               controller: controller.finenessModulesController,
//               hintText: "Fineness Modules",
//             ),
//             const Gap(12),
//             CommonTextField(controller: controller.machineTypeController, hintText: "Machine Type"),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildStep4(BuildContext context) {
//     return SingleChildScrollView(
//       padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
//       child: Form(
//         key: controller.formKey4,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // ─── Media ────────────────────────────────────────
//             _sectionTitle("Additional Information"),
//             const Gap(16),
//             _buildImagePicker(),
//             const Gap(30),
//             CommonTextField(
//               headerText: 'Terms & Conditions',
//               hintText: "Enter terms & conditions",
//               maxLine: 3,
//               controller: controller.termsController,
//               borderRadius: 12,
//             ),
//             const Gap(20),
//             CommonTextField(
//               headerText: 'Description',
//               hintText: "Enter product description",
//               maxLine: 3,
//               controller: controller.descriptionController,
//               borderRadius: 12,
//             ),
//             const Gap(20),
//             CommonTextField(
//               headerText: 'Note',
//               hintText: "Write a note",
//               maxLine: 3,
//               controller: controller.noteController,
//               borderRadius: 12,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ─── PREVIEW STEP ─────────────────────────────────────────────
//   Widget _buildPreviewStep(BuildContext context) {
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(20),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text("Review your details", style: MyTexts.bold16),
//           const Gap(20),
//           _buildPreviewContainer(
//             title: "Basic Details",
//             children: [
//               _buildDetailRow("Inventory Type", controller.selectedInventoryType.value),
//               _buildDetailRow("Product Name", controller.nameController.text),
//               _buildDetailRow("Brand", controller.brandController.text),
//               _buildDetailRow("Description", controller.descriptionController.text),
//             ],
//           ),
//           const Gap(16),
//           _buildPreviewContainer(
//             title: "Pricing & Stock",
//             children: [
//               _buildDetailRow("Base Price", controller.priceController.text),
//               _buildDetailRow("GST Percentage", controller.gstPercentageController.text),
//               _buildDetailRow("GST Amount", controller.gstAmountController.text),
//               _buildDetailRow("Final Price", controller.finalPriceController.text),
//               _buildDetailRow("Stock Quantity", controller.stockController.text),
//               _buildDetailRow("Warehouse Details", controller.warehouseDetailsController.text),
//             ],
//           ),
//           const Gap(16),
//           _buildPreviewContainer(
//             title: "Specifications",
//             children: [
//               _buildDetailRow("UOM", controller.uomController.text),
//               _buildDetailRow("UOC", controller.uocController.text),
//               _buildDetailRow("Package Type", controller.packageTypeController.text),
//               _buildDetailRow("Shape", controller.shapeController.text),
//               _buildDetailRow("Texture", controller.textureController.text),
//               _buildDetailRow("Colour", controller.colourController.text),
//               _buildDetailRow("Size", controller.sizeController.text),
//               _buildDetailRow("Machine Type", controller.machineTypeController.text),
//             ],
//           ),
//           const Gap(16),
//           if (controller.pickedFilePathList.isNotEmpty)
//             _buildPreviewContainer(
//               title: "Images",
//               children: [
//                 SizedBox(
//                   height: 100,
//                   child: ListView.builder(
//                     scrollDirection: Axis.horizontal,
//                     itemCount: controller.pickedFilePathList.length,
//                     itemBuilder: (context, index) {
//                       return Padding(
//                         padding: const EdgeInsets.only(right: 8.0),
//                         child: ClipRRect(
//                           borderRadius: BorderRadius.circular(8),
//                           child: Image.file(
//                             File(controller.pickedFilePathList[index]),
//                             width: 100,
//                             height: 100,
//                             fit: BoxFit.cover,
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                 ),
//               ],
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildPreviewContainer({required String title, required List<Widget> children}) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: const Color(0xfff7f7f7),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: MyColors.grayEA),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(title, style: MyTexts.bold14),
//           const Gap(12),
//           const Divider(height: 1),
//           const Gap(12),
//           ...children,
//         ],
//       ),
//     );
//   }

//   Widget _buildDetailRow(String label, String value) {
//     final displayValue = value.isEmpty ? "N/A" : value;
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 8.0),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Expanded(
//             flex: 2,
//             child: Text(label, style: MyTexts.medium13.copyWith(color: MyColors.grey)),
//           ),
//           Expanded(
//             flex: 3,
//             child: Text(
//               displayValue,
//               style: MyTexts.medium13.copyWith(color: Colors.black),
//               textAlign: TextAlign.right,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ─── SUCCESS STEP ──────────────────────────────────────────────
//   Widget _buildSuccessPage() {
//     return SuccessScreen(
//       onTap: () {
//         controller.clearProductData();
//         Get.back(); // Go back to inventory view
//       },
//       header: controller.isEditMode.value
//           ? 'Material Product \nUpdated Successfully'
//           : 'Material Product \nAdded Successfully',
//     );
//   }

//   Widget _sectionTitle(String title) => Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       Text(title, style: MyTexts.bold16),
//       const Gap(4),
//       Container(height: 2, width: 40, color: MyColors.primary),
//     ],
//   );

//   Widget _buildDropdown<T>({
//     required String label,
//     required T? value,
//     required List<T> items,
//     required void Function(T?) onChanged,
//     required String Function(T) itemLabel,
//   }) {
//     final isEmpty = items.isEmpty;
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(label, style: MyTexts.medium14.copyWith(color: MyColors.grey)),
//         const Gap(6),
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 12),
//           decoration: BoxDecoration(
//             color: isEmpty ? MyColors.grayF7 : null,
//             border: Border.all(color: MyColors.grayEA),
//             borderRadius: BorderRadius.circular(10),
//           ),
//           child: isEmpty
//               ? SizedBox(
//                   height: 48,
//                   child: Align(
//                     alignment: Alignment.centerLeft,
//                     child: Text(
//                       "No items available",
//                       style: MyTexts.medium14.copyWith(color: MyColors.dustyGray),
//                     ),
//                   ),
//                 )
//               : DropdownButtonHideUnderline(
//                   child: DropdownButton<T>(
//                     isExpanded: true,
//                     value: value,
//                     hint: Text(
//                       "Select $label",
//                       style: MyTexts.medium13.copyWith(
//                         color: MyColors.primary.withValues(alpha: 0.5),
//                       ),
//                     ),
//                     items: items
//                         .map(
//                           (e) => DropdownMenuItem<T>(
//                             value: e,
//                             child: Text(itemLabel(e), style: MyTexts.medium14),
//                           ),
//                         )
//                         .toList(),
//                     onChanged: onChanged,
//                   ),
//                 ),
//         ),
//       ],
//     );
//   }

//   Widget _buildImagePicker() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         InkWell(
//           onTap: controller.pickImages,
//           child: Container(
//             height: 100,
//             width: double.infinity,
//             decoration: BoxDecoration(
//               border: Border.all(color: MyColors.grayEA),
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 const Icon(Icons.add_a_photo_outlined, color: MyColors.primary, size: 28),
//                 const Gap(8),
//                 Text("Tap to add images", style: MyTexts.regular14),
//               ],
//             ),
//           ),
//         ),
//         const Gap(12),
//         Obx(
//           () => controller.pickedFilePathList.isEmpty
//               ? const SizedBox.shrink()
//               : SizedBox(
//                   height: 80,
//                   child: ListView.separated(
//                     scrollDirection: Axis.horizontal,
//                     itemCount: controller.pickedFilePathList.length,
//                     separatorBuilder: (_, index) => const Gap(10),
//                     itemBuilder: (context, index) {
//                       return Stack(
//                         children: [
//                           ClipRRect(
//                             borderRadius: BorderRadius.circular(8),
//                             child: Image.file(
//                               File(controller.pickedFilePathList[index]),
//                               width: 80,
//                               height: 80,
//                               fit: BoxFit.cover,
//                             ),
//                           ),
//                           Positioned(
//                             right: 2,
//                             top: 2,
//                             child: GestureDetector(
//                               onTap: () => controller.removeImage(index),
//                               child: Container(
//                                 padding: const EdgeInsets.all(2),
//                                 decoration: const BoxDecoration(
//                                   color: Colors.red,
//                                   shape: BoxShape.circle,
//                                 ),
//                                 child: const Icon(Icons.close, size: 14, color: Colors.white),
//                               ),
//                             ),
//                           ),
//                         ],
//                       );
//                     },
//                   ),
//                 ),
//         ),
//       ],
//     );
//   }
// }
