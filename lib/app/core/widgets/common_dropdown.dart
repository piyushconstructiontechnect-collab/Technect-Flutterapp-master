import 'package:construction_technect/app/core/utils/imports.dart';

class CommonDropdown<T> extends StatelessWidget {
  final String hintText;
  final List<T> items;
  final Rx<T?> selectedValue;
  final String Function(T) itemLabel;
  final Widget? prefix;
  final String? headerText;
  final Widget? suffix;
  final ValueChanged<T?>? onChanged;
  final bool? isRed;
  final bool enabled;
  final Color? borderColor;
  final String? Function(T?)? validator;
  final Widget? headerAction;

  const CommonDropdown({
    required this.hintText,
    required this.items,
    required this.selectedValue,
    required this.itemLabel,
    this.prefix,
    this.suffix,
    this.isRed = true,
    this.headerText,
    this.onChanged,
    this.enabled = true,
    this.borderColor,
    this.validator,
    this.headerAction,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if ((headerText ?? "").isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(headerText ?? "", style: MyTexts.medium14.copyWith(color: MyColors.gra54)),
                  if (isRed == true)
                    Text(
                      '*',
                      style: MyTexts.medium14.copyWith(color: MyColors.red33),
                    ),
                  if (headerAction != null) ...[const Spacer(), headerAction!],
                ],
              ),
              const Gap(5),
            ],
          ),
        Obx(() {
          // Explicitly read observables to ensure Obx tracks them
          selectedValue.value; // Record dependency
          if (items is RxList) {
            (items as RxList).length; // Record dependency
          }

          return DropdownButtonHideUnderline(
            child: ButtonTheme(
              alignedDropdown: true,
              child: DropdownButtonFormField<T>(
                value: items.contains(selectedValue.value) ? selectedValue.value : null,
                isExpanded: true,
                menuMaxHeight: 200,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: validator,
                decoration: InputDecoration(
                  prefixIcon: prefix != null
                      ? Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: prefix)
                      : null,
                  suffixIcon:
                      suffix ??
                      Icon(
                        Icons.keyboard_arrow_down,
                        size: 28,
                        color: enabled ? Colors.black : Colors.grey,
                      ),

                  enabledBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: MyColors.grayEA),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: MyColors.black),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: MyColors.red33),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: MyColors.red33),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  isDense: true,
                  filled: true,
                  fillColor: enabled ? Colors.white : Colors.grey.shade100,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  errorStyle: MyTexts.medium13.copyWith(color: MyColors.red33),
                ),
                hint: Text(
                  hintText,
                  style: MyTexts.medium13.copyWith(
                    color: MyColors.primary.withValues(alpha: 0.5),
                    fontFamily: MyTexts.SpaceGrotesk,
                  ),
                ),
                selectedItemBuilder: (context) {
                  return items.map((item) {
                    return Text(
                      itemLabel(item),
                      style: MyTexts.medium15.copyWith(
                        color: MyColors.primary,
                        fontFamily: MyTexts.SpaceGrotesk,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: true,
                    );
                  }).toList();
                },
                items: items.map((T item) {
                  return DropdownMenuItem<T>(
                    value: item,
                    child: Text(
                      itemLabel(item),
                      style: MyTexts.medium14.copyWith(
                        color: enabled ? MyColors.primary : Colors.grey.shade400,
                        fontFamily: MyTexts.SpaceGrotesk,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: enabled
                    ? (T? newValue) {
                        selectedValue.value = newValue;
                        onChanged?.call(newValue);
                      }
                    : null,
                dropdownColor: MyColors.white,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        }),
      ],
    );
  }
}
