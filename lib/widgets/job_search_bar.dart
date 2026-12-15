import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../models/job_filter.dart';
import '../theme/app_theme.dart';

/// Search bar of the home screen.
///
/// On tablet and desktop the title, location and "full time" filters sit in
/// one row. On mobile only the title field is shown; the other filters open
/// in a dialog from the filter icon.
class JobSearchBar extends StatefulWidget {
  const JobSearchBar({super.key, required this.onSearch, this.initialFilter = const JobFilter()});

  final ValueChanged<JobFilter> onSearch;
  final JobFilter initialFilter;

  @override
  State<JobSearchBar> createState() => _JobSearchBarState();
}

class _JobSearchBarState extends State<JobSearchBar> {
  late final _query = TextEditingController(text: widget.initialFilter.query);
  late final _location = TextEditingController(text: widget.initialFilter.location);
  late bool _fullTimeOnly = widget.initialFilter.fullTimeOnly;

  @override
  void dispose() {
    _query.dispose();
    _location.dispose();
    super.dispose();
  }

  void _search() {
    FocusScope.of(context).unfocus();
    widget.onSearch(JobFilter(query: _query.text, location: _location.text, fullTimeOnly: _fullTimeOnly));
  }

  @override
  Widget build(BuildContext context) {
    final size = ScreenSize.of(context);
    final colors = DevjobsColors.of(context);

    return Container(
      height: 80,
      decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(6)),
      clipBehavior: Clip.antiAlias,
      child: size == ScreenSize.mobile ? _buildMobile(context) : _buildWide(context, size),
    );
  }

  Widget _buildWide(BuildContext context, ScreenSize size) {
    final colors = DevjobsColors.of(context);
    final isTablet = size == ScreenSize.tablet;
    final divider = VerticalDivider(width: 1, thickness: 1, color: colors.divider);

    return Row(
      children: [
        Expanded(
          flex: 5,
          child: _SearchField(
            key: const Key('search-title'),
            controller: _query,
            hint: isTablet ? 'Filter by title…' : 'Filter by title, companies, expertise…',
            icon: 'assets/desktop/icon-search.svg',
            onSubmitted: _search,
          ),
        ),
        divider,
        Expanded(
          flex: 4,
          child: _SearchField(
            key: const Key('search-location'),
            controller: _location,
            hint: 'Filter by location…',
            icon: 'assets/desktop/icon-location.svg',
            onSubmitted: _search,
          ),
        ),
        divider,
        Expanded(
          flex: 4,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  // Use the short label whenever the long one would not fit.
                  child: LayoutBuilder(
                    builder: (context, constraints) => _FullTimeCheckbox(
                      value: _fullTimeOnly,
                      label: isTablet || constraints.maxWidth < 190 ? 'Full Time' : 'Full Time Only',
                      onChanged: (v) => setState(() => _fullTimeOnly = v),
                    ),
                  ),
                ),
                FilledButton(onPressed: _search, child: const Text('Search')),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobile(BuildContext context) {
    final colors = DevjobsColors.of(context);
    return Row(
      children: [
        Expanded(
          child: TextField(
            key: const Key('search-title'),
            controller: _query,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            decoration: const InputDecoration(
              hintText: 'Filter by title…',
              contentPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            ),
          ),
        ),
        IconButton(
          tooltip: 'More filters',
          onPressed: _openFilters,
          icon: SvgPicture.asset(
            'assets/mobile/icon-filter.svg',
            colorFilter: ColorFilter.mode(colors.body, BlendMode.srcIn),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 16, 16, 16),
          child: SizedBox.square(
            dimension: 48,
            child: FilledButton(
              onPressed: _search,
              style: FilledButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size.square(48)),
              child: Semantics(
                label: 'Search',
                child: SvgPicture.asset(
                  'assets/desktop/icon-search.svg',
                  width: 20,
                  colorFilter: const ColorFilter.mode(AppColors.white, BlendMode.srcIn),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openFilters() async {
    final apply = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final colors = DevjobsColors.of(context);
          return Dialog(
            backgroundColor: colors.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 72,
                  child: _SearchField(
                    key: const Key('search-location'),
                    controller: _location,
                    hint: 'Filter by location…',
                    icon: 'assets/desktop/icon-location.svg',
                    onSubmitted: () => Navigator.pop(context, true),
                  ),
                ),
                Divider(height: 1, color: colors.divider),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _FullTimeCheckbox(
                        value: _fullTimeOnly,
                        label: 'Full Time Only',
                        onChanged: (v) => setDialogState(() => _fullTimeOnly = v),
                      ),
                      const SizedBox(height: 24),
                      FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Search')),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
    if (!mounted) return;
    setState(() {}); // reflect a checkbox change made in the dialog
    if (apply ?? false) _search();
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({super.key, required this.controller, required this.hint, required this.icon, this.onSubmitted});

  final TextEditingController controller;
  final String hint;
  final String icon;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => onSubmitted?.call(),
        style: TextStyle(color: DevjobsColors.of(context).title),
        decoration: InputDecoration(
          hintText: hint,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 24, right: 16),
            child: SvgPicture.asset(
              icon,
              width: 24,
              height: 24,
              colorFilter: const ColorFilter.mode(AppColors.violet, BlendMode.srcIn),
            ),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 64),
        ),
      ),
    );
  }
}

class _FullTimeCheckbox extends StatelessWidget {
  const _FullTimeCheckbox({required this.value, required this.label, required this.onChanged});

  final bool value;
  final String label;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(4),
      child: Row(
        children: [
          Checkbox(key: const Key('full-time'), value: value, onChanged: (v) => onChanged(v ?? false)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontWeight: FontWeight.bold, color: DevjobsColors.of(context).title),
            ),
          ),
        ],
      ),
    );
  }
}
