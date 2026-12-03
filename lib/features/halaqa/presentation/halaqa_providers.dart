import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../data/halaqa_repository.dart';

final halaqaRepositoryProvider = Provider<HalaqaRepository>((ref) {
  return HalaqaRepository(ref.watch(appDatabaseProvider));
});

final halaqatStreamProvider = StreamProvider<List<HalaqatData>>((ref) {
  return ref.watch(halaqaRepositoryProvider).watchAllHalaqat();
});

/// معرف الحلقة المختارة حالياً. إذا كان null يتم اختيار أول حلقة متاحة تلقائياً.
final selectedHalaqaIdProvider = StateProvider<int?>((ref) => null);

final selectedHalaqaProvider = Provider<HalaqatData?>((ref) {
  final halaqat = ref.watch(halaqatStreamProvider).valueOrNull ?? [];
  if (halaqat.isEmpty) return null;

  final selectedId = ref.watch(selectedHalaqaIdProvider);
  if (selectedId == null) return halaqat.first;

  for (final h in halaqat) {
    if (h.id == selectedId) return h;
  }
  return halaqat.first;
});

final activeStudentsProvider =
    StreamProvider.family<List<Student>, int>((ref, halaqaId) {
  return ref.watch(halaqaRepositoryProvider).watchActiveStudents(halaqaId);
});
