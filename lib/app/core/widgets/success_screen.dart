import 'package:construction_technect/app/core/utils/imports.dart';

class SuccessScreen extends StatefulWidget {
  final String? title;
  final String? header;
  final String? image;
  final Function()? onTap;

  const SuccessScreen({super.key, this.title, this.header, this.onTap, this.image});

  @override
  State<SuccessScreen> createState() => _SuccessScreenState();
}

class _SuccessScreenState extends State<SuccessScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1200), () {
      widget.onTap?.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          widget.header ?? "",
          style: MyTexts.bold16.copyWith(color: const Color(0xFF058200)),
          textAlign: TextAlign.left,
        ),
      ),
    );
  }
}
