import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/core/responsive/responsive_center.dart';
import 'package:scan_project/core/widgets/app_brand_header.dart';
import 'package:scan_project/core/widgets/app_search_field.dart';
import 'package:scan_project/features/library/domain/repositories/library_repository.dart';
import 'package:scan_project/features/library/presentation/cubit/documents_cubit.dart';
import 'package:scan_project/features/library/presentation/cubit/documents_state.dart';
import 'package:scan_project/features/library/presentation/view/widgets/documents_list_view.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DocumentsCubit(
        context.read<LibraryRepository>(),
        initialPeriod: HistoryPeriod.today,
      ),
      child: const _HistoryView(),
    );
  }
}

class _HistoryView extends StatelessWidget {
  const _HistoryView();

  @override
  Widget build(BuildContext context) {
    // بيخلي الشاشة تتحدث لما اللغة تتغير
    // ignore: unnecessary_statements
    context.locale;

    final theme = Theme.of(context);

    return ColoredBox(
      color: theme.colorScheme.surface,
      child: SafeArea(
        bottom: false,
        child: ResponsiveCenter(
          maxWidth: 720,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              const AppBrandHeader(),
              const SizedBox(height: 16),
              Text(
                LocaleKeys.historyTitle.tr(),
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              AppSearchField(
                hint: LocaleKeys.historySearchHint.tr(),
                onChanged: (value) =>
                    context.read<DocumentsCubit>().setQuery(value),
              ),
              const SizedBox(height: 12),
              const _PeriodChips(),
              const SizedBox(height: 12),
              const Expanded(child: DocumentsListView()),
            ],
          ),
        ),
      ),
    );
  }
}

class _PeriodChips extends StatelessWidget {
  const _PeriodChips();

  Future<void> _onTap(
      BuildContext context,
      HistoryPeriod tapped,
      HistoryPeriod current,
      ) async {
    final cubit = context.read<DocumentsCubit>();

    if (tapped == HistoryPeriod.custom) {
      final now = DateTime.now();
      final range = await showDateRangePicker(
        context: context,
        firstDate: DateTime(2020),
        lastDate: DateTime(now.year, now.month, now.day),
      );
      if (range != null) cubit.setCustomRange(range.start, range.end);
      return;
    }

    // الضغط على الفلتر المختار تاني بيلغيه (يعرض كل المستندات)
    cubit.setPeriod(tapped == current ? HistoryPeriod.all : tapped);
  }

  @override
  Widget build(BuildContext context) {
    // الفلاتر const وفيها BlocBuilder بـ buildWhen على الفترة بس، فمن غير السطر ده
    // مفيش حاجة بتبنيها من جديد لما اللغة تتغير.
    // ignore: unnecessary_statements
    context.locale;

    final items = <(HistoryPeriod, String)>[
      (HistoryPeriod.today, LocaleKeys.periodToday),
      (HistoryPeriod.week, LocaleKeys.periodWeek),
      (HistoryPeriod.month, LocaleKeys.periodMonth),
   ];

    return BlocBuilder<DocumentsCubit, DocumentsState>(
      buildWhen: (prev, curr) => prev.period != curr.period,
      builder: (context, state) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final item in items)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: _PeriodChip(
                    label: item.$2.tr(),
                    selected: state.period == item.$1,
                    onTap: () => _onTap(context, item.$1, state.period),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _PeriodChip extends StatelessWidget {
  const _PeriodChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: selected ? scheme.primary : scheme.surface,
      shape: StadiumBorder(
        side: selected
            ? BorderSide.none
            : BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? scheme.onPrimary : scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}