
import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/ProfileModel.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Home/home/models/merchant_profile_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/Profile/components/add_certificate.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/Profile/controllers/profile_controller.dart';
import 'package:dotted_border/dotted_border.dart';

class CertificationsComponent extends StatelessWidget {
  final ProfileController controller = Get.find<ProfileController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(
          child: Padding(padding: EdgeInsets.all(40.0), child: CircularProgressIndicator()),
        );
      }

      if (controller.certs.isEmpty) {
        return _buildEmptyState();
      }

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Your Certifications", style: MyTexts.bold18.copyWith(color: MyColors.gray2E)),
            const Gap(4),
            Text(
              "Manage your business compliance and verifying documents",
              style: MyTexts.medium13.copyWith(color: MyColors.grayA5),
            ),
            const Gap(24),
            ...controller.certs.asMap().entries.map((entry) {
              final index = entry.key;
              final cert = entry.value;
              return _buildPremiumCertCard(context, cert, index);
            }),
            const Gap(12),
            _buildAddButton(),
            const Gap(32),
          ],
        ),
      );
    });
  }

  Widget _buildPremiumCertCard(BuildContext context, Cert cert, int index) {
    final bool hasFile = cert.url != null && cert.url!.isNotEmpty;
    final bool isLocal =
        !hasFile &&
        controller.certificates.length > index &&
        (controller.certificates[index].filePath ?? "").isNotEmpty;

    final String? fileName = hasFile
        ? cert.originalName
        : (isLocal ? controller.certificates[index].name : null);

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasFile || isLocal ? MyColors.primary.withValues(alpha: 0.3) : MyColors.grayEA,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left status bar
              Container(width: 6, color: hasFile || isLocal ? MyColors.primary : MyColors.grayCD),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              cert.title ?? "Certificate",
                              style: MyTexts.bold16.copyWith(color: MyColors.gray2E),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          _buildStatusBadge(hasFile || isLocal),
                        ],
                      ),
                      const Gap(12),
                      if (hasFile || isLocal)
                        _buildFilePreview(fileName ?? "document.pdf", cert.url ?? "")
                      else
                        _buildUploadPlaceholder(index),
                      if (hasFile || isLocal) ...[
                        const Gap(16),
                        const Divider(height: 1, color: MyColors.grayEA),
                        const Gap(12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (hasFile)
                              _buildActionButton(
                                icon: Icons.visibility_outlined,
                                label: "View",
                                color: MyColors.primary,
                                onTap: () => controller.showCertificateDialog(
                                  cert.title ?? "Certificate",
                                  cert.url!,
                                ),
                              ),
                            const Gap(16),
                            _buildActionButton(
                              icon: Icons.delete_outline,
                              label: "Delete",
                              color: Colors.redAccent,
                              onTap: () => controller.removeCertificate(index),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(bool isUploaded) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isUploaded ? const Color(0xFFE8F5E9) : const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isUploaded ? Icons.check_circle : Icons.pending,
            size: 12,
            color: isUploaded ? Colors.green : MyColors.grayA5,
          ),
          const Gap(4),
          Text(
            isUploaded ? "Verified" : "Missing",
            style: MyTexts.bold12.copyWith(color: isUploaded ? Colors.green : MyColors.grayA5),
          ),
        ],
      ),
    );
  }

  Widget _buildFilePreview(String fileName, String url) {
    final isPdf = fileName.toLowerCase().endsWith('.pdf') || url.toLowerCase().contains('.pdf');

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isPdf ? const Color(0xFFFFEBEE) : const Color(0xFFE3F2FD),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            isPdf ? Icons.picture_as_pdf : Icons.image,
            color: isPdf ? Colors.red : MyColors.primary,
            size: 24,
          ),
        ),
        const Gap(12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                fileName,
                style: MyTexts.medium14.copyWith(color: MyColors.gray2E),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                isPdf ? "PDF Document" : "Image File",
                style: MyTexts.medium12.copyWith(color: MyColors.grayA5),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUploadPlaceholder(int index) {
    return InkWell(
      onTap: () => controller.pickAndSetCertificateFile(index),
      borderRadius: BorderRadius.circular(12),
      child: DottedBorder(
        options: const RectDottedBorderOptions(
          color: MyColors.grayCD,
          dashPattern: [6, 4],
        ),

        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            children: [
              const Icon(Icons.cloud_upload_outlined, color: MyColors.primary, size: 28),
              const Gap(8),
              Text(
                "Click to upload document",
                style: MyTexts.medium14.copyWith(color: MyColors.primary),
              ),
              Text(
                "Supports PDF, JPG, PNG (Max 2MB)",
                style: MyTexts.medium12.copyWith(color: MyColors.grayA5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const Gap(4),
          Text(label, style: MyTexts.bold14.copyWith(color: color)),
        ],
      ),
    );
  }

  Widget _buildAddButton() {
    return Center(
      child: GestureDetector(
        onTap: () {
          Get.to(() => AddCertificate())?.then((_) {
            controller.loadMerchantCertificates();
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: MyColors.primary),
            boxShadow: [
              BoxShadow(
                color: MyColors.primary.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add_circle_outline, color: MyColors.primary, size: 20),
              const Gap(8),
              Text(
                "Add Other Certification",
                style: MyTexts.bold14.copyWith(color: MyColors.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Gap(60),
          const Icon(Icons.assignment_turned_in_outlined, size: 80, color: MyColors.grayCD),
          const Gap(20),
          Text("No certifications found", style: MyTexts.bold18.copyWith(color: MyColors.grayA5)),
          const Gap(30),
          _buildAddButton(),
        ],
      ),
    );
  }

  Widget _buildCertificationItem(
    String title,
    String organization,
    String expiryDate,
    Documents document,
  ) {
    return DottedBorder(
      options: const RectDottedBorderOptions(
        color: Color(0xFF8C8C8C),
        dashPattern: [5, 5],
      ),

      child: Stack(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            decoration: BoxDecoration(
              color: MyColors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD9F0FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: SvgPicture.asset(
                      Asset.certificateIcon,
                      colorFilter: const ColorFilter.mode(MyColors.primary, BlendMode.srcIn),
                    ),
                  ),
                ),
                SizedBox(height: 2.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: MyTexts.medium22.copyWith(
                        color: MyColors.black,
                        fontFamily: MyTexts.SpaceGrotesk,
                      ),
                    ),
                    Text(
                      organization,
                      style: MyTexts.medium14.copyWith(
                        color: const Color(0xFF717171),
                        fontFamily: MyTexts.SpaceGrotesk,
                      ),
                    ),
                    SizedBox(height: 0.3.h),
                    Text(
                      expiryDate,
                      style: MyTexts.medium14.copyWith(
                        color: const Color(0xFF717171),
                        fontFamily: MyTexts.SpaceGrotesk,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 20, top: 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: () => controller.viewDocument(document),
                  child: SvgPicture.asset(Asset.eyeIcon, width: 26, height: 20),
                ),
                const SizedBox(width: 16),
                GestureDetector(
                  onTap: () => controller.showDeleteConfirmationDialog(
                    document.id ?? 0,
                    document.documentName ?? 'Document',
                  ),
                  child: SvgPicture.asset(Asset.delete, width: 20, height: 20),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
