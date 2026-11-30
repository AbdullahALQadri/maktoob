import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/design/window_size.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/widgets/loading/mk_spinner.dart';
import '../cubit/staff_load_cubit.dart';
import '../widgets/staff_page.dart';

/// The frame of a page staff only read (a client, an occasion): loading, a
/// problem with a retry, or the facts. Pull to refresh.
class StaffDetailScaffold<T> extends StatelessWidget {
  const StaffDetailScaffold({super.key, required this.title, required this.builder});

  final String title;
  final List<Widget> Function(BuildContext context, T item) builder;

  @override
  Widget build(BuildContext context) {
    final gutter = context.pageGutter;
    return BlocBuilder<StaffLoadCubit<T>, StaffLoadState<T>>(
      builder: (context, state) {
        final cubit = context.read<StaffLoadCubit<T>>();
        final item = state.value;
        return Scaffold(
          backgroundColor: context.scaffoldBg,
          appBar: AppBar(title: Text(title)),
          body: item == null
              ? (state.loading
                  ? const Center(child: MkSpinner())
                  : StaffNotice(text: state.error ?? '', onRetry: cubit.load))
              : RefreshIndicator(
                  onRefresh: cubit.load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsetsDirectional.fromSTEB(gutter, 16, gutter, 32),
                    children: builder(context, item),
                  ),
                ),
        );
      },
    );
  }
}

/// A heading between the groups of facts on a staff page.
class StaffSectionTitle extends StatelessWidget {
  const StaffSectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Text(text, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: context.textPrimary)),
    );
  }
}
