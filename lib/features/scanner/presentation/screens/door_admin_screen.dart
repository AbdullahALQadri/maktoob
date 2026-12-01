import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../config/locale/app_localizations.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_spacing.dart';
import '../../../../injection_container.dart' as di;
import '../../domain/entities/door_entities.dart';
import '../../domain/repositories/door_admin_repository.dart';
import '../cubit/door_admin_cubit.dart';
import '../widgets/door_admin_message.dart';
import '../widgets/door_days_report.dart';
import '../widgets/door_texts.dart';
import '../../domain/entities/door_admin_entities.dart';

part 'door_admin_screen_gates_tab.dart';
part 'door_admin_screen_staff_tab.dart';

/// The host's doors (needs a connection): who came in through which gate,
/// the gates, door codes for staff phones, the phones, double admissions.
class DoorAdminScreen extends StatelessWidget {
  final DoorSession session;

  const DoorAdminScreen({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DoorAdminCubit(repository: di.sl<DoorAdminRepository>(), session: session)..load(),
      child: const _DoorAdminView(),
    );
  }
}

class _DoorAdminView extends StatelessWidget {
  const _DoorAdminView();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.translate('door_admin_title')),
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: t.translate('door_admin_report')),
              Tab(text: t.translate('door_admin_gates')),
              Tab(text: t.translate('door_admin_staff')),
            ],
          ),
        ),
        body: BlocConsumer<DoorAdminCubit, DoorAdminState>(
          listenWhen: (a, b) => b.created != null && a.created != b.created,
          listener: (context, s) => _showCreatedCode(context, s.created!),
          builder: (context, s) {
            if (s.summary == null) {
              if (s.loading) return const Center(child: CircularProgressIndicator());
              return DoorAdminMessage(
                icon: s.offline ? Icons.cloud_off_outlined : Icons.error_outline,
                text: s.offline ? t.translate('door_admin_offline') : (s.error ?? t.translate('door_reason_refused')),
                onRetry: () => context.read<DoorAdminCubit>().load(),
              );
            }
            return Column(
              children: [
                if (s.loading) const LinearProgressIndicator(minHeight: 2),
                if (s.offline || s.error != null)
                  Container(
                    width: double.infinity,
                    color: AppColors.amber50,
                    padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
                    child: Text(
                      s.offline ? t.translate('door_admin_offline') : s.error!,
                      style: const TextStyle(color: AppColors.amber700),
                    ),
                  ),
                const Expanded(child: TabBarView(children: [_ReportTab(), _GatesTab(), _StaffTab()])),
              ],
            );
          },
        ),
      ),
    );
  }

  static Future<void> _showCreatedCode(BuildContext context, DoorCodeCreated created) async {
    final t = AppLocalizations.of(context)!;
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t.translate('door_code_created_title')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(t.translate('door_code_created_desc'), style: TextStyle(color: context.textSecondary)),
            AppSpacing.verticalSpace16,
            // Dark on white in the night theme too: the staff phone scans it.
            QrImageView(data: created.code, size: 160, backgroundColor: AppColors.white),
            AppSpacing.verticalSpace8,
            SelectableText(
              created.code,
              key: const Key('door_code_plain'),
              textDirection: TextDirection.ltr,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: 2),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Clipboard.setData(ClipboardData(text: created.code)),
            child: Text(t.translate('door_code_copy')),
          ),
          TextButton(
            onPressed: () => SharePlus.instance.share(ShareParams(text: created.shareText.isNotEmpty ? created.shareText : created.code)),
            child: Text(t.translate('door_code_share')),
          ),
          TextButton(onPressed: () => Navigator.of(dialog).pop(), child: Text(t.translate('common_close'))),
        ],
      ),
    );
    if (context.mounted) context.read<DoorAdminCubit>().dismissCreated();
  }
}

class _ReportTab extends StatelessWidget {
  const _ReportTab();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final s = context.watch<DoorAdminCubit>().state.summary!;
    return RefreshIndicator(
      onRefresh: () => context.read<DoorAdminCubit>().load(),
      child: ListView(
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _Stat(label: t.translate('door_stat_invitations'), value: s.invitations),
              _Stat(label: t.translate('door_stat_checked_in'), value: s.checkedIn),
              _Stat(label: t.translate('door_stat_companions'), value: s.companions),
              _Stat(label: t.translate('door_stat_people'), value: s.people),
              if (s.flagged > 0) _Stat(label: t.translate('door_stat_flagged'), value: s.flagged, alert: true),
            ],
          ),
          DoorDaysReport(days: s.days),
          AppSpacing.verticalSpace24,
          Text(t.translate('door_report_by_gate'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          AppSpacing.verticalSpace8,
          for (final g in s.gates)
            _Row(
              title: g.gate!.name,
              subtitle: DoorTexts.audience(t, g.gate!.audience),
              trailing: t
                  .translate('door_report_gate_count')
                  .replaceAll('{guests}', '${g.guests}')
                  .replaceAll('{companions}', '${g.companions}'),
            ),
          if (s.noGate.guests > 0 || s.gates.isEmpty)
            _Row(
              title: t.translate('door_gate_none'),
              trailing: t
                  .translate('door_report_gate_count')
                  .replaceAll('{guests}', '${s.noGate.guests}')
                  .replaceAll('{companions}', '${s.noGate.companions}'),
            ),
        ],
      ),
    );
  }
}
