import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed/logic/pond_feed_logic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondFeedUi extends StatelessWidget {
  final Map<String, dynamic> currPondData;

  const PondFeedUi({super.key, required this.currPondData});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PondFeedLogic(
        context.read<PopupInfoLogic>(),
        onNavigateToFeedDispense: () {
          Logger.debug("[PondFeedUi]", "Navigasi ke halaman dispense feed");
          // TODO: tambahkan routing ke halaman feed dispense kalau sudah ada
        },
      ),
      child: PondFeedUiContent(currPondData: currPondData),
    );
  }
}

// ✅ UBAH JADI STATEFUL WIDGET (Agar bisa mendeteksi perubahan data dari parent)
class PondFeedUiContent extends StatefulWidget {
  final Map<String, dynamic> currPondData;

  const PondFeedUiContent({super.key, required this.currPondData});

  @override
  State<PondFeedUiContent> createState() => _PondFeedUiContentState();
}

class _PondFeedUiContentState extends State<PondFeedUiContent> {
  
  @override
  void initState() {
    super.initState();
    // Pindahkan inisialisasi ke sini agar rapi
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final logic = context.read<PondFeedLogic>();
      logic.setContext(context);

      if (!logic.isInitialized) {
        logic.init(widget.currPondData);
      }
    });
  }

  // 🔥 FUNGSI KUNCI: Mendeteksi saat Parent mengirim data baru
@override
  void didUpdateWidget(covariant PondFeedUiContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Jika data kolam dari parent berbeda dengan data sebelumnya...
    if (widget.currPondData != oldWidget.currPondData) {
      Logger.debug("[PondFeedUi]", "Data baru terdeteksi. Menjadwalkan update logic...");
      
      // 👇👇 PERBAIKAN DI SINI 👇👇
      // Jangan paksa update sekarang. Tunggu frame selesai dulu.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) { // Cek apakah widget masih hidup
           context.read<PondFeedLogic>().refreshFeedData(widget.currPondData);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final logic = context.watch<PondFeedLogic>();

    // Inject context dihapus dari sini karena sudah dipindah ke initState/didUpdateWidget
    // supaya tidak looping saat build

    if (!logic.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }

    final isWarning =
        logic.currentFeedWeight != null && logic.currentFeedWeight! < 10;
    final isCritical =
        logic.currentFeedWeight != null && logic.currentFeedWeight! < 5;

    return Card(
      color: AppTheme.backgroundColor,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'DigiFeed',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 12),

            if (logic.currentFeedWeight == null) ...[
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text('Data feed belum tersedia'),
                ),
              ),
            ] else ...[
              // Feed Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    Icons.set_meal,
                    color: isCritical
                        ? Colors.red
                        : isWarning
                        ? Colors.orange
                        : Colors.green,
                    size: 50,
                  ),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Estimasi Sisa Pakan',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Kapasitas Total',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${logic.currentFeedWeight?.toStringAsFixed(1)} kg',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: isCritical
                              ? Colors.red
                              : isWarning
                              ? Colors.orange
                              : Colors.green,
                        ),
                      ),
                      Text(
                        '${logic.feedCapacity?.toStringAsFixed(1)} kg',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Progress Bar
              LinearProgressIndicator(
                value: logic.feedCapacity != null && logic.feedCapacity! > 0
                    ? (logic.currentFeedWeight! / logic.feedCapacity!)
                    : 0,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(
                  isCritical
                      ? Colors.red
                      : isWarning
                      ? Colors.orange
                      : Colors.green,
                ),
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 15),

              // Dispense Button
              ElevatedButton(
                onPressed: logic.isLoading
                    ? null
                    : () async {
                        Logger.debug(
                          "PondFeedUi",
                          "'Berikan Pakan Sekarang' clicked.",
                        );

                        logic.showConfirm(
                          title: "Konfirmasi",
                          message:
                              "Apakah Anda yakin ingin memberikan pakan sekarang?",
                          confirmText: "Ya",
                          onConfirm: () {
                            logic.dispenseFeed();
                          },
                        );
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: logic.isLoading
                      ? Colors.grey
                      : AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 40),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: logic.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : const Text('Berikan Pakan Sekarang'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}