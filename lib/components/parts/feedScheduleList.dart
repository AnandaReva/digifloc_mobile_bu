import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:digifloc_mobile_service/utils/requestHelper.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:digifloc_mobile_service/utils/requestHelper.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class ScheduleListUI extends StatelessWidget {
  const ScheduleListUI({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => FeedListLogic()..init(),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ScheduleListUIContent(),
        ),
      ),
    );
  }
}

class ScheduleListUIContent extends StatelessWidget {
  const ScheduleListUIContent({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Provider.of<FeedListLogic>(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ===================== Header & Controls =====================
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              logic.isAddingSchedule ? 'Tambah Jadwal Pakan' : 'Jadwal Pakan',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            // Tombol '+' yang berubah jadi loading indicator
            if (!logic.isAddingSchedule)
              CircleAvatar(
                backgroundColor: GlobalVar.primaryColor,
                child: IconButton(
                  icon: logic.isFetchingFeedDetail
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child:
                              CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : Icon(Icons.add, color: GlobalVar.backgroundColor),
                  onPressed: logic.isFetchingFeedDetail
                      ? null // Nonaktifkan tombol saat loading
                      : () => logic.showAddForm(context),
                  tooltip: 'Tambah jadwal',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),

        // Tampilan akan berubah di sini
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: logic.isAddingSchedule
              ? _AddScheduleForm(
                  key: const ValueKey('addForm'),
                  logic: logic,
                  theme: theme,
                )
              : _ScheduleListView(
                  key: const ValueKey('listView'),
                  logic: logic,
                  theme: theme,
                ),
        ),
      ],
    );
  }
}

// Widget untuk Form Tambah Jadwal
class _AddScheduleForm extends StatelessWidget {
  const _AddScheduleForm({super.key, required this.logic, required this.theme});

  final FeedListLogic logic;
  final ThemeData theme;

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: logic.selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      logic.selectTime(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: logic.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Input Waktu
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.access_time, color: theme.primaryColor),
            title: const Text('Waktu Jadwal'),
            trailing: Text(
              logic.selectedTime?.format(context) ?? 'Pilih Waktu',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: logic.selectedTime != null
                    ? theme.primaryColor
                    : Colors.grey,
              ),
            ),
            onTap: () => _selectTime(context),
          ),
          const SizedBox(height: 16),

          // Input Berat Pakan
          TextFormField(
            controller: logic.weightController,
            decoration: InputDecoration(
              labelText: 'Berat Pakan',
              hintText: 'Contoh: 1.5',
              suffixText: 'Kg',
              prefixIcon: Icon(Icons.scale_outlined, color: theme.primaryColor),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              helperText:
                  logic.weightController.text.isNotEmpty &&
                      logic.roundedWeight != null
                  ? 'Akan dibulatkan menjadi ${logic.roundedWeight!.toStringAsFixed(1)} Kg'
                  : 'Kelipatan berdasarkan ${logic.dispenseWeight} Kg',
              helperStyle: TextStyle(
                color: theme.primaryColor.withOpacity(0.8),
              ),
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Berat pakan tidak boleh kosong.';
              }
              if (double.tryParse(value) == null) {
                return 'Masukkan angka yang valid.';
              }
              if (double.parse(value) <= 0) return 'Berat harus lebih dari 0.';
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Input Deskripsi
          TextFormField(
            controller: logic.descriptionController,
            decoration: InputDecoration(
              labelText: 'Deskripsi (Opsional)',
              hintText: 'Contoh: Pakan pagi tambahan',
              prefixIcon: Icon(
                Icons.description_outlined,
                color: theme.primaryColor,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Tombol Aksi
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: logic.isSubmitting ? null : logic.cancelAdd,
                child: const Text('Batal'),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: logic.isSubmitting
                    ? null
                    : () => logic.submitSchedule(context),
                icon: logic.isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Icon(Icons.save),
                label: const Text('Simpan'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Widget untuk Daftar Jadwal (kode yang sudah ada, dipindahkan ke sini)
class _ScheduleListView extends StatelessWidget {
  const _ScheduleListView({
    super.key,
    required this.logic,
    required this.theme,
  });

  final FeedListLogic logic;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    // Pindahkan semua kode UI daftar jadwal Anda ke sini
    // Mulai dari Row Search & Filter, Data Summary, hingga ListView.builder
    // Ini adalah contoh ringkasnya, Anda bisa copy-paste dari kode lama Anda
    return Column(
      children: [
        // ===================== Search & Filter =====================
        // (Salin kode Row Search & Filter Anda di sini)
        Row(
          children: [
            Expanded(
              flex: 3,
              child: DropdownButtonFormField<String>(
                value: logic.orderBy,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: theme.primaryColor,
                      width: 1.5,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: Colors.grey.shade400,
                      width: 1.0,
                    ),
                  ),
                ),
                style: theme.textTheme.bodyMedium,
                items: [
                  DropdownMenuItem(
                    value: 'schedule',
                    child: Text(
                      'Waktu Jadwal',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'scheduled_feed_weight',
                    child: Text(
                      'Berat Pakan',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
                onChanged: (val) => logic.updateOrderBy(val ?? 'schedule'),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () => logic.updateSortType(
                logic.sortType == 'asc' ? 'desc' : 'asc',
              ),
              icon: Icon(
                logic.sortType == 'asc'
                    ? Icons.arrow_upward
                    : Icons.arrow_downward,
                color: theme.primaryColor,
              ),
              style: IconButton.styleFrom(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade400),
                ),
                padding: const EdgeInsets.all(12),
              ),

              tooltip: 'Urutan: ${logic.sortType == 'asc' ? 'Naik' : 'Turun'}',
            ),

            /*   IconButton(
              icon: Icon(Icons.refresh, color: theme.primaryColor),
              onPressed: _logic.init,
              tooltip: 'Refresh',
            ), */
          ],
        ),
        const SizedBox(height: 16),

        // ===================== Data Summary =====================
        // (Salin kode Row Data Summary Anda di sini)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Chip(
              label: Text(
                'Jumlah data: ${logic.schedules.length} / ${logic.totalData}',
                style: theme.textTheme.bodySmall?.copyWith(color: Colors.white),
              ),
              backgroundColor: theme.primaryColor,
            ),
            Text(
              'Halaman ${logic.currentPage}/${logic.totalPages}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // ===================== Schedule List =====================
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.5,
          ),
          child: NotificationListener<ScrollNotification>(
            onNotification: (scrollInfo) {
              if (!logic.isFetchingSchedules &&
                  scrollInfo.metrics.pixels >=
                      scrollInfo.metrics.maxScrollExtent - 200) {
                logic.loadMoreschedules();
              }
              return false;
            },
            child: logic.schedules.isEmpty && !logic.isFetchingSchedules
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.schedule,
                          size: 48,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Tidak ada jadwal ditemukan',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount:
                        logic.schedules.length +
                        (logic.isFetchingSchedules ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= logic.schedules.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }

                      final schedule = logic.schedules[index];
                      final scheduleTime = schedule['schedule'] ?? "";
                      final scheduleFeedWeight =
                          schedule['schedule_feed_weight'] ?? 0;
                      final scheduleDescription =
                          schedule['description'] ?? "Tidak ada deskripsi";

            
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Material(
                          borderRadius: BorderRadius.circular(14),
                          elevation: 2,
                          color: Colors.white,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              // Add onTap functionality if needed
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        scheduleTime,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.blue.shade800,
                                            ),
                                      ),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.green.shade50,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: Colors.green.shade100,
                                              ),
                                            ),
                                            child: Text(
                                              '$scheduleFeedWeight Kg',
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(
                                                    color:
                                                        Colors.green.shade800,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.delete,
                                              color: Colors.red,
                                            ),
                                            tooltip: 'Hapus jadwal',
                                            onPressed: () {
                                              logic._deleteScheduleData(
                                                schedule["id"],
                                                context,
                                              ); // sesuaikan ID
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 8),
                                  Text(
                                    scheduleDescription,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}

class FeedListLogic extends ChangeNotifier {
  // ========================== State Daftar Jadwal ==========================
  String sortType = "desc";
  String orderBy = "schedule";
  int pageSize = 10;
  int currentPage = 1;
  int totalPages = 0;
  int totalData = 0;
  int lastFetchedPage = 0;
  bool isFetchingSchedules = false;
  List<Map<String, dynamic>> schedules = [];

  // ========================== State Form Tambah Jadwal ==========================
  bool isAddingSchedule = false; // Mengontrol tampilan form vs. daftar
  bool isFetchingFeedDetail = false; // Loading saat mengambil dispense_weight
  bool isSubmitting = false; // Loading saat menyimpan jadwal baru

  double? dispenseWeight; // Menyimpan dispense_weight dari API
  double? roundedWeight; // Menyimpan hasil pembulatan untuk UI & submit

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  TimeOfDay? selectedTime;

  // ===================== Lifecycle & Setup ====================
  bool _isDisposed = false;

  FeedListLogic() {
    // Listener untuk menghitung pembulatan secara real-time
    weightController.addListener(_onWeightChanged);
  }

  // ===================== Public Interface (Kontrol UI) ====================

  @override
  void dispose() {
    _isDisposed = true;
    weightController.removeListener(_onWeightChanged);
    weightController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  void safeNotifyListeners() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  void init() async {
    Logger.debug("FeedListLogic - init", "Initialize FeedListLogic");
    await _searchschedules();
  }

  void updateSortType(String newSortType) {
    sortType = newSortType;
    _searchschedules();
  }

  void updateOrderBy(String newOrderBy) {
    orderBy = newOrderBy;
    _searchschedules();
  }

  // ===================== Logika Form Tambah Jadwal =======================

  /// Langkah 1: Dipanggil saat tombol '+' ditekan
  Future<void> showAddForm(BuildContext context) async {
    if (isFetchingFeedDetail) return;

    isFetchingFeedDetail = true;
    safeNotifyListeners();

    try {
      Logger.debug(
        "FeedListLogic - showAddForm",
        "Memulai pengambilan detail pakan.",
      );
      final success = await _fetchFeedDetail();

      if (success) {
        _initFormState(); // Reset semua field form
        isAddingSchedule = true;
      } else {
        Logger.error(
          "FeedListLogic - showAddForm",
          "Failed to get feed detail.",
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal memuat data dispenser. Coba lagi.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      isFetchingFeedDetail = false;
      safeNotifyListeners();
    }
  }

  /// Langkah 2: Mengambil dispense_weight dari API
  Future<bool> _fetchFeedDetail() async {
    try {
      final response = await RequestHelper.mainProcess(
        processName: "get_feed_detail",
        params: {"pond_id": GlobalVar.currPondId},
      );

      if (response['status'] == 'success' &&
          response['payload']?['feed_detail'] != null) {
        dispenseWeight = response['payload']['feed_detail']['dispense_weight']
            ?.toDouble();
        if (dispenseWeight != null) {
          Logger.info(
            "FeedListLogic - _fetchFeedDetail",
            "Detail feed successfully fetched. Dispense weight: $dispenseWeight",
          );
          return true;
        }
      }
      Logger.error(
        "FeedListLogic - _fetchFeedDetail",
        "Error: ${response['error_message'] ?? 'Format payload tidak valid'}",
      );
      return false;
    } catch (e) {
      Logger.error("FeedListLogic - _fetchFeedDetail", "Exception: $e");
      return false;
    }
  }

  /// Langkah 3: Listener yang menghitung pembulatan
  void _onWeightChanged() {
    if (dispenseWeight == null || dispenseWeight == 0) {
      roundedWeight = null;
      safeNotifyListeners();
      return;
    }
    final userInput = double.tryParse(weightController.text);
    if (userInput != null) {
      roundedWeight = (userInput / dispenseWeight!).round() * dispenseWeight!;
    } else {
      roundedWeight = null;
    }
    safeNotifyListeners();
  }

  /// Dipanggil saat tombol 'Simpan' ditekan
  Future<void> submitSchedule(BuildContext context) async {
    // Validasi form
    if (!formKey.currentState!.validate()) return;
    if (selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Waktu jadwal harus dipilih.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (isSubmitting) return;
    isSubmitting = true;
    safeNotifyListeners();

    final success = await AddScheduleData();

    // Feedback ke user
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Jadwal berhasil disimpan.'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context); // Tutup form jika berhasil
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menyimpan jadwal.'),
          backgroundColor: Colors.red,
        ),
      );
    }

    isSubmitting = false;
    safeNotifyListeners();
  }

  Future<bool> AddScheduleData() async {
    // Siapkan parameter
      /*process: get_feed_detail


params: {
  "pond_id": 1,
}


//response
"payload": {
    "status": "success",
    "feed_detail": {
      "feed_id": 5,
      "feed_capacity": 200.0,
      "current_feed_weight": 10,
      "dispense_weight": 1,
      "feed_st": 1
    }
 }
```*/
    //check data types of 

    final params = {
      "pond_id": GlobalVar.currPondId,
      "schedule": selectedTime!.hour * 100 + selectedTime!.minute,
      "schedule_feed_weight": roundedWeight,
      "description": descriptionController.text,
    };

    // Log parameter sebelum request
    Logger.debug("AddScheduleData - params: $params");

    try {
      final response = await RequestHelper.mainProcess(
        processName: "add_schedule_data",
        params: params,
      );

      // Log response apapun hasilnya
      Logger.debug("AddScheduleData - response: $response");

      // Cek status dari response
      if (response['status'] == 'success') {
        Logger.info(
          "AddScheduleData",
          "Schedule successfully added. ID: ${response['payload']?['new_schedule_id'] ?? '-'}",
        );
        return true;
      } else {
        Logger.error(
          "AddScheduleData",
          "Failed to add schedule: ${response['error_message'] ?? 'Invalid payload format'}",
        );
        return false;
      }
    } catch (e, stack) {
      Logger.error("AddScheduleData", "Exception: $e");
      Logger.debug("AddScheduleData", "Stack trace: $stack");
      return false;
    }
  }

  /// Dipanggil saat tombol 'Batal' ditekan
  void cancelAdd() {
    isAddingSchedule = false;
    safeNotifyListeners();
  }

  /// Memilih waktu
  void selectTime(TimeOfDay time) {
    selectedTime = time;
    safeNotifyListeners();
  }

  /// Membersihkan state form sebelum ditampilkan
  void _initFormState() {
    weightController.clear();
    descriptionController.clear();
    selectedTime = null;
    roundedWeight = null;
  }

  // ===================== Logika Daftar Jadwal (Sudah Ada) =======================

  void resetScroll() {
    schedules.clear();
    lastFetchedPage = 0;
    currentPage = 1;
    totalPages = 0;
    safeNotifyListeners();
  }

  Future<void> _searchschedules() async {
    resetScroll();
    await loadMoreschedules();
  }

  Future<void> loadMoreschedules() async {
    if (isFetchingSchedules ||
        (totalPages > 0 && lastFetchedPage >= totalPages)) {
      return;
    }
    final nextPage = lastFetchedPage + 1;
    final success = await _getScheduleList(nextPage);
    if (success) {
      lastFetchedPage = nextPage;
    }
  }

  Future<bool> _getScheduleList(int pageNumber) async {
    if (GlobalVar.currPondId <= 0) return false;
    isFetchingSchedules = true;
    safeNotifyListeners();
    try {
      final params = {
        "pond_id": GlobalVar.currPondId,
        "order_by": orderBy,
        "sort_type": sortType,
        "page_number": pageNumber,
        "page_size": pageSize,
      };
      final response = await RequestHelper.mainProcess(
        processName: "get_schedule_list",
        params: params,
      );
      final errorCode = response['error_code'];
      if (response["status"] != "success" || int.parse(errorCode) != 000) {
        return false;
      }

      final payload = response['payload'];
      totalData = payload["total_data"];
      final List newSchedules = payload["schedule_list"] ?? [];
      for (var schedule in newSchedules) {
        if (!schedules.any((d) => d['id'] == schedule['id'])) {
          schedules.add(Map<String, dynamic>.from(schedule));
        }
      }
      totalPages = (payload["total_data"] / pageSize).ceil();
      currentPage = pageNumber;
      return true;
    } catch (e) {
      return false;
    } finally {
      isFetchingSchedules = false;
      safeNotifyListeners();
    }
  }

  Future<void> _deleteScheduleData(int scheduleId, BuildContext context) async {
    // Logger.debug("deleteScheduleData - scheduleIdParam: ", scheduleIdParam);
    final bool? isConfirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content: const Text(
            'Apakah Anda yakin ingin menghapus jadwal ini? Aksi ini tidak dapat dibatalkan.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (isConfirmed == null || !isConfirmed) {
      Logger.debug("deleteScheduleData", "User cancelled delete operation.");
      return;
    }

    try {
      const String processName = 'delete_schedule_data';

      final params = {
        "schedule_id": scheduleId,
        "pond_id": GlobalVar.currPondId,
      };

      Logger.debug(
        "FeedListLogic - deleteScheduleData",
        "Sending params: $params",
      );

      final response = await RequestHelper.mainProcess(
        processName: processName,
        params: params,
      );

      Logger.debug("FeedListLogic - deleteScheduleData", "Response: $response");

      if (response['payload'] != null &&
          response['payload']['status'] == "success") {
        Logger.info(
          "FeedListLogic - deleteScheduleData",
          "Schedule deleted successfully.",
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Jadwal berhasil dihapus.'),
            backgroundColor: Colors.green,
          ),
        );
        await _searchschedules();
      } else {
        Logger.error(
          "FeedListLogic - deleteScheduleData",
          "Error: ${response['error_message'] ?? 'Unknown error'}",
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghapus: ${response['error_message']}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      Logger.error("FeedListLogic - deleteScheduleData", "Exception: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
