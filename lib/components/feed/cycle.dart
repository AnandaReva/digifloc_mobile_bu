import 'package:flutter/material.dart';
import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';

class CycleUI extends StatefulWidget {
  const CycleUI({super.key});

  @override
  State<CycleUI> createState() => _CycleUIState();
}

class _CycleUIState extends State<CycleUI> {
  late final CycleLogic logic;

  @override
  void initState() {
    super.initState();
    logic = CycleLogic();
    logic.fetchCycleData();
  }

  @override
  void dispose() {
    logic.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: logic,
      builder: (context, _) {
        if (logic.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: GlobalVar.primaryColor),
          );
        }

        return Card(
          color: GlobalVar.backgroundColor,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Siklus Budidaya',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),

                if (!logic.isCycleStarted) ...[
                  Text(
                    'Siklus budidaya belum dimulai',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: logic.startCycle,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: GlobalVar.primaryColor,
                      foregroundColor: GlobalVar.backgroundColor,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: const Text('Mulai Siklus'),
                  ),
                ] else ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      /// Info tanggal mulai
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hari ${logic.currentDay}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            logic.startDateFormatted,
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),

                      const Icon(
                        Icons.arrow_forward_rounded, 
                        color: GlobalVar.primaryColor,
                        size: 36,
                      ),

                      /// Info tanggal selesai
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Hari ${logic.totalDay}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            logic.endDateFormatted,
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: logic.stopCycle,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: GlobalVar.primaryColor,
                      foregroundColor: GlobalVar.backgroundColor,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: const Text('Hentikan Siklus'),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class CycleLogic extends ChangeNotifier {
  Map<String, dynamic>? cycleData;
  bool isLoading = false;

  /// Fetch data cycle dari API
  Future<void> fetchCycleData() async {
    try {
      isLoading = true;
      notifyListeners();

      // Simulasi data API
      await Future.delayed(const Duration(seconds: 1));

      // Gunakan epoch dalam bentuk bigint
      cycleData = {
        "start_date": DateTime(2025, 8, 1).millisecondsSinceEpoch,
        "estimated_end_date": DateTime(2025, 9, 15).millisecondsSinceEpoch,
      };

      Logger.debug("CycleLogic", "Data cycle berhasil diambil");
    } catch (e) {
      Logger.error("CycleLogic", "Gagal fetch data cycle: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Mengecek apakah cycle sudah dimulai
  bool get isCycleStarted => cycleData?['start_date'] != null;

  /// Format tanggal mulai (tanpa intl)
  String get startDateFormatted {
    if (cycleData?['start_date'] == null) return '-';
    final date = DateTime.fromMillisecondsSinceEpoch(cycleData!['start_date']);
    return "${date.day}-${date.month}-${date.year}";
  }

  /// Format tanggal perkiraan selesai (tanpa intl)
  String get endDateFormatted {
    if (cycleData?['estimated_end_date'] == null) return '-';
    final date = DateTime.fromMillisecondsSinceEpoch(
      cycleData!['estimated_end_date'],
    );
    return "${date.day}-${date.month}-${date.year}";
  }

  /// Hitung hari berjalan
  int get currentDay {
    if (cycleData?['start_date'] == null) return 0;
    final startDate = DateTime.fromMillisecondsSinceEpoch(
      cycleData!['start_date'],
    );
    return DateTime.now().difference(startDate).inDays + 1;
  }

  /// Hitung total hari
  int get totalDay {
    if (cycleData?['estimated_end_date'] == null ||
        cycleData?['start_date'] == null) {
      return 0;
    }

    final startDate = DateTime.fromMillisecondsSinceEpoch(
      cycleData!['start_date'],
    );
    final endDate = DateTime.fromMillisecondsSinceEpoch(
      cycleData!['estimated_end_date'],
    );

    return endDate.difference(startDate).inDays + 1;
  }

  /// Start cycle API
  Future<void> startCycle() async {
    Logger.debug("CycleLogic", "Start cycle clicked");
    await fetchCycleData();
  }

  /// Stop cycle API
  Future<void> stopCycle() async {
    Logger.debug("CycleLogic", "Stop cycle clicked");
    cycleData = null;
    notifyListeners();
  }
}
