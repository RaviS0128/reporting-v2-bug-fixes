
import 'package:flutter/material.dart';

import '../constants/cColors.dart';
import '../resourses/text_styles.dart';
import '../utils/display_utils.dart';

class CProgressIndicaterWidget extends StatelessWidget {
  final Color? color;
 
   const CProgressIndicaterWidget({
    super.key,
  this.color,
   
  });

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Center(
                child: CircularProgressIndicator(
                  color:color?? cWhiteColor,
                  strokeWidth: 3
                )
              ),
              vGap(10),
              Text("Loading...",style: TextStyles.getSubTita13(textColor:color?? cWhiteColor ),)
      ],
    );
  }
}
