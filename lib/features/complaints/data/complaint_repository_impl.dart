import '../../../core/utils/json_reader.dart';
import '../../../shared/models/paginated.dart';
import '../domain/complaint.dart';
import 'complaint_dto.dart';
import 'complaint_remote_data_source.dart';

class ComplaintRepositoryImpl implements ComplaintRepository {
  ComplaintRepositoryImpl(this._remote);

  final ComplaintRemoteDataSource _remote;

  @override
  Future<Paginated<Complaint>> getComplaints({ComplaintStatus? status, int page = 0, int size = 20}) async {
    final json = await _remote.list({
      'status': status == null ? null : enumToWire(status),
      'page': page,
      'size': size,
    });
    return Paginated.fromSpringPage(json, ComplaintDto.fromJson);
  }

  @override
  Future<Complaint> getComplaint(String id) async => ComplaintDto.fromJson(await _remote.get(id));

  @override
  Future<Complaint> create(NewComplaint complaint) async =>
      ComplaintDto.fromJson(await _remote.create(ComplaintDto.toJson(complaint), imagePath: complaint.imagePath));
}
