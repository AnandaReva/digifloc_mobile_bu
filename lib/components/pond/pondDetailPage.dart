import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:digifloc_mobile_service/utils/requestHelper.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Tambahkan ini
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
        final logic = Provider.of<PondDetailPageLogic>(context, listen: false);
        final pondName = logic.pondData?['name'] ?? 'Detail Kolam';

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
              IconButton(
                icon: const Icon(Icons.more_vert),
                onPressed: () {
                  // TODO: Implement more options logic
                },
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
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
    final logic = Provider.of<PondDetailPageLogic>(context);
    final pond = logic.pondData;

    if (logic.isFetchingDetailPond) {
      return const Center(child: CircularProgressIndicator());
    }

    if (pond == null) {
      return const Center(child: Text("Data tidak tersedia"));
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _DigiFeedCard(pond: pond),
          const SizedBox(height: 16),
          _ScheduleCard(pond: pond),
          const SizedBox(height: 16),
          _SensorActivityCard(pond: pond),
          const SizedBox(height: 16),
          _CultivationCycleCard(pond: pond),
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
Widget _buildCard({required String title, String? subtitle, required Widget child}) {
  return Card(
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
    final feedData = pond['feed'];
    final currentWeight = feedData?['current_weight'];
    final status = feedData?['status'] ?? 'normal';
    final isWarning = status == 'warning';

    return _buildCard(
      title: 'DigiFeed',
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.feed_outlined,
                color: isWarning ? Colors.red : GlobalVar.primaryColor,
                size: 40,
              ),
              const SizedBox(width: 16),
              const Text('Estimasi Sisa Pakan', style: TextStyle(fontSize: 16)),
              const Spacer(),
              Text(
                '${currentWeight?.toString() ?? '-'} kg',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () { /* TODO: Implementasi Berikan Pakan */ },
            style: ElevatedButton.styleFrom(
              backgroundColor: GlobalVar.primaryColor,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Berikan Pakan Sekarang'),
          ),
        ],
      ),
    );
  }
}

// --- Schedule Card ---
class _ScheduleCard extends StatelessWidget {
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
                onChanged: (val) { /* TODO: Implementasi toggle jadwal */ },
                activeColor: GlobalVar.primaryColor,
              ),
            ],
          ),
          ElevatedButton(
            onPressed: () { /* TODO: Implementasi Tambah Jadwal */ },
            style: ElevatedButton.styleFrom(
              backgroundColor: GlobalVar.primaryColor,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
        const TableRow(children: [SizedBox(height: 8), SizedBox(), SizedBox(), SizedBox()]),
        ...schedules.map((schedule) {
          return TableRow(
            children: [
              Text(schedule['time'] ?? '-'),
              Text('${schedule['weight'] ?? 0} kg'),
              IconButton(onPressed: () {}, icon: const Icon(Icons.edit, size: 20)),
              IconButton(onPressed: () {}, icon: const Icon(Icons.delete, size: 20)),
            ],
          );
        }).toList(),
      ],
    );
  }
}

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
              Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              if (unit.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(unit, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
          onPressed: () { /* TODO: Implementasi Mulai Siklus */ },
          style: ElevatedButton.styleFrom(
            backgroundColor: GlobalVar.primaryColor,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
            onPressed: () { /* TODO: Implementasi Hentikan Siklus */ },
            style: ElevatedButton.styleFrom(
              backgroundColor: GlobalVar.primaryColor,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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

  const _CycleDateInfo({required this.label, required this.date, this.alignRight = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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

// =================================================================
// LOGIC LAYER (State Management)
// =================================================================
class PondDetailPageLogic extends ChangeNotifier {
  Map<String, dynamic>? pondData;
  bool isFetchingDetailPond = false;

  void _toPondListPage() {
    final router = GlobalVar.router;
    if (router != null) {
      router.go("/pond-list-page");
    }
  }

  void init(int pondId) async {
    await _getPondDetail(pondId);
  }

  Future<bool> _getPondDetail(int pondIdParam) async {
    if (pondIdParam <= 0) return false;

    isFetchingDetailPond = true;
    notifyListeners();

    try {
      final params = {"pond_id": pondIdParam};
      final response = await RequestHelper.mainProcess(
        processName: "get_pond_detail",
        params: params,
      );

      final errorCode = response['error_code'];
      final payload = response['payload'];

      if (payload == null || payload["status"] != "success" || errorCode != "000000") {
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

/*
// CONTOH API RESPONSE YANG DIHARAPKAN UNTUK UI BARU
process: get_pond_detail
params: { "pond_id" : 12 }

//response
payload: {
  "error_code": "000000",
  "error_message": "",
  "payload": {
    "status": "success",
    "pond_detail": {
      "id": 1234,
      "name": "Kolam Lele Timur",
      "status": 1,
      "feed": {
        "current_weight": 7.0,
        "status": "normal"
      },
      "schedule": {
        "is_active": true,
        "details": [
          {"id": 1, "time": "06:00", "weight": 3.0},
          {"id": 2, "time": "12:00", "weight": 3.0},
          {"id": 3, "time": "18:00", "weight": 0.0}
        ]
      },
      "data": {
        "temperature": 28.0,
        "ph": 7.2,
        "temperature_status": "normal",
        "ph_status": "normal"
      },
      "cycle": {
        "start_date": "2025-02-01T00:00:00Z",
        "now_date": "2025-03-29T00:00:00Z"
      }
    }
  }
}
*/
