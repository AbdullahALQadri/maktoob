import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maktoob/config/locale/app_localizations_setup.dart';
import 'package:maktoob/core/error/failures.dart';
import 'package:maktoob/features/institution/domain/entities/institution_entity.dart';
import 'package:maktoob/features/institution/domain/repositories/institution_repository.dart';
import 'package:maktoob/features/institution/presentation/cubit/institution_cubit.dart';
import 'package:maktoob/features/institution/presentation/screens/institution_credits_screen.dart';
import 'package:maktoob/features/institution/presentation/screens/institution_team_screen.dart';

/// A team with long names and a ledger with every kind of line.
class _Institutions implements InstitutionRepository {
  @override
  Future<Either<Failure, List<InstitutionMemberEntity>>> getMembers() async => const Right([
        InstitutionMemberEntity(
          id: 1,
          phone: '+970599123456',
          role: 'manager',
          name: 'عبد الرحمن محمد عبد الله أبو شمالة',
          status: 'active',
          acceptedAt: '2026-03-01',
        ),
        InstitutionMemberEntity(id: 2, phone: '+970599000111', role: 'staff', invitedAt: '2026-11-20'),
      ]);

  @override
  Future<Either<Failure, InstitutionCreditsEntity>> getCredits() async => Right(InstitutionCreditsEntity(
        balance: 12850,
        discountPercent: 12.5,
        transactions: [
          CreditTransactionEntity(id: 3, type: 'usage', amount: -150, balanceAfter: 12850, eventId: 9, createdAt: DateTime(2026, 11, 2)),
          CreditTransactionEntity(
            id: 2,
            type: 'adjustment',
            amount: -1000,
            balanceAfter: 13000,
            note: 'تصحيح: أُدخلت الدفعة مرتين عن طريق الخطأ في شهر أكتوبر',
            createdAt: DateTime(2026, 10, 20),
          ),
          CreditTransactionEntity(id: 1, type: 'topup', amount: 14000, balanceAfter: 14000, createdAt: DateTime(2026, 10, 1)),
        ],
      ));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _viewports = <(String, Size, double)>[
  ('small phone', Size(320, 568), 1.0),
  ('phone, very large text', Size(390, 844), 2.0),
  ('tablet', Size(768, 1024), 1.0),
  ('desktop', Size(1280, 800), 1.0),
];

void main() {
  for (final locale in const [Locale('ar'), Locale('en')]) {
    for (final (name, size, textScale) in _viewports) {
      for (final brightness in Brightness.values) {
        testWidgets('${locale.languageCode}, ${brightness.name}: $name', (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = textScale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          final repo = _Institutions();
          final team = InstitutionTeamCubit(repository: repo);
          final credits = InstitutionCreditsCubit(repository: repo);
          addTearDown(team.close);
          addTearDown(credits.close);
          await tester.runAsync(() async {
            await team.load();
            await credits.load();
          });

          Future<void> show(Widget page, String what) async {
            await tester.runAsync(() async {
              await tester.pumpWidget(MaterialApp(
                locale: locale,
                theme: ThemeData(brightness: brightness),
                supportedLocales: AppLocalizationsSetup.supportedLocales,
                localizationsDelegates: AppLocalizationsSetup.localizationsDelegates,
                home: page,
              ));
              await Future<void>.delayed(const Duration(milliseconds: 250));
            });
            await tester.pump();
            expect(tester.takeException(), isNull, reason: what);
          }

          await show(BlocProvider.value(value: team, child: const InstitutionTeamScreen()), 'team');
          expect(find.textContaining('أبو شمالة'), findsOneWidget);
          await tester.scrollUntilVisible(
            find.byKey(const Key('member_remove_2')),
            150,
            scrollable: find.byType(Scrollable).first,
          );
          expect(tester.takeException(), isNull, reason: 'team rows');

          // The invite sheet opens over the keyboard without overflowing.
          await tester.tap(find.byKey(const Key('institution_invite_member')));
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('invite_phone')), findsOneWidget);
          expect(tester.takeException(), isNull, reason: 'invite sheet');
          Navigator.of(tester.element(find.byKey(const Key('invite_phone')))).pop();
          await tester.pumpAndSettle();

          await show(BlocProvider.value(value: credits, child: const InstitutionCreditsScreen()), 'credits');
          expect(find.byKey(const Key('credits_balance')), findsOneWidget);
          // Down the whole ledger: every kind of line gets laid out.
          var noteSeen = false;
          for (var i = 0; i < 12; i++) {
            noteSeen = noteSeen || find.textContaining('أُدخلت الدفعة').evaluate().isNotEmpty;
            await tester.drag(find.byType(ListView), const Offset(0, -200), warnIfMissed: false);
            await tester.pump();
            expect(tester.takeException(), isNull, reason: 'ledger');
          }
          expect(noteSeen, isTrue, reason: 'the correction and its reason are listed');
        });
      }
    }
  }
}
