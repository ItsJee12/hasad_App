import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../statistics/presentation/statistics_providers.dart';
import '../data/gemini_ai_service.dart';
import '../data/smart_summary_repository.dart';

class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.isUser,
  });

  final String text;
  final bool isUser;
}

final geminiAiServiceProvider = Provider<GeminiAiService>((ref) {
  return GeminiAiService();
});

final smartSummaryRepositoryProvider = Provider<SmartSummaryRepository>((ref) {
  return SmartSummaryRepository(
    db: ref.watch(appDatabaseProvider),
    statisticsRepository: ref.watch(statisticsRepositoryProvider),
    aiService: ref.watch(geminiAiServiceProvider),
  );
});

final savedAiSummaryProvider =
    StreamProvider.family<AiSummary?, int>((ref, halaqaId) {
  return ref.watch(smartSummaryRepositoryProvider).watchSavedSummary(halaqaId);
});

final summaryLoadingProvider = StateProvider<bool>((ref) => false);
final summaryErrorProvider = StateProvider<String?>((ref) => null);

final chatMessagesProvider =
    StateProvider.family<List<ChatMessage>, int>((ref, halaqaId) => const []);
final chatLoadingProvider = StateProvider<bool>((ref) => false);
