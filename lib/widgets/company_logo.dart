import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../models/job.dart';

/// Company logo on its brand-coloured background.
class CompanyLogo extends StatelessWidget {
  const CompanyLogo({super.key, required this.job, required this.size, this.radius = 0, this.borderRadius});

  final Job job;
  final double size;
  final double radius;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: job.logoBackground, borderRadius: borderRadius ?? BorderRadius.circular(radius)),
      child: SvgPicture.asset(
        job.logo,
        width: size * 0.8,
        fit: BoxFit.scaleDown,
        semanticsLabel: '${job.company} logo',
      ),
    );
  }
}
