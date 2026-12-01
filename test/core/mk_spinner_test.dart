import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maktoob/core/widgets/loading/mk_spinner.dart';

void main() {
  testWidgets('a spinner in the middle of a page stays small', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Center(child: MkSpinner()))));
    expect(tester.getSize(find.byType(MkSpinner)), const Size(36, 36));
  });

  testWidgets('a parent can still size it', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Center(child: SizedBox(width: 18, height: 18, child: MkSpinner())),
    ));
    expect(tester.getSize(find.byType(MkSpinner)), const Size(18, 18));
  });
}
