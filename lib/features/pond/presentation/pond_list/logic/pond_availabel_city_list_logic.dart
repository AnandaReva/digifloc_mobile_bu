import 'package:digifloc_mobile_service/core/api/main/api_main_service.dart';
import 'package:digifloc_mobile_service/core/repository/main/pond_repository.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';

class PondAvailabelCityListLogic {
  final PondRepository repo;

  PondAvailabelCityListLogic({PondRepository? repository})
      : repo = repository ?? PondRepository(ApiMainService());



  /// Ambil daftar kota
  Future<List<Map<String, dynamic>>> getAvailableCityList({
    required int orgId,
    required int provinceId,
  }) async {
    try {
      final response = await repo.getAvailableCityList(
        organizationId: orgId,
        provinceId: provinceId,
      );
      final payload = response['payload'];

      if (payload?["status"] != "success") return [];
      return List<Map<String, dynamic>>.from(payload['city_list'] ?? []);
    } catch (e) {
      Logger.error("[PondAvailabelCityListLogic] - getAvailableCityList", e.toString());
      return [];
    }
  }
}
