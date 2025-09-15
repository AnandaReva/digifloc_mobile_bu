import 'package:digifloc_mobile_service/core/repository/main/pond_repository.dart';
import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';

class PondAvailableProvinceLogic {
  final PondRepository repo;

  PondAvailableProvinceLogic({PondRepository? repository})
      : repo = repository ?? PondRepository(ApiMainService());

  /// Ambil daftar provinsi
  Future<List<Map<String, dynamic>>> getAvailableProvinceList(int orgId) async {
    try {
      final response = await repo.getAvailableProvinceList(orgId);
      final payload = response['payload'];

      if (payload?["status"] != "success") return [];
      return List<Map<String, dynamic>>.from(payload['province_list'] ?? []);
    } catch (e) {
      Logger.error("[PondAvailableProvinceLogic] - getAvailableProvinceList", e.toString());
      return [];
    }
  }

}
