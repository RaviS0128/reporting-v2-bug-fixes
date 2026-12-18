import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../constants/cColors.dart';
import '../constants/image_constants.dart';
import '../utils/display_utils.dart';

class CDropdownButton extends StatelessWidget {
  final TextEditingController? controller;
  final Function(String value)? onTap;
  final EdgeInsetsGeometry? contentPadding;
  final List<String>? dropdownItems;
  final String? value;
  final Color? boaderColor;
  final Widget? hintText;
  final BorderRadiusGeometry? borderRadius;
  final ValueChanged<String?>? onDropdownChanged;
  final Function(Object?)? onChanged;
  final List<DropdownMenuItem<String>>? items;
  const CDropdownButton({
    super.key,
    this.controller,
    this.onTap,
    this.contentPadding,
    this.dropdownItems,
    required this.value,
    this.onDropdownChanged,
    required this.onChanged,
    required this.items,
    this.boaderColor,
    this.hintText,
    this.borderRadius, required Text hint,
  }); 

  @override
Widget build(BuildContext context) {
  return Column(
    children: [
      DropdownButtonHideUnderline(
        child: DropdownButton2(

          
          isExpanded: true,
        //  value:items!.first ,
          hint: (value == null || value!.isEmpty) 
              ? hintText // Show hint when value is empty
              :Text(value!) , // Remove hint when value is selected
          items: items,
          onChanged: onChanged,
          iconStyleData: IconStyleData(
            icon: SvgPicture.asset(
              ImageConstants.arrowDownIconSvg,
              colorFilter: ColorFilter.mode(cBlackColor, BlendMode.srcIn),
            ),
          ),
          buttonStyleData: ButtonStyleData(
            padding: EdgeInsets.only(left: 10, right: 10),
            decoration: BoxDecoration(
              borderRadius: borderRadius ?? BorderRadius.circular(8),
              border: Border.all(
                color: boaderColor ?? cGrayColor,
              ),
              color: cWhiteColor,
            ),
            width: getWidth(context),
          ),
          dropdownStyleData: DropdownStyleData(
            maxHeight: 300,
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: cPrimeryColor2,
            ),
            elevation: 4,
            offset: const Offset(0, -10),
            scrollbarTheme: ScrollbarThemeData(
              radius: const Radius.circular(30),
              thickness: WidgetStateProperty.all<double>(2),
              thumbVisibility: WidgetStateProperty.all<bool>(true),
            ),
          ),
          menuItemStyleData: const MenuItemStyleData(
            height: 45,
            padding: EdgeInsets.only(left: 14, right: 14),
          ),
        ),
      ),
    ],
  );
}
}
