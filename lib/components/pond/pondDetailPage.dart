import 'package:digifloc_mobile_service/components/parts/appBar.dart';
import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:digifloc_mobile_service/utils/requestHelper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondDetailPage extends StatelessWidget {
  final int pondId;
  PondDetailPage({super.key, required this.pondId});


  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PondDetailPageLogic()..init(GlobalVar.currPondId),
      builder: (context, child) => Scaffold(
        appBar: AppBarUI(),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: PondDetailPageUI(), // Jangan pakai const
        ),
      ),
    );
  }
}

class PondDetailPageUI extends StatelessWidget {
  const PondDetailPageUI({super.key});

  @override
  Widget build(BuildContext context) {
    final _logic = Provider.of<PondDetailPageLogic>(context);
    final pond = _logic.pondData;

    if (_logic.isFetchingDetailPond) {
      return const Center(child: CircularProgressIndicator());
    }

    if (pond == null) {
      return const Center(child: Text("Data tidak tersedia"));
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tombol back
          IconButton(
            onPressed: _logic._toPondListPage,
            icon: const Icon(Icons.arrow_back),

            style: TextButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            ),
          ),
          const SizedBox(height: 16),

          Text("Nama Kolam: ${pond['name']}", style: titleStyle),
          Text("Status: ${pond['status']}"),
          const SizedBox(height: 8),
          Text("Provinsi: ${pond['province']}"),
          Text("Kota: ${pond['city']}"),
          Text("Alamat: ${pond['address']}"),
          const Divider(height: 24),

          Text("📊 Kondisi Lingkungan", style: sectionStyle),
          const SizedBox(height: 6),
          Row(
            children: const [
              Expanded(child: Text("Temperature: 29°C")),
              Expanded(child: Text("pH: 6.8")),
            ],
          ),
          const Divider(height: 24),

          Text("🐟 Pakan", style: sectionStyle),
          const SizedBox(height: 6),
          Text("Kapasitas: ${pond['feed']?['capacity'] ?? 0} kg"),
          Text("Berat saat ini: ${pond['feed']?['current_weight'] ?? 0} kg"),
          Text(
            "Telah dikeluarkan: ${pond['feed']?['dispense_weight'] ?? 0} kg",
          ),
          const Divider(height: 24),

          Text("🕒 Jadwal Pemberian Pakan", style: sectionStyle),
          const SizedBox(height: 6),
          Text("Jadwal: ${pond['schedule']?['schedule'] ?? 0} kali/hari"),
          Text(
            "Total berat pakan/hari: ${pond['schedule']?['scheduled_feed_weight'] ?? 0} kg",
          ),
        ],
      ),
    );
  }

  TextStyle get titleStyle =>
      const TextStyle(fontSize: 18, fontWeight: FontWeight.bold);
  TextStyle get sectionStyle =>
      const TextStyle(fontSize: 16, fontWeight: FontWeight.w600);
}

class PondDetailPageLogic extends ChangeNotifier {
  // ========================== STATE ========================
  Map<String, dynamic>? pondData;
  bool isFetchingDetailPond = false;

  // ========================== LOGIC =========================

  void _toPondListPage() {
    final router = GlobalVar.router;
    Logger.debug(
      "PondDetailPageLogic - _toPondListPage",
      "Navigating to PondListPage",
    );
    if (router != null) {
      router.go("/pond-list-page");
    } else {
      Logger.debug(
        "PondDetailPageLogic - _toPondListPage",
        "Router not initialized",
      );
    }
  }

  void init(int pondId) async {
    // Accept pondId as parameter
    Logger.debug(
      "PondDetailPageLogic - init",
      "Initialize with pondId: $pondId",
    );
    await _getPondDetail(pondId); // Use the passed pondId
  }

  // ========================= API ===========================

  Future<bool> _getPondDetail(int pondIdParam) async {
    if (pondIdParam <= 0) return false;

    isFetchingDetailPond = true;
    notifyListeners();

    try {
      final params = {"pond_id": pondIdParam};

      Logger.debug(
        "PondDetailPageLogic - _getPondDetail",
        "Fetching with params: $params",
      );

      final response = await RequestHelper.mainProcess(
        processName: "get_pond_detail",
        params: params,
      );

      final errorCode = response['error_code'];
      final payload = response['payload'];

      Logger.debug("PondDetailPageLogic - _getPondDetail", "payload: $payload");

      if (payload == null ||
          payload["status"] != "success" ||
          errorCode != "000000") {
        Logger.debug("_getPondDetail", "Error: ${response['error_message']}");
        return false;
      }

      pondData = Map<String, dynamic>.from(payload['pond_detail']);
      notifyListeners();

      return true;
    } catch (e) {
      Logger.debug("PondDetailPageLogic - _getPondDetail", "Exception: $e");
      return false;
    } finally {
      isFetchingDetailPond = false;
      notifyListeners();
    }
  }
}

/* process: get_pond_detail


}
params: {
		"pond_id" : 12,
}

//response
payload: {
  "error_code": "000000",
  "error_message": "",
  "payload": {
    "status": "success",
    "pond_detail": {
      "id": 1234,
      "name": "Kolam A",
      "status": 1,
      "province": "Jawa Barat",
      "city": "Bandung",
      "address": "Jl. Kolam No. 10",
      "last_timestamp": 1723049382,
      "data": {
        "ph": 6.8,
        "temperature": 29
      },
      "feed": {
        "id": 99,
        "capacity": 200.0,
        "current_weight": 120.0,
        "dispense_weight": 80.0
      },
      "schedule": {
        "schedule_id": 88,
        "schedule": 3,
        "scheduled_feed_weight": 90.0
      }
    }
  }
}


 */
