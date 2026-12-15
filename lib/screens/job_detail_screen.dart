import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/job_repository.dart';
import '../models/job.dart';
import '../theme/app_theme.dart';
import '../widgets/app_header.dart';
import '../widgets/company_logo.dart';

/// Opens [address] in a new browser tab, or shows a snackbar if it fails.
Future<void> openWebsite(BuildContext context, String address) async {
  final messenger = ScaffoldMessenger.of(context);
  final ok = await launchUrl(webUri(address), mode: LaunchMode.externalApplication).catchError((_) => false);
  if (!ok) messenger.showSnackBar(SnackBar(content: Text('Could not open $address')));
}

/// Details of one job offer.
class JobDetailScreen extends StatefulWidget {
  const JobDetailScreen({super.key, required this.jobId, required this.repository});

  static const maxContentWidth = 730.0;

  final int jobId;
  final JobRepository repository;

  @override
  State<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends State<JobDetailScreen> {
  late final Future<Job?> _job = widget.repository.findById(widget.jobId);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Job?>(
        future: _job,
        builder: (context, snapshot) {
          final Widget body;
          if (snapshot.connectionState != ConnectionState.done) {
            body = const Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            );
          } else if (snapshot.data == null) {
            body = Padding(
              padding: const EdgeInsets.all(48),
              child: Text(
                snapshot.hasError ? 'Could not load this job.' : 'This job does not exist.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            );
          } else {
            body = _JobDetails(job: snapshot.data!);
          }
          return ListView(children: [const AppHeader(), body]);
        },
      ),
    );
  }
}

class _JobDetails extends StatelessWidget {
  const _JobDetails({required this.job});

  final Job job;

  @override
  Widget build(BuildContext context) {
    final size = ScreenSize.of(context);
    return Column(
      children: [
        _Constrained(
          child: Transform.translate(
            offset: const Offset(0, -40),
            child: Column(
              children: [
                _CompanyHeader(job: job),
                SizedBox(height: size == ScreenSize.mobile ? 24 : 32),
                _Description(job: job),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        _ApplyFooter(job: job),
      ],
    );
  }
}

/// Centres its child and limits it to [JobDetailScreen.maxContentWidth].
class _Constrained extends StatelessWidget {
  const _Constrained({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: ScreenSize.of(context) == ScreenSize.mobile ? 24 : 40),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: JobDetailScreen.maxContentWidth),
          child: child,
        ),
      ),
    );
  }
}

class _CompanyHeader extends StatelessWidget {
  const _CompanyHeader({required this.job});

  final Job job;

  @override
  Widget build(BuildContext context) {
    final colors = DevjobsColors.of(context);
    final text = Theme.of(context).textTheme;
    final siteButton = FilledButton(
      onPressed: () => openWebsite(context, job.website),
      style: FilledButton.styleFrom(
        backgroundColor: colors.secondaryButton,
        foregroundColor: colors.secondaryButtonText,
      ),
      child: const Text('Company Site'),
    );

    if (ScreenSize.of(context) == ScreenSize.mobile) {
      return Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 25),
            padding: const EdgeInsets.fromLTRB(24, 49, 24, 32),
            width: double.infinity,
            decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(6)),
            child: Column(
              children: [
                Text(job.company, style: text.titleLarge),
                const SizedBox(height: 8),
                Text(job.website, style: text.bodyMedium),
                const SizedBox(height: 24),
                siteButton,
              ],
            ),
          ),
          CompanyLogo(job: job, size: 50, radius: 15),
        ],
      );
    }

    return Container(
      height: 140,
      decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(6)),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          CompanyLogo(
            job: job,
            size: 140,
            borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(6)),
          ),
          const SizedBox(width: 40),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(job.company, style: text.titleLarge?.copyWith(fontSize: 24)),
                const SizedBox(height: 8),
                Text(job.website, style: text.bodyMedium),
              ],
            ),
          ),
          siteButton,
          const SizedBox(width: 40),
        ],
      ),
    );
  }
}

class _Description extends StatelessWidget {
  const _Description({required this.job});

  final Job job;

  @override
  Widget build(BuildContext context) {
    final colors = DevjobsColors.of(context);
    final text = Theme.of(context).textTheme;
    final isMobile = ScreenSize.of(context) == ScreenSize.mobile;

    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${job.postedAt}  •  ${job.contract.label}', style: text.bodyMedium),
        const SizedBox(height: 8),
        Text(job.position, style: text.titleLarge?.copyWith(fontSize: 28)),
        const SizedBox(height: 8),
        Text(
          job.location,
          style: const TextStyle(color: AppColors.violet, fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ],
    );
    final apply = FilledButton(onPressed: () => openWebsite(context, job.apply), child: const Text('Apply Now'));

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 24 : 48, vertical: isMobile ? 40 : 48),
      decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(6)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isMobile) ...[
            summary,
            const SizedBox(height: 50),
            apply,
          ] else
            Row(
              children: [
                Expanded(child: summary),
                const SizedBox(width: 24),
                apply,
              ],
            ),
          const SizedBox(height: 32),
          Text(job.description, style: text.bodyLarge),
          _Section(title: 'Requirements', section: job.requirements, numbered: false),
          _Section(title: 'What You Will Do', section: job.role, numbered: true),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.section, required this.numbered});

  final String title;
  final JobSection section;
  final bool numbered;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 40),
        Text(title, style: text.titleLarge),
        const SizedBox(height: 28),
        Text(section.content, style: text.bodyLarge),
        const SizedBox(height: 24),
        for (final (i, item) in section.items.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 36,
                  child: Text(
                    numbered ? '${i + 1}' : '•',
                    style: text.bodyLarge?.copyWith(color: AppColors.violet, fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(child: Text(item, style: text.bodyLarge)),
              ],
            ),
          ),
      ],
    );
  }
}

class _ApplyFooter extends StatelessWidget {
  const _ApplyFooter({required this.job});

  final Job job;

  @override
  Widget build(BuildContext context) {
    final colors = DevjobsColors.of(context);
    final text = Theme.of(context).textTheme;
    final isMobile = ScreenSize.of(context) == ScreenSize.mobile;
    final apply = FilledButton(onPressed: () => openWebsite(context, job.apply), child: const Text('Apply Now'));

    return Container(
      color: colors.surface,
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: _Constrained(
        child: isMobile
            ? SizedBox(width: double.infinity, child: apply)
            : Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(job.position, style: text.titleLarge),
                        const SizedBox(height: 8),
                        Text(job.company, style: text.bodyMedium),
                      ],
                    ),
                  ),
                  apply,
                ],
              ),
      ),
    );
  }
}
