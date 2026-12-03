import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fedcaretex_ai/core/widgets/app_navbar.dart';
import 'package:fedcaretex_ai/core/widgets/ui_kit/ui_kit.dart';

void main() {
  testWidgets('Floating Obsidian Dock (4 tab) muat di layar sempit tanpa overflow',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    for (var i = 0; i < 4; i++) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            backgroundColor: AppColors.canvas,
            bottomNavigationBar: AppNavbar(currentIndex: i, onTap: (_) {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('UI Kit buttons & status badges render tanpa error',
      (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: PastelMeshScaffold(
          body: SafeArea(
            child: Column(
              children: [
                AppPrimaryButton(
                  label: 'Mulai Cek Kondisi',
                  onPressed: () => tapped = true,
                ),
                const SizedBox(height: 8),
                AppSecondaryButton(
                  label: 'Isi Data Contoh',
                  onPressed: () {},
                ),
                const SizedBox(height: 8),
                AppIridescentButton(
                  label: 'Isi dari Alat',
                  onPressed: () {},
                ),
                const SizedBox(height: 8),
                AppStatusBadge.risk('Sedang'),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Mulai Cek Kondisi'), findsOneWidget);
    expect(find.text('Risiko Sedang'), findsOneWidget);

    await tester.tap(find.text('Mulai Cek Kondisi'));
    await tester.pumpAndSettle();
    expect(tapped, isTrue);
  });
}
