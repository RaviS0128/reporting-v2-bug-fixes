import 'package:flutter/material.dart';

import '../constants/cColors.dart';
import '../resourses/text_styles.dart';


class CWithoutStarTextWidget extends StatelessWidget {
  final String? text;
  final Color? textColor;
  final TextStyle? style;
  const CWithoutStarTextWidget({
    super.key,
    required this.text,
    this.textColor,
    this.style

  });
  @override
  Widget build(BuildContext context) {
    return Text(
      text ?? "",
      style:style?? TextStyles.getSubTita16(
          textColor:textColor?? cBlackColor, fontWeight: FontWeight.w700),
    );
  }
}
