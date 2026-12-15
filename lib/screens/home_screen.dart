import 'package:material_ui/material_ui.dart';

import '../data/job_repository.dart';
import '../models/job.dart';
import '../models/job_filter.dart';
import '../theme/app_theme.dart';
import '../widgets/app_header.dart';
import '../widgets/job_card.dart';
import '../widgets/job_search_bar.dart';
import 'job_detail_screen.dart';

/// Job list with search and "Load More" pagination.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.repository});

  static const pageSize = 12;

  final JobRepository repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Job>> _jobs = widget.repository.fetchJobs();
  JobFilter _filter = const JobFilter();
  int _visibleCount = HomeScreen.pageSize;

  void _search(JobFilter filter) {
    setState(() {
      _filter = filter;
      _visibleCount = HomeScreen.pageSize;
    });
  }

  void _retry() => setState(() => _jobs = widget.repository.fetchJobs());

  void _openJob(Job job) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => JobDetailScreen(jobId: job.id, repository: widget.repository),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = ScreenSize.of(context);

    return Scaffold(
      body: FutureBuilder<List<Job>>(
        future: _jobs,
        builder: (context, snapshot) {
          final slivers = <Widget>[
            // Header and search bar share one sliver so the bar, pulled up
            // over the header, is painted on top of it.
            SliverToBoxAdapter(
              child: Column(
                children: [
                  const AppHeader(),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: size.pagePadding),
                    child: Transform.translate(
                      offset: const Offset(0, -40),
                      child: JobSearchBar(initialFilter: _filter, onSearch: _search),
                    ),
                  ),
                ],
              ),
            ),
          ];

          if (snapshot.hasError) {
            slivers.add(
              SliverFillRemaining(
                hasScrollBody: false,
                child: _Message(
                  text: 'Could not load the jobs.',
                  action: TextButton(onPressed: _retry, child: const Text('Try again')),
                ),
              ),
            );
          } else if (!snapshot.hasData) {
            slivers.add(
              const SliverFillRemaining(hasScrollBody: false, child: Center(child: CircularProgressIndicator())),
            );
          } else {
            slivers.addAll(_buildResults(context, size, _filter.apply(snapshot.data!)));
          }

          return CustomScrollView(slivers: slivers);
        },
      ),
    );
  }

  List<Widget> _buildResults(BuildContext context, ScreenSize size, List<Job> jobs) {
    if (jobs.isEmpty) {
      return const [SliverFillRemaining(hasScrollBody: false, child: _Message(text: 'No jobs match your search.'))];
    }

    final visible = jobs.take(_visibleCount).toList(growable: false);
    return [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(size.pagePadding, 24, size.pagePadding, 0),
        sliver: SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: switch (size) {
              ScreenSize.mobile => 1,
              ScreenSize.tablet => 2,
              ScreenSize.desktop => 3,
            },
            mainAxisExtent: JobCard.height,
            mainAxisSpacing: size == ScreenSize.mobile ? 24 : 40,
            crossAxisSpacing: size == ScreenSize.desktop ? 30 : 11,
          ),
          itemCount: visible.length,
          itemBuilder: (context, i) => JobCard(job: visible[i], onTap: () => _openJob(visible[i])),
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: 56, bottom: 104),
          child: Center(
            child: jobs.length > _visibleCount
                ? FilledButton(
                    onPressed: () => setState(() => _visibleCount += HomeScreen.pageSize),
                    child: const Text('Load More'),
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ),
    ];
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(48),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(text, style: Theme.of(context).textTheme.bodyLarge, textAlign: TextAlign.center),
          ?action,
        ],
      ),
    );
  }
}
