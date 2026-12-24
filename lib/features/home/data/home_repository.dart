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

  /// The signed-in user's own photo, if they have one.
  Future<String?> fetchMyPhotoUrl() async {
    final result = await _api.get<String?>(
      '/api/users/me',
      fromData: (d) => ((d as Map)['thumbUrl'] ?? d['photoUrl']) as String?,
    );
    return result.data;
  }

  /// The signed-in student's own record, as a one-item list so every screen can treat it like a
  /// guardian with a single child. Empty when the account has no student record.
  Future<ApiResult<List<GuardianStudent>>> fetchMyself() async {
    final result = await _api.get<List<GuardianStudent>>(
      '/api/sis/students/me',
      fromData: (d) => [GuardianStudent.fromSelf(d as Map)],
    );
    return result.statusCode == 404 ? ApiResult.success(const []) : result;
  }
}
