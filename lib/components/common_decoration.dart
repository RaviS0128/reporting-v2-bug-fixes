import 'package:flutter/material.dart';

import '../constants/cColors.dart';

class CommonDecoration{


  static var formDecoration=  InputDecoration(
    filled: true,
    fillColor: Colors.white,
  border: OutlineInputBorder(
  borderRadius: BorderRadius.circular(12),
  borderSide: BorderSide(width: 1, color: cRedColor),
  ),
  enabledBorder: OutlineInputBorder(
  borderSide: BorderSide(color: cTextfeildBdrColor, width: 1),
  borderRadius: BorderRadius.circular(12),
  ),
  focusedBorder: OutlineInputBorder(
  borderSide: BorderSide(color: cTextfeildBdrColor, width: 1),
  borderRadius: BorderRadius.circular(12),
  ),
  );

}
