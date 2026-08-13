import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/FAQ/controller/faq_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/More/FAQ/model/faq_model.dart';

class FaqScreen extends GetView<FAQController> {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'F.A.Q’S',
          style: MyTexts.bold18.copyWith(color: MyColors.black),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black, size: 22),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.faqList.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.faqError.value.isNotEmpty && controller.faqList.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                Text(
                  controller.faqError.value,
                  style: MyTexts.medium16.copyWith(color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        if (controller.faqList.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.help_outline, size: 64, color: Colors.grey.shade300),
                const SizedBox(height: 16),
                Text(
                  'No FAQs available',
                  style: MyTexts.medium16.copyWith(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          itemCount: controller.faqList.length,
          itemBuilder: (context, index) {
            final faq = controller.faqList[index];
            return _buildFaqItem(faq, index);
          },
        );
      }),
    );
  }

  Widget _buildFaqItem(FAQ faq, int index) {
    return Obx(() {
      final isExpanded = controller.selectedIndex.contains(index);
      return AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: isExpanded ? MyColors.primary.withOpacity(0.02) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isExpanded
                ? MyColors.primary.withOpacity(0.3)
                : Colors.grey.shade200,
          ),
          boxShadow: [
            if (isExpanded)
              BoxShadow(
                color: MyColors.primary.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Column(
          children: [
            InkWell(
              onTap: () {
                if (controller.selectedIndex.contains(index)) {
                  controller.selectedIndex.remove(index);
                } else {
                  controller.selectedIndex
                      .clear(); // Close others for a cleaner accordion feel
                  controller.selectedIndex.add(index);
                }
              },
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isExpanded
                            ? MyColors.primary.withOpacity(0.1)
                            : Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.question_answer_outlined,
                        size: 20,
                        color: isExpanded
                            ? MyColors.primary
                            : Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        faq.question ?? "",
                        style: MyTexts.bold15.copyWith(
                          color: isExpanded ? MyColors.primary : MyColors.black,
                          height: 1.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 300),
                      child: Icon(
                        Icons.keyboard_arrow_down,
                        color: isExpanded
                            ? MyColors.primary
                            : Colors.grey.shade400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedCrossFade(
              firstChild: const SizedBox(width: double.infinity),
              secondChild: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Divider(color: MyColors.primary.withOpacity(0.1)),
                    const SizedBox(height: 8),
                    Text(
                      faq.answer ?? "",
                      style: MyTexts.medium12.copyWith(
                        color: MyColors.gra54,
                        height: 1.6,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.justify,
                    ),
                  ],
                ),
              ),
              crossFadeState: isExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 300),
            ),
          ],
        ),
      );
    });
  }
}
