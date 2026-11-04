import '../../../shared/models/paginated.dart';
import '../domain/domestic_staff.dart';
import 'domestic_help_remote_data_source.dart';
import 'domestic_staff_dto.dart';

class DomesticHelpRepositoryImpl implements DomesticHelpRepository {
  DomesticHelpRepositoryImpl(this._remote);

  final DomesticHelpRemoteDataSource _remote;

  @override
  Future<Paginated<DomesticStaff>> getStaff(StaffQuery query) async =>
      Paginated.fromSpringPage(await _remote.list(DomesticStaffDto.queryToParams(query)), DomesticStaffDto.fromJson);

  @override
  Future<DomesticStaff> getStaffMember(String id) async => DomesticStaffDto.fromJson(await _remote.get(id));

  @override
  Future<Paginated<AttendanceRecord>> getAttendance({String? staffId, DateTime? from, int page = 0, int size = 20}) async {
    final json = await _remote.attendance({
      'staffId': staffId,
      'from': from?.toUtc().toIso8601String(),
      'page': page,
      'size': size,
    });
    return Paginated.fromSpringPage(json, DomesticStaffDto.attendanceFromJson);
  }

  @override
  Future<DomesticStaff> checkIn(String staffId) async => DomesticStaffDto.fromJson(await _remote.checkIn(staffId));

  @override
  Future<DomesticStaff> checkOut(String staffId) async => DomesticStaffDto.fromJson(await _remote.checkOut(staffId));
}
