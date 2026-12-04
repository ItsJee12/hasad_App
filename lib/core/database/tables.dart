import 'package:drift/drift.dart';

/// جدول الحلقات القرآنية
class Halaqat extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get description => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

/// جدول الطالبات المرتبطات بكل حلقة
class Students extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get halaqaId =>
      integer().references(Halaqat, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

/// جدول سجلات الحضور والحفظ اليومي
class AttendanceRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get halaqaId =>
      integer().references(Halaqat, #id, onDelete: KeyAction.cascade)();
  IntColumn get studentId =>
      integer().references(Students, #id, onDelete: KeyAction.cascade)();
  TextColumn get date => text().withLength(min: 10, max: 10)(); // YYYY-MM-DD
  BoolColumn get isPresent => boolean().withDefault(const Constant(true))();
  RealColumn get pagesMemorized => real().withDefault(const Constant(1.0))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column<Object>>>? get uniqueKeys => [
        {halaqaId, studentId, date},
      ];
}

/// جدول ملاحظات الجلسة اليومية
class SessionNotes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get halaqaId =>
      integer().references(Halaqat, #id, onDelete: KeyAction.cascade)();
  TextColumn get date => text().withLength(min: 10, max: 10)(); // YYYY-MM-DD
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column<Object>>>? get uniqueKeys => [
        {halaqaId, date},
      ];
}

/// جدول حفظ آخر ملخص ذكي مولّد لكل حلقة محلياً
class AiSummaries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get halaqaId =>
      integer().references(Halaqat, #id, onDelete: KeyAction.cascade)();
  TextColumn get summaryText => text()();
  TextColumn get alertsText => text()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column<Object>>>? get uniqueKeys => [
        {halaqaId},
      ];
}
