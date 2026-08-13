import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/CRM/lead/addLead/controller/add_lead_controller.dart';

class LeadPreviewScreen extends GetView<AddLeadController> {
  const LeadPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_sharp, color: Colors.black, size: 20),
          onPressed: () => Get.back(),
        ),
        title: Text('Preview Lead', style: MyTexts.bold20.copyWith(color: Colors.black)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Verify the details below before submitting', style: MyTexts.regular16),
            const Gap(20),
            _previewRow('Lead ID', controller.leadIdCtrl.text),
            _previewRow('Connector Name', controller.connectorNameCtrl.text),
            _previewRow('Customer Name', controller.customerNameCtrl.text),
            _previewRow('Product', controller.productNameCtrl.text),
            _previewRow('Category', controller.categoryCtrl.text),
            _previewRow('Address', controller.customerAddressCtrl.text),
            _previewRow('Phone', controller.customerPhone.value),
            _previewRow('Email', controller.emailIdCtrl.text),
            _previewRow('GSTIN', controller.gstNumberCtrl.text),
            const Gap(32),
            RoundedButton(
              buttonName: 'Submit Lead',
              onTap: controller.createLead,
            ),
          ],
        ),
      ),
    );
  }

  Widget _previewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: MyTexts.medium14.copyWith(color: MyColors.gray5D)),
          const Gap(4),
          Text(value.isNotEmpty ? value : '-', style: MyTexts.regular14),
        ],
      ),
    );
  }
}
