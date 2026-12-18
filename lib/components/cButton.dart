import 'package:flutter/cupertino.dart';

import '../constants/cColors.dart';



class CButton extends StatelessWidget {
  final Function()? onPressed;
  final Widget text;
  final double? width;
  final double? height;
  final TextStyle? style;
  final Color? color;
  final Color? textColor;
  final Color? loadingColor;
  final EdgeInsets? contentPadding;
  final Color? borderColor;
  final BoxBorder? border;
  final double? borderRadius;
  final bool? loadingView;
  final DecorationImage? image;
final Widget? child;
  const CButton({
    super.key,
    this.onPressed,
    required this.text,
    this.width,
    this.height,
    this.color,
    this.style,
    this.image,
    this.loadingColor,
    this.textColor,
    this.loadingView,
    this.contentPadding,
    this.borderColor,
    this.borderRadius,
    this.border,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      
      decoration: BoxDecoration(
                  image:image,
          borderRadius: BorderRadius.circular(borderRadius ?? 16),
            border: border,
          color: onPressed != null
              ? (color ?? (borderColor ?? cPrimeryColor))
              : null),
      width: width,
      height: height ?? 55,
      child: CupertinoButton(
        pressedOpacity: .1,
        
        padding: EdgeInsets.all(0),
        onPressed: (loadingView ?? false) ? () {} : onPressed, minimumSize: Size(45, 45),
        child: Padding(
          padding: contentPadding ?? const EdgeInsets.all(8.0),
          child: (loadingView ?? false)
              ? Center(
                  child:child
                )
              : text,
        ),
      ),
    );
  }
}
