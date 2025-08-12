import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:digifloc_mobile_service/utils/requestHelper.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:digifloc_mobile_service/components/parts/feedScheduleList.dart';
import 'package:provider/provider.dart';

// =================================================================
// WIDGET UTAMA (Entry Point)
// =================================================================
class PondDetailPage extends StatelessWidget {
  final int pondId;
  PondDetailPage({super.key, required this.pondId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PondDetailPageLogic()..init(pondId),
      builder: (context, child) {
        final logic = Provider.of<PondDetailPageLogic>(context);

        if (logic.isInitLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final pondName = logic.pondDetailData?['name'] ?? "-";

        return Scaffold(
          appBar: AppBar(
            backgroundColor: GlobalVar.primaryColor,
            foregroundColor: Colors.white,
            title: Text(pondName),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => logic._toPondListPage(),
            ),
            actions: [
              IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
            ],
          ),
          body: const Padding(
            padding: EdgeInsets.all(16),
            child: PondDetailPageUI(),
          ),
          backgroundColor: Colors.grey[200],
        );
      },
    );
  }
}

// =================================================================
// UI LAYER (Tampilan)
// =================================================================
class PondDetailPageUI extends StatelessWidget {
  const PondDetailPageUI({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Provider.of<PondDetailPageLogic>(context, listen: true);

    if (logic.isInitLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (logic.pondDetailData == null) {
      return const Center(child: Text("Data tidak tersedia"));
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _DigiFeedCard(pond: logic.pondDetailData!),
          const SizedBox(height: 16),
          ScheduleListUI(),
          const SizedBox(height: 16),
          _SensorActivityCard(pond: logic.pondDetailData!),
          const SizedBox(height: 16),
          _CultivationCycleCard(pond: logic.pondDetailData!),
          const SizedBox(height: 16),
          _FeedSettingsCard(),
        ],
      ),
    );
  }
}

// =================================================================
// UI WIDGETS (Komponen Kartu)
// =================================================================

// --- Card Helper ---
Widget _buildCard({
  required String title,
  String? subtitle,
  required Widget child,
}) {
  return Card(
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle, style: TextStyle(color: Colors.grey[600])),
          ],
          const SizedBox(height: 16),
          child,
        ],
      ),
    ),
  );
}

// --- DigiFeed Card ---
class _DigiFeedCard extends StatelessWidget {
  final Map<String, dynamic> pond;
  const _DigiFeedCard({required this.pond});

  @override
  Widget build(BuildContext context) {
    final logic = Provider.of<PondDetailPageLogic>(context);

    // Kalau masih init loading, tampilkan spinner
    if (logic.isInitLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Kalau data feed belum ada juga, tampilkan placeholder
    if (logic.feedDetailData == null) {
      return _buildCard(
        title: 'DigiFeed',
        child: const Center(child: Text('Data feed belum tersedia')),
      );
    }

    final currentFeedWeight =
        logic.feedDetailData!['current_feed_weight'] ?? '-';
    final feedCapacity = logic.feedDetailData!['feed_capacity'] ?? '-';
    final feedDispenseWeight =
        logic.feedDetailData!['feed_dispense_weight'] ?? '-';
    final status = logic.feedDetailData!['status'] ?? '1';
    final isWarning = status == 'warning';

    return _buildCard(
      title: 'DigiFeed',
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.feed_outlined,
                color: isWarning ? Colors.red : GlobalVar.primaryColor,
                size: 36,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Estimasi Sisa Pakan
                    Text(
                      'Estimasi Sisa Pakan',
                      style: const TextStyle(fontSize: 14),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '$currentFeedWeight kg',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Kapasitas Pakan
                    Text(
                      'Kapasitas Pakan',
                      style: const TextStyle(fontSize: 14),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '$feedCapacity kg',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              /* TODO: Implementasi Berikan Pakan */
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: GlobalVar.primaryColor,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Berikan Pakan Sekarang'),
          ),
        ],
      ),
    );
  }
}

// --- Schedule Card ---
/* class _ScheduleCard extends StatelessWidget {
  final Map<String, dynamic> pond;
  const _ScheduleCard({required this.pond});

  @override
  Widget build(BuildContext context) {
    final scheduleData = pond['schedule'];
    final bool isActive = scheduleData?['is_active'] ?? false;
    final List scheduleDetails = scheduleData?['details'] ?? [];

    return _buildCard(
      title: 'Jadwal Pakan',
      subtitle: 'Pemberian pakan otomatis',
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Switch(
                value: isActive,
                onChanged: (val) {
                  /* TODO: Implementasi toggle jadwal */
                },
                activeColor: GlobalVar.primaryColor,
              ),
            ],
          ),
          ElevatedButton(
            onPressed: () {
              /* TODO: Implementasi Tambah Jadwal */
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: GlobalVar.primaryColor,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Tambah Jadwal Pakan'),
          ),
          const SizedBox(height: 16),
          _buildScheduleTable(scheduleDetails),
        ],
      ),
    );
  }

  Widget _buildScheduleTable(List schedules) {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(2),
        1: FlexColumnWidth(2),
        2: FlexColumnWidth(1),
        3: FlexColumnWidth(1),
      },
      children: [
        const TableRow(
          children: [
            Text('Waktu', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('Jumlah', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('Edit', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('Hapus', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        // Spacer row
        const TableRow(
          children: [SizedBox(height: 8), SizedBox(), SizedBox(), SizedBox()],
        ),
        ...schedules.map((schedule) {
          return TableRow(
            children: [
              Text(schedule['time'] ?? '-'),
              Text('${schedule['weight'] ?? 0} kg'),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.edit, size: 20),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.delete, size: 20),
              ),
            ],
          );
        }).toList(),
      ],
    );
  }
} */

// --- Sensor Activity Card ---
class _SensorActivityCard extends StatelessWidget {
  final Map<String, dynamic> pond;
  const _SensorActivityCard({required this.pond});

  @override
  Widget build(BuildContext context) {
    final sensorData = pond['data'];
    final temp = sensorData?['temperature'];
    final ph = sensorData?['ph'];
    final phStatus = sensorData?['ph_status'] ?? 'normal';
    final isPhWarning = phStatus == 'warning';

    return _buildCard(
      title: 'Aktivitas Sensor',
      child: Row(
        children: [
          Expanded(
            child: _SensorInfo(
              icon: Icons.thermostat,
              label: 'Suhu Kolam',
              value: temp != null ? temp.toString() : '-',
              unit: '°C',
              isWarning: false, // Suhu tidak punya status warning di desain
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _SensorInfo(
              icon: Icons.water_drop,
              label: 'pH Kolam',
              value: ph != null ? ph.toString() : '-',
              unit: '',
              isWarning: isPhWarning,
            ),
          ),
        ],
      ),
    );
  }
}

class _SensorInfo extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final bool isWarning;

  const _SensorInfo({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.isWarning,
  });

  @override
  Widget build(BuildContext context) {
    final color = isWarning ? Colors.red : GlobalVar.primaryColor;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(color: Colors.grey[600])),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (unit.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    unit,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// --- Cultivation Cycle Card ---
class _CultivationCycleCard extends StatelessWidget {
  final Map<String, dynamic> pond;
  const _CultivationCycleCard({required this.pond});

  @override
  Widget build(BuildContext context) {
    final cycleData = pond['cycle'];
    final startDateStr = cycleData?['start_date'];

    if (startDateStr == null) {
      return _buildCard(
        title: 'Siklus Budidaya',
        subtitle: 'Siklus belum dibuat',
        child: ElevatedButton(
          onPressed: () {
            /* TODO: Implementasi Mulai Siklus */
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: GlobalVar.primaryColor,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text('Mulai Siklus'),
        ),
      );
    }

    final startDate = DateTime.parse(startDateStr);
    final endDate = DateTime.parse(cycleData['estimated_end_date']);
    final dayCount = DateTime.now().difference(startDate).inDays + 1;
    final dateFormat = DateFormat('d MMMM yyyy', 'id_ID');

    return _buildCard(
      title: 'Siklus Budidaya',
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _CycleDateInfo(
                label: 'Hari Ke $dayCount',
                date: dateFormat.format(startDate),
              ),
              const Icon(Icons.arrow_forward, color: GlobalVar.primaryColor),
              _CycleDateInfo(
                label: 'Hari Ke ${endDate.difference(startDate).inDays + 1}',
                date: dateFormat.format(endDate),
                alignRight: true,
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              /* TODO: Implementasi Hentikan Siklus */
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: GlobalVar.primaryColor,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Hentikan Siklus'),
          ),
        ],
      ),
    );
  }
}

class _CycleDateInfo extends StatelessWidget {
  final String label;
  final String date;
  final bool alignRight;

  const _CycleDateInfo({
    required this.label,
    required this.date,
    this.alignRight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignRight
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Text(date, style: TextStyle(color: Colors.grey[600])),
      ],
    );
  }
}

// --- Feed Settings Card ---
class _FeedSettingsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _buildCard(
      title: 'Pengaturan Pakan',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSettingsButton('Kalibrasi Berat Pakan', () {}),
          const SizedBox(height: 8),
          _buildSettingsButton('Ganti Berat Pakan Baru', () {}),
          const SizedBox(height: 8),
          _buildSettingsButton('Tambah Berat Pakan Baru', () {}),
        ],
      ),
    );
  }

  Widget _buildSettingsButton(String text, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: GlobalVar.primaryColor,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(text),
    );
  }
}

/* LOGGGGGGGG NYA JANGAN DIHAPUSS!!!!!!!!!
 */

// =================================================================
// LOGIC LAYER (State Management)
// =================================================================

class PondDetailPageLogic extends ChangeNotifier {
  Map<String, dynamic>? pondDetailData;
  Map<String, dynamic>? feedDetailData;

  bool isInitLoading = false;

  void _toPondListPage() {
    final router = GlobalVar.router;
    if (router != null) {
      router.go("/pond-list-page");
    }
  }

  void init(int pondId) async {
    if (pondId <= 0) return;

    isInitLoading = true;
    notifyListeners();

    await Future.wait([_getPondDetail(pondId), _getFeedDetail(pondId)]);

    isInitLoading = false;
    notifyListeners();
  }

  Future<void> _getPondDetail(int pondIdParam) async {
    try {
      final params = {"pond_id": pondIdParam};
      final response = await RequestHelper.mainProcess(
        processName: "get_pond_detail",
        params: params,
      );

      final errorCode = response['error_code'];
      final payload = response['payload'];

      if (payload != null &&
          payload["status"] == "success" &&
          errorCode == "000000") {
        pondDetailData = Map<String, dynamic>.from(payload['pond_detail']);
        Logger.debug("_getPondDetail - pondDetailData: ", pondDetailData);
      } else {
        Logger.debug("_getPondDetail", "Error: ${response['error_message']}");
      }
    } catch (e) {
      Logger.debug("_getPondDetail", "Exception: $e");
    }
  }

  Future<void> _getFeedDetail(int pondIdParam) async {
    try {
      final params = {"pond_id": pondIdParam};
      final response = await RequestHelper.mainProcess(
        processName: "get_feed_detail",
        params: params,
      );

      final errorCode = response['error_code'];
      final payload = response['payload'];

      if (payload != null &&
          payload["status"] == "success" &&
          errorCode == "000000") {
        feedDetailData = Map<String, dynamic>.from(payload['feed_detail']);
        Logger.debug("_getFeedDetail - feedDetailData: ", feedDetailData);
      } else {
        Logger.debug("_getFeedDetail", "Error: ${response['error_message']}");
      }
    } catch (e) {
      Logger.debug("_getFeedDetail", "Exception: $e");
    }
  }
}

/*
// CONTOH API RESPONSE YANG DIHARAPKAN UNTUK UI BARU
process: get_pond_detail
params: { "pond_id" : 12 }

//response
 "payload": {
    "status": "success",
    "pond_detail": {
      "id": 123,
      "name": "Kolam Lele Pak Budi",
      "status": 1,
      "address": "Jl. Ikan Hias No. 7",
      "last_timestamp": 1723260000,
      "data": "{\"type\": \"lele\", \"volume\": 5000}",
      "province": "Jawa Barat",
      "city": "Bandung",
      "feed_id": 45,
      "feed_capacity": 200.5,
      "feed_current_weight": 150.3,
      "feed_dispense_weight": 5.0,
      "schedule_id": 78,
      "schedule_count": 3,
      "scheduled_feed_weight": 15.0
    }
  }
*/
