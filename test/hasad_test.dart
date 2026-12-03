import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hasad/core/database/app_database.dart';
import 'package:hasad/core/theme/app_theme.dart';
import 'package:hasad/core/widgets/main_shell.dart';
import 'package:hasad/features/attendance/data/attendance_repository.dart';
import 'package:hasad/features/halaqa/data/halaqa_repository.dart';
import 'package:hasad/features/statistics/data/statistics_repository.dart';

void main() {
  group('Database & Statistics Tests', () {
    late AppDatabase db;
    late HalaqaRepository halaqaRepo;
    late AttendanceRepository attendanceRepo;
    late StatisticsRepository statsRepo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      halaqaRepo = HalaqaRepository(db);
      attendanceRepo = AttendanceRepository(db);
      statsRepo = StatisticsRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('creates halaqa with students and computes statistics', () async {
      final halaqaId = await halaqaRepo.createHalaqaWithStudents(
        name: 'حلقة الفجر',
        description: 'جزء عم',
        studentNames: ['سارة', 'نورة'],
      );

      final students = await halaqaRepo.watchActiveStudents(halaqaId).first;
      expect(students.length, 2);

      final sara = students[0];
      final noura = students[1];

      await attendanceRepo.upsertRecord(
        halaqaId: halaqaId,
        studentId: sara.id,
        date: '2026-12-01',
        isPresent: true,
        pagesMemorized: 1.5,
      );
      await attendanceRepo.upsertRecord(
        halaqaId: halaqaId,
        studentId: sara.id,
        date: '2026-12-02',
        isPresent: true,
        pagesMemorized: 1.0,
      );
      await attendanceRepo.upsertRecord(
        halaqaId: halaqaId,
        studentId: noura.id,
        date: '2026-12-01',
        isPresent: false,
        pagesMemorized: 0.0,
      );

      final stats = await statsRepo.getHalaqaStatistics(
        halaqaId: halaqaId,
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 2),
      );

      expect(stats[0].totalPages, 2.5);
      expect(stats[0].absenceDays, 0);
      expect(stats[1].totalPages, 0.0);
      expect(stats[1].absenceDays, 1);
    });
  });

  group('Responsive Widget Tests', () {
    testWidgets('MainShell renders without overflow on phone and tablet',
        (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await tester.binding.setSurfaceSize(const Size(375, 812));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const MainShell(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(MainShell), findsOneWidget);

      // Tablet landscape size
      await tester.binding.setSurfaceSize(const Size(1024, 768));
      await tester.pumpAndSettle();
      expect(find.byType(NavigationRail), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await db.close();
      await tester.pump(Duration.zero);
    });
  });
}
