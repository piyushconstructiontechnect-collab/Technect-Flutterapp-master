import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/CRM/lead/addLead/controller/add_lead_controller.dart';

class AddLeadScreen extends GetView<AddLeadController> {
  const AddLeadScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: hideKeyboard,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_sharp, color: Colors.black, size: 20),
            onPressed: () => Get.back(),
          ),
          title: Text('Add Lead', style: MyTexts.bold20.copyWith(color: Colors.black)),
          centerTitle: true,
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                physics: const BouncingScrollPhysics(),
                child: Form(
                  key: controller.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Gap(20),
                      _buildUploadSection(context),
                      const Gap(24),

                      _sectionTitle('Connector Information'),
                      const Gap(12),
                      _formField('Lead ID', controller.leadIdCtrl, hint: 'Auto-populated'),
                      const Gap(16),
                      _formField(
                        'Connector Name',
                        controller.connectorNameCtrl,
                        hint: 'Select or enter name',
                      ),
                      const Gap(16),
                      _formField('Connector ID', controller.connectorIdCtrl, hint: 'ID'),
                      const Gap(16),
                      _phoneField(
                        'Phone Number',
                        controller.connectorPhoneCtrl,
                        onTap: () => controller.openPhoneNumberBottomSheet(),
                      ),
                      const Gap(24),

                      _sectionTitle('Customer Details'),
                      const Gap(12),
                      _customerTypeToggle(),
                      const Gap(16),
                      _formField('Name', controller.customerNameCtrl, hint: 'Enter customer name'),
                      const Gap(16),
                      _formField(
                        'Address',
                        controller.customerAddressCtrl,
                        hint: 'Enter full address',
                        maxLines: 2,
                      ),
                      const Gap(16),
                      Row(
                        children: [
                          Expanded(
                            child: _formField(
                              'Phone Number',
                              controller.customerPhoneCtrl,
                              hint: 'Phone',
                              keyboardType: TextInputType.phone,
                            ),
                          ),
                          const Gap(12),
                          Expanded(
                            child: _formField(
                              'GSTIN',
                              controller.gstNumberCtrl,
                              hint: 'GST Number',
                            ),
                          ),
                        ],
                      ),
                      const Gap(16),
                      _formField(
                        'Email ID',
                        controller.emailIdCtrl,
                        hint: 'Enter email ID',
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const Gap(24),

                      _sectionTitle('POC Details'),
                      const Gap(12),
                      _formField('POC Name', controller.pocNameCtrl, hint: 'Enter POC name'),
                      const Gap(16),
                      _formField(
                        'POC Phone Number',
                        controller.pocPhoneCtrl,
                        hint: 'Enter POC phone',
                        keyboardType: TextInputType.phone,
                      ),
                      const Gap(24),

                      _sectionTitle('Product Information'),
                      const Gap(12),
                      _formField(
                        'Product Name',
                        controller.productNameCtrl,
                        hint: 'Enter product name',
                      ),
                      const Gap(16),
                      _formField(
                        'Product Code',
                        controller.productCodeCtrl,
                        hint: 'Enter product code',
                      ),
                      const Gap(16),
                      _formField(
                        'Main Category',
                        controller.mainCategoryCtrl,
                        hint: 'Main Category',
                      ),
                      const Gap(16),
                      _formField('Category', controller.categoryCtrl, hint: 'Category'),
                      const Gap(16),
                      _formField('Sub-Category', controller.subCategoryCtrl, hint: 'Sub-Category'),
                      const Gap(24),

                      _sectionTitle('Source'),
                      const Gap(12),
                      _sourceGrid(controller),
                      const Gap(32),

                      _submitButton(),
                      const Gap(40),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade100, width: 1.5)),
      ),
      child: Text(
        title.toUpperCase(),
        style: MyTexts.bold12.copyWith(color: MyColors.primary, letterSpacing: 1.2),
      ),
    );
  }

  Widget _buildUploadSection(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Obx(
            () => Container(
              height: 100,
              width: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.yellow.shade600, width: 2.5),
                color: Colors.grey.shade100,
              ),
              child: controller.selectedImage.value != null
                  ? ClipOval(child: Image.file(controller.selectedImage.value!, fit: BoxFit.cover))
                  : Icon(Icons.person, size: 60, color: Colors.grey.shade300),
            ),
          ),
          const Gap(12),
          GestureDetector(
            onTap: () => controller.pickImageBottomSheet(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Text('Upload Photo', style: MyTexts.medium12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _customerTypeToggle() {
    return Obx(
      () => Row(
        children: [
          Expanded(
            child: _toggleItem(
              'Company',
              controller.selectedCustomerType.value == 'Company',
              () => controller.selectedCustomerType.value = 'Company',
              Icons.business_outlined,
            ),
          ),
          const Gap(12),
          Expanded(
            child: _toggleItem(
              'Individual',
              controller.selectedCustomerType.value == 'Individual',
              () => controller.selectedCustomerType.value = 'Individual',
              Icons.person_outline,
            ),
          ),
        ],
      ),
    );
  }

  Widget _toggleItem(String label, bool isSelected, VoidCallback onTap, IconData icon) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? MyColors.primary : Colors.grey.shade300,
            width: isSelected ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: isSelected ? MyColors.primary.withOpacity(0.05) : Colors.white,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: isSelected ? MyColors.primary : Colors.grey),
            const Gap(8),
            Text(
              label,
              style: MyTexts.medium14.copyWith(
                color: isSelected ? MyColors.primary : Colors.grey,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _formField(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    String? hint,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: MyTexts.medium12.copyWith(color: Colors.grey.shade600)),
        const Gap(8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: MyTexts.medium14.copyWith(color: Colors.black87),
          validator: (value) {
            if (value == null || value.isEmpty) return '$label is required';
            return null;
          },
          decoration: InputDecoration(
            hintText: hint ?? 'Filled',
            hintStyle: MyTexts.regular14.copyWith(color: Colors.grey.shade400),
            fillColor: Colors.white,
            filled: true,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.blue.shade50),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: MyColors.primary, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red, width: 0.5),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _phoneField(
    String label,
    TextEditingController controller, {
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: MyTexts.medium12.copyWith(color: Colors.grey.shade600)),
        const Gap(8),
        GestureDetector(
          onTap: onTap,
          child: AbsorbPointer(
            child: TextFormField(
              controller: controller,
              style: MyTexts.medium14.copyWith(color: Colors.black87),
              decoration: InputDecoration(
                hintText: 'Filled',
                hintStyle: MyTexts.regular14.copyWith(color: Colors.grey.shade400),
                fillColor: Colors.white,
                filled: true,
                suffixIcon: const Icon(Icons.arrow_drop_down, color: Colors.grey),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.blue.shade50),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _sourceGrid(AddLeadController controller) {
    final sources = [
      'Field Marketing',
      'India Mart',
      'Just Dial',
      'Trade India',
      'Facebook',
      'Whatsapp',
      'Digital Marketing',
      'Referral',
      'Add New',
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: sources
          .map(
            (source) => Obx(() {
              final isSelected = controller.selectedSource.value == source;
              return GestureDetector(
                onTap: () {
                  controller.selectedSource.value = source;
                  if (source == 'Referral') {
                    controller.openReferralBottomSheet();
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: isSelected ? MyColors.primary : Colors.grey.shade200),
                    borderRadius: BorderRadius.circular(8),
                    color: isSelected ? MyColors.primary.withOpacity(0.05) : Colors.white,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isSelected ? Icons.check_box : Icons.check_box_outline_blank,
                        size: 16,
                        color: isSelected ? MyColors.primary : Colors.grey.shade400,
                      ),
                      const Gap(8),
                      Text(
                        source,
                        style: MyTexts.regular12.copyWith(
                          color: isSelected ? MyColors.primary : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          )
          .toList(),
    );
  }

  Widget _submitButton() {
    return Obx(
      () => SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: controller.isLoading.value ? null : () => controller.onSubmit(),
          style: ElevatedButton.styleFrom(
            backgroundColor: MyColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 4,
          ),
          child: controller.isLoading.value
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
              : Text('Continue', style: MyTexts.bold16.copyWith(color: Colors.white)),
        ),
      ),
    );
  }
}
