import 'package:flutter/foundation.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../models/society_refs.dart';
import 'reference_data.dart';

class ReferenceDataRepositoryImpl implements ReferenceDataRepository {
  ReferenceDataRepositoryImpl(this._api);

  final ApiClient _api;

  /// Falls back to built-in defaults if the endpoint is unavailable, so forms
  /// keep working; the backend still validates every submitted value.
  @override
  Future<ReferenceData> getReferenceData() async {
    try {
      return ReferenceData.fromJson(await _api.getJson(ApiEndpoints.lookups));
    } on UnauthorizedException {
      rethrow;
    } on AppException catch (error) {
      debugPrint('Using default reference data: ${error.message}');
      return ReferenceData.defaults();
    }
  }

  @override
  Future<List<FlatRef>> getSocietyFlats() async {
    final list = await _api.getList(ApiEndpoints.societyFlats);
    return list.map(FlatRef.fromJson).toList();
  }
}
