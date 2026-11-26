import '../../../core/errors/app_exception.dart';
import '../../../mock/mock_backend.dart';
import '../domain/help_content.dart';

/// DEVELOPMENT ONLY.
class MockFeedbackRepository implements FeedbackRepository {
  MockFeedbackRepository(this._backend);

  final MockBackend _backend;

  @override
  Future<void> send(String message) async {
    await _backend.simulateLatency();
    final user = _backend.requireUser();
    final text = message.trim();
    if (text.length < feedbackMinLength || text.length > feedbackMaxLength) {
      throw const ValidationException(
        'Please check the highlighted fields.',
        {'message': 'Write between $feedbackMinLength and $feedbackMaxLength characters'},
      );
    }
    _backend.feedback.add((userId: user.id, message: text, at: _backend.now));
  }
}
