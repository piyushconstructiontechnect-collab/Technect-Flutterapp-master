import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/modules/CRM/dashboard/accounts/controller/accounts_controller.dart';
import 'package:construction_technect/app/modules/CRM/dashboard/accounts/widget/account_bills_status_widget.dart';
import 'package:construction_technect/app/modules/CRM/dashboard/accounts/widget/account_lead_item_Card.dart';
import 'package:construction_technect/app/modules/CRM/dashboard/accounts/widget/today_account_card.dart';

class AccountBillsScreen extends GetView<AccountsController> {
  const AccountBillsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TodayAccountCard(),
        const Gap(15),
        GestureDetector(
          onTap: () {},
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: MyColors.grayEA),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.add, size: 22),
                const SizedBox(width: 8),
                Text('Add New Bill', style: MyTexts.medium14),
              ],
            ),
          ),
        ),
        const Gap(8),
        // const SearchSortWidget(),
        // const Gap(20),
        const AccountBillsStatusWidget(),
        Obx(() {
          if (controller.filteredbills.isEmpty) {
            return Padding(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).size.height / 5,
              ),
              child: Center(
                child: Text(
                  "No Bill found",
                  style: MyTexts.medium14.copyWith(color: MyColors.gray2E),
                ),
              ),
            );
          }

          return Column(
            children: controller.filteredbills
                .map(
                  (l) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: AccountItemCard(lead: l, controller: controller),
                  ),
                )
                .toList(),
          );
        }),

        const SizedBox(height: 24),
      ],
    );
  }
}
