import '../../../shared/models/paginated.dart';
import '../domain/visitor.dart';
import '../domain/visitor_repository.dart';
import 'visitor_dto.dart';
import 'visitor_remote_data_source.dart';

class VisitorRepositoryImpl implements VisitorRepository {
  VisitorRepositoryImpl(this._remote);

  final VisitorRemoteDataSource _remote;

  @override
  Future<Paginated<Visitor>> getVisitors(VisitorQuery query) async =>
      Paginated.fromSpringPage(await _remote.list(VisitorDto.queryToParams(query)), VisitorDto.fromJson);

  @override
  Future<Visitor> getVisitor(String id) async => VisitorDto.fromJson(await _remote.get(id));

  @override
  Future<Visitor> createRequest(NewVisitorRequest request) async =>
      VisitorDto.fromJson(await _remote.create(VisitorDto.requestToJson(request), photoPath: request.photoPath));

  @override
  Future<Visitor> invite(VisitorInvite invite) async => VisitorDto.fromJson(await _remote.invite(VisitorDto.inviteToJson(invite)));

  @override
  Future<Visitor> approve(String id) async => VisitorDto.fromJson(await _remote.approve(id));

  @override
  Future<Visitor> reject(String id, {String? reason}) async => VisitorDto.fromJson(await _remote.reject(id, reason));

  @override
  Future<Visitor> cancel(String id) async => VisitorDto.fromJson(await _remote.cancel(id));

  @override
  Future<Visitor> markEntry(String id) async => VisitorDto.fromJson(await _remote.entry(id));

  @override
  Future<Visitor> markExit(String id) async => VisitorDto.fromJson(await _remote.exit(id));

  @override
  Future<Visitor> verifyPassCode(String code) async => VisitorDto.fromJson(await _remote.verifyPass(code));
}
