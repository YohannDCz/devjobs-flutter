import 'package:material_ui/material_ui.dart';

import '../models/job.dart';
import '../theme/app_theme.dart';
import 'company_logo.dart';

/// Card shown in the job list. Its logo overlaps the top edge.
class JobCard extends StatelessWidget {
  const JobCard({super.key, required this.job, this.onTap});

  static const height = 270.0; // fits a two-line position title
  static const _logoSize = 50.0;

  final Job job;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = DevjobsColors.of(context);
    final text = Theme.of(context).textTheme;

    return SizedBox(
      height: height,
      child: Stack(
        children: [
          Positioned.fill(
            top: _logoSize / 2,
            child: Material(
              color: colors.surface,
              borderRadius: BorderRadius.circular(6),
              child: InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(32, 45, 32, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${job.postedAt}  •  ${job.contract.label}', style: text.bodyMedium),
                      const SizedBox(height: 12),
                      // Up to two lines; the location below absorbs the free space.
                      Text(job.position, style: text.titleLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 12),
                      Text(job.company, style: text.bodyMedium),
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomLeft,
                          child: Text(
                            job.location,
                            style: const TextStyle(color: AppColors.violet, fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 32,
            top: 0,
            child: CompanyLogo(job: job, size: _logoSize, radius: 15),
          ),
        ],
      ),
    );
  }
}
