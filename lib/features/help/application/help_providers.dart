import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../mock/mock_providers.dart';
import '../data/feedback_repository_impl.dart';
import '../data/mock_feedback_repository.dart';
import '../domain/help_content.dart';

final feedbackRepositoryProvider = Provider<FeedbackRepository>((ref) {
  return selectRepository<FeedbackRepository>(
    ref,
    mock: MockFeedbackRepository.new,
    real: () => FeedbackRepositoryImpl(ref.watch(apiClientProvider)),
  );
});
