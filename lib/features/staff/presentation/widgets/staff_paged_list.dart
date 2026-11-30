import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/locale/l10n_context.dart';
import '../../../../core/design/window_size.dart';
import '../../../../core/widgets/loading/mk_spinner.dart';
import '../cubit/staff_list_cubit.dart';
import 'staff_page.dart';

/// A searched staff list read a page at a time: the search box, the rows,
/// then "Load more" while more follows.
class StaffPagedList<T> extends StatelessWidget {
  const StaffPagedList({
    super.key,
    required this.searchHint,
    required this.emptyText,
    required this.rowBuilder,
  });

  final String searchHint;
  final String emptyText;
  final Widget Function(BuildContext context, T row) rowBuilder;

  @override
  Widget build(BuildContext context) {
    final gutter = context.pageGutter;
    return BlocBuilder<StaffListCubit<T>, StaffListState<T>>(
      builder: (context, state) {
        final cubit = context.read<StaffListCubit<T>>();
        final rows = state.rows;
        return RefreshIndicator(
          onRefresh: cubit.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsetsDirectional.fromSTEB(gutter, 16, gutter, 32),
            children: [
              StaffSearchField(hint: searchHint, onSearch: cubit.load),
              const SizedBox(height: 12),
              if (rows == null && state.loading)
                const Padding(padding: EdgeInsets.all(48), child: Center(child: MkSpinner()))
              else if (rows == null)
                StaffNotice(text: state.error ?? '', onRetry: cubit.load)
              else if (rows.isEmpty)
                StaffNotice(text: emptyText)
              else ...[
                for (final row in rows) ...[rowBuilder(context, row), const SizedBox(height: 8)],
                if (state.loadingMore)
                  const Padding(padding: EdgeInsets.all(16), child: Center(child: MkSpinner()))
                else if (state.hasMore)
                  OutlinedButton(
                    key: const Key('staff_more'),
                    onPressed: cubit.more,
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                    child: Text(context.tr('staff_load_more')),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}
