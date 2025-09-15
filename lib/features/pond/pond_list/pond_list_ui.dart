import "dart:async";
import "dart:convert";
import "dart:core";

import "package:digifloc_mobile_service/core/utils/logger.dart";
import "package:digifloc_mobile_service/core/utils/sharedfPreference.dart";
import "package:digifloc_mobile_service/core/utils/utils.dart";

import "package:digifloc_mobile_service/features/common/app_bar/ui/app_bar_ui.dart";
import "package:digifloc_mobile_service/features/pond/pond_list/logic/pond_list_logic.dart";
import "package:digifloc_mobile_service/globalVar.dart";

import "package:flutter/material.dart";
import "package:provider/provider.dart";

class PondListPageUI extends StatelessWidget {
  const PondListPageUI({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        return PondListPageLogic()..init();
      },
      child: Consumer<PondListPageLogic>(
        builder: (context, logic, child) {
          return Stack(
            children: [
              Scaffold(
                appBar: AppBarUI(),
                backgroundColor: GlobalVar.backgroundColor,
                body: const Padding(
                  padding: EdgeInsets.all(16),
                  child: PondListPageUIContent(),
                ),
              ),
              if (GlobalVar.popUpInfoBoxVisible)
                PopUpInfoBoxUI(
                  onClose: () {
                    GlobalVar.popUpInfoBoxVisible = false;
                    logic.safeNotifyListeners();
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}

class PondListPageUIContent extends StatelessWidget {
  const PondListPageUIContent({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Provider.of<PondListPageLogic>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ===================== Controls & Search =====================
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                value: logic.state.orderBy,
                icon: const Icon(
                  Icons.expand_more,
                  color: GlobalVar.textPrimary,
                ),
                dropdownColor: Colors.white,
                borderRadius: BorderRadius.circular(10),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: GlobalVar.textPrimary,
                      width: 1.5,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: GlobalVar.textPrimary,
                      width: 1.5,
                    ),
                  ),
                ),
                style: const TextStyle(
                  fontSize: 11,
                  color: GlobalVar.textPrimary,
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'timestamp',
                    child: Text(
                      'Waktu terakhir',
                      style: TextStyle(fontFamily: 'Poppins', fontSize: 12),
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'name',
                    child: Text(
                      'Nama',
                      style: TextStyle(fontFamily: 'Poppins', fontSize: 12),
                    ),
                  ),
                ],
                onChanged: (val) => logic.updateOrderBy(val ?? 'timestamp'),
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: DropdownButtonFormField<String>(
                icon: const Icon(
                  Icons.expand_more,
                  color: GlobalVar.textPrimary,
                ),
                value: logic.state.status?.toString() ?? '',
                dropdownColor: Colors.white,
                borderRadius: BorderRadius.circular(10),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: GlobalVar.textPrimary,
                      width: 1.5,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: GlobalVar.textPrimary,
                      width: 1.5,
                    ),
                  ),
                ),
                style: const TextStyle(
                  fontSize: 11,
                  color: GlobalVar.textPrimary,
                ),
                items: const [
                  DropdownMenuItem(
                    value: '',
                    child: Text(
                      'Semua',
                      style: TextStyle(fontFamily: 'Poppins', fontSize: 12),
                    ),
                  ),
                  DropdownMenuItem(
                    value: '0',
                    child: Text(
                      'Tidak aktif',
                      style: TextStyle(fontFamily: 'Poppins', fontSize: 12),
                    ),
                  ),
                  DropdownMenuItem(
                    value: '1',
                    child: Text(
                      'Aktif',
                      style: TextStyle(fontFamily: 'Poppins', fontSize: 12),
                    ),
                  ),
                ],
                onChanged: (val) {
                  if (val == null || val.isEmpty) {
                    logic.updateStatus(null);
                  } else {
                    logic.updateStatus(int.parse(val));
                  }
                },
              ),
            ),

            const SizedBox(width: 5),

            IconButton(
              onPressed: () => logic.updateSortType(
                logic.state.sortType == 'asc' ? 'desc' : 'asc',
              ),
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: GlobalVar.primaryColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  logic.state.sortType == 'asc'
                      ? Icons.arrow_upward_sharp
                      : Icons.arrow_downward_sharp,
                  color: GlobalVar.primaryColor,
                ),
              ),
              tooltip: 'Urutan: ${logic.state.sortType.toUpperCase()}',
            ),
          ],
        ),

        const SizedBox(height: 6),

        // === Row 2: Search Bar ===
        Row(
          children: [
            Expanded(
              child: TextFormField(
                initialValue: logic.state.filter,
                decoration: InputDecoration(
                  hintText: 'Cari kolam',
                  hintStyle: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                  ),
                  isDense: true,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: GlobalVar.textPrimary,
                      width: 1.5,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: GlobalVar.secondaryColor,
                      width: 1.5,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                ),
                onChanged: (val) {
                  if (val.length <= 30) logic.updateFilter(val);
                },
              ),
            ),

            const SizedBox(width: 8),

            // Tombol Search
            IconButton(
              icon: const Icon(Icons.search),
              tooltip: 'Cari kolam',
              onPressed: () {
                logic.searchPonds();
              },
            ),
          ],
        ),

        const SizedBox(height: 5),

        // =================== List ===================
        Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Text(
            "Total data: ${logic.state.ponds.length}/ ${logic.state.totalData}",
          ),
        ),
        Expanded(
          child: NotificationListener<ScrollNotification>(
            onNotification: (scrollInfo) {
              if (!logic.state.isFetchingPonds &&
                  scrollInfo.metrics.pixels ==
                      scrollInfo.metrics.maxScrollExtent) {
                logic.loadMorePonds();
              }
              return false;
            },
            child: ListView.builder(
              itemCount: logic.state.ponds.length,
              itemBuilder: (context, index) {
                final pond = logic.state.ponds[index];
                final isActive = pond['st'] == 1;
                final feedWeight = pond['current_feed_weight'] ?? 0;
                final temperature = pond['temperature'] ?? 0;

                /* sensor treshold */
                final phMinTH = pond['ph_min_th'] ?? 0;
                final phMaxTH = pond['ph_max_th'] ?? 0;
                final currentMinTH = pond['current_min_th'] ?? 0;
                final currentMaxTH = pond['current_max_th'] ?? 0;
                final temperatureMinTH = pond['temperature_min_th'] ?? 0;
                final temperatureMaxTH = pond['temperature_max_th'] ?? 0;

                final ph = pond['ph'] ?? 0;

                return InkWell(
                  onTap: () {
                    logic.toPondDetail(pond["id"]);
                  },
                  borderRadius: BorderRadius.circular(15),
                  child: Card(
                    elevation: 3,
                    color: const Color.fromARGB(240, 255, 255, 255),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    margin: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 12,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Row for pond name and status
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SizedBox(
                                width: 150,
                                child: Text(
                                  pond['name'] ?? 'Nama Kolam',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? GlobalVar.primaryColor
                                      : GlobalVar.nonActiveColor,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  isActive ? 'Aktif' : 'Nonaktif',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Nilai Feed, Temperature, pH
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              // Feed Weight
                              Column(
                                children: [
                                  Icon(
                                    Icons.set_meal,
                                    color: !isActive
                                        ? GlobalVar.nonActiveColor
                                        : feedWeight <
                                              GlobalVar.feedCapacityLowerLimit
                                        ? GlobalVar.dangerColor
                                        : GlobalVar.primaryColor,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${((pond['feed_capacity_weight'] ?? 0).toDouble()).toStringAsFixed(2)} kg",
                                    style: TextStyle(
                                      color: isActive
                                          ? GlobalVar.textPrimary
                                          : GlobalVar.nonActiveColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),

                              // Current (arus listrik)
                              Column(
                                children: [
                                  Icon(
                                    Icons.flash_on,
                                    color: !isActive
                                        ? GlobalVar.nonActiveColor
                                        : (pond['current'] ?? 0) <
                                                  currentMinTH ||
                                              (pond['current'] ?? 0) >
                                                  currentMaxTH
                                        ? GlobalVar.dangerColor
                                        : GlobalVar.primaryColor,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${isActive ? ((pond['current'] ?? 0).toDouble()).toStringAsFixed(2) : "0.00"} A",
                                    style: TextStyle(
                                      color: isActive
                                          ? GlobalVar.textPrimary
                                          : GlobalVar.nonActiveColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),

                              // Temperature
                              Column(
                                children: [
                                  Icon(
                                    Icons.thermostat,
                                    color: !isActive
                                        ? GlobalVar.nonActiveColor
                                        : temperature < temperatureMinTH ||
                                              temperature > temperatureMaxTH
                                        ? GlobalVar.dangerColor
                                        : GlobalVar.primaryColor,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${isActive ? temperature.toStringAsFixed(2) : "0.00"}° C",
                                    style: TextStyle(
                                      color: isActive
                                          ? GlobalVar.textPrimary
                                          : GlobalVar.nonActiveColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),

                              // pH
                              Column(
                                children: [
                                  Icon(
                                    Icons.water_drop_outlined,
                                    color: !isActive
                                        ? GlobalVar.nonActiveColor
                                        : ph < phMinTH || ph > phMaxTH
                                        ? GlobalVar.dangerColor
                                        : GlobalVar.primaryColor,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${isActive ? ph.toStringAsFixed(2) : "0.00"}",
                                    style: TextStyle(
                                      color: isActive
                                          ? GlobalVar.textPrimary
                                          : GlobalVar.nonActiveColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          SizedBox(height: 10),
                          Text(
                            isActive
                                ? "Waktu Terakhir: ${Utils.epochToDate(pond['last_sensor_timestamp'])}"
                                : "Aktivitas Terakhir: ${Utils.epochToDate(pond['last_activity_timestamp'])}",
                            style: TextStyle(
                              color: GlobalVar.textPrimary,
                              fontWeight: FontWeight.w200,
                              fontSize: GlobalVar.fontSizeSmall,
                            ),
                          ),
                        ],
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
