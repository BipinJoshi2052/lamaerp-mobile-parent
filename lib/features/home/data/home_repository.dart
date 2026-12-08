import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import 'guardian_student.dart';

class HomeRepository {
  final ApiClient _api;
  HomeRepository(this._api);

  Future<ApiResult<List<GuardianStudent>>> fetchMyChildren() => _api.get<List<GuardianStudent>>(
        '/api/sis/guardians/me/students',
        fromData: (d) => (d as List).map((e) => GuardianStudent.fromJson(e as Map)).toList(),
      );
}
