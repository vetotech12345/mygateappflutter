import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/json_reader.dart';
import '../../../mock/mock_backend.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/models/timeline_event.dart';
import '../domain/complaint.dart';

/// DEVELOPMENT ONLY.
class MockComplaintRepository implements ComplaintRepository {
  MockComplaintRepository(this._backend);

  final MockBackend _backend;

  @override
  Future<Paginated<Complaint>> getComplaints({ComplaintStatus? status, int page = 0, int size = 20}) async {
    await _backend.simulateLatency();
    final flats = _backend.requireResident().resident!.flats;
    final results = _backend.complaints
        .where((c) => flats.contains(c.flat) && (status == null || c.status == status))
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return Paginated.slice(results, page: page, pageSize: size);
  }

  @override
  Future<Complaint> getComplaint(String id) async {
    await _backend.simulateLatency();
    final flats = _backend.requireResident().resident!.flats;
    final complaint = _backend.complaintById(id);
    if (!flats.contains(complaint.flat)) throw const ForbiddenException('This complaint belongs to another flat.');
    return complaint;
  }

  @override
  Future<Complaint> create(NewComplaint complaint) async {
    await _backend.simulateLatency();
    final resident = _backend.requireResident();
    final flat = _backend.flatById(complaint.flatId);
    if (!resident.resident!.flats.contains(flat)) {
      throw const ForbiddenException('You can only raise complaints for your own flat.');
    }
    final title = complaint.title.trim();
    final description = complaint.description.trim();
    final fieldErrors = <String, String>{
      if (title.length < 5) 'title': 'Title must be at least 5 characters',
      if (description.length < 10) 'description': 'Describe the issue in at least 10 characters',
      if (description.length > AppConstants.complaintDescriptionMaxLength) 'description': 'Description is too long',
    };
    if (fieldErrors.isNotEmpty) throw ValidationException('Please check the highlighted fields.', fieldErrors);

    final now = _backend.now;
    final sequence = 1043 + _backend.complaints.length;
    final created = Complaint(
      id: _backend.nextId('cmp'),
      ticketNumber: 'CMP-$sequence',
      categoryCode: complaint.categoryCode,
      title: title,
      description: description,
      createdAt: now,
      updatedAt: now,
      status: ComplaintStatus.open,
      flat: flat,
      attachments: [?complaint.imagePath],
      history: [
        TimelineEvent(title: 'Complaint raised', at: now, actor: resident.displayName, status: enumToWire(ComplaintStatus.open)),
      ],
    );
    _backend.complaints.insert(0, created);
    return created;
  }
}
