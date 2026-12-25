import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A measure taken from the approved designs, through ScreenUtil. It shrinks
/// on screens smaller than the design size and never grows beyond the drawn
/// size, so large phones show the layout as it was approved.
extension DesignUnit on num {
  double get dp => this * math.min(1.0, ScreenUtil().scaleText);
}
