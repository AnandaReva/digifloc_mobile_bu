// lib/components/pond/pondPage.dart

import "dart:convert";
import "dart:core";

import "package:digifloc_mobile_service/globalVar.dart";
import "package:digifloc_mobile_service/logger/logger.dart";
import "package:digifloc_mobile_service/components/parts/appBar.dart";
import "package:digifloc_mobile_service/utils/requestHelper.dart";
import "package:digifloc_mobile_service/utils/sharedfPreference.dart";

import "package:flutter/material.dart";
import "package:provider/provider.dart";

class PondListPageui extends StatelessWidget {
  const PondListPageui({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PondListPageLogic()..init(),
      child: Scaffold(
        appBar: AppBarUI(),
        backgroundColor: GlobalVar.backgroundColor,
        body: const Padding(
          padding: EdgeInsets.all(16),
          child: PondListPageUIContent(),
        ),
      ),
    );
  }
}

class PondListPageUIContent extends StatelessWidget {
  const PondListPageUIContent({super.key});

  @override
  Widget build(BuildContext context) {
    final _logic = Provider.of<PondListPageLogic>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ===================== Controls & Search =====================

        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                value: _logic.orderBy,
                decoration: InputDecoration(
                  // labelText: 'Urut',
                  filled: true,
                  fillColor: Colors.white,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(
                      color: Colors.green,
                      width: 2.0,
                    ),
                  ),
                ),
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black,
                ), // teks item
                items: const [
                  DropdownMenuItem(
                    value: 'timestamp',
                    child: Text(
                      'Waktu terakhir',
                      style: TextStyle(fontSize: 15, color: Colors.black),
                    ),
                  ),
                  // DropdownMenuItem(
                  //   value: 'create_timestamp',
                  //   child: Text(
                  //     'Tanggal dibuat',
                  //     style: TextStyle(color: Colors.black),
                  //   ),
                  // ),
                  DropdownMenuItem(
                    value: 'name',
                    child: Text('Nama', style: TextStyle(fontSize: 15, color: Colors.black)),
                  ),
                ],
                onChanged: (val) => _logic.updateOrderBy(val ?? 'tstamo'),
              ),
            ),
            const SizedBox(width: 6),

            // === Provinsi ===
            // Expanded(
            //   child: DropdownButtonFormField<int>(
            //     value: _logic.provinceFilter,
            //     decoration: InputDecoration(
            //       labelText: 'Provinsi',
            //       filled: true,
            //       isDense: true,
            //       contentPadding: const EdgeInsets.symmetric(
            //         horizontal: 10,
            //         vertical: 8,
            //       ),
            //       border: OutlineInputBorder(
            //         borderRadius: BorderRadius.circular(8),
            //       ),
            //     ),
            //     style: const TextStyle(fontSize: 12, color: Colors.black),
            //     items: [
            //       const DropdownMenuItem<int>(
            //         value: 0,
            //         child: Text(
            //           'Semua Provinsi',
            //           style: TextStyle(color: Colors.black),
            //         ),
            //       ),
            //       ..._logic.availableProvincies.map((prov) {
            //         return DropdownMenuItem<int>(
            //           value: prov['id'],
            //           child: Text(
            //             prov['name'] ?? 'Unknown',
            //             style: const TextStyle(color: Colors.black),
            //           ),
            //         );
            //       }),
            //     ],
            //     onChanged: (val) {
            //       if (val != null) _logic.selectProvince(val);
            //     },
            //   ),
            // ),
            const SizedBox(width: 6),

            // === Kota ===
            // Expanded(
            //   child: DropdownButtonFormField<int>(
            //     value: _logic.cityFilter,
            //     decoration: InputDecoration(
            //       labelText: 'Kota',
            //       filled: true,
            //       isDense: true,
            //       contentPadding: const EdgeInsets.symmetric(
            //         horizontal: 10,
            //         vertical: 8,
            //       ),
            //       border: OutlineInputBorder(
            //         borderRadius: BorderRadius.circular(8),
            //       ),
            //     ),
            //     style: const TextStyle(fontSize: 12, color: Colors.black),
            //     items: [
            //       const DropdownMenuItem<int>(
            //         value: 0,
            //         child: Text(
            //           'Semua Kota',
            //           style: TextStyle(color: Colors.black),
            //         ),
            //       ),
            //       ..._logic.availableCities.map((city) {
            //         return DropdownMenuItem<int>(
            //           value: city['id'],
            //           child: Text(
            //             city['name'] ?? 'Unknown',
            //             style: const TextStyle(color: Colors.black),
            //           ),
            //         );
            //       }),
            //     ],
            //     onChanged: (_logic.availableProvincies.isNotEmpty)
            //         ? (val) {
            //             if (val != null) _logic.updateCityFilter(val);
            //           }
            //         : null,
            //   ),
            // ),
            IconButton(
              onPressed: () => _logic.updateSortType(
                _logic.sortType == 'asc' ? 'desc' : 'asc',
              ),
              icon: Icon(
                _logic.sortType == 'asc'
                    ? Icons.arrow_upward
                    : Icons.arrow_downward,
                color: Colors.blueAccent,
              ),
              tooltip: 'Urutan: ${_logic.sortType.toUpperCase()}',
            ),
          ],
        ),
        const SizedBox(height: 12),

        // === Row 2: Search Bar ===
        Row(
          children: [
            Expanded(
              child: TextFormField(
                initialValue: _logic.filter,
                decoration: InputDecoration(
                  // labelText: 'Search', 
                  hintText: 'Cari kolam',
                  
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(
                      color: Colors.green,
                      width: 5.0,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
                onChanged: (val) {
                  if (val.length <= 30) _logic.updateFilter(val);
                },
              ),
            ),
            const SizedBox(width: 8),
            // Tombol Search
            IconButton(
              icon: const Icon(Icons.search),
              tooltip: 'Cari kolam',
              onPressed: () {
                _logic._searchPonds();
              },
            ),
          ],
        ),
        // =================== List ===================
        Text("Total data: ${_logic.ponds.length}/ ${_logic.totalData}"),
        Expanded(
          child: NotificationListener<ScrollNotification>(
            onNotification: (scrollInfo) {
              if (!_logic.isFetchingponds &&
                  scrollInfo.metrics.pixels ==
                      scrollInfo.metrics.maxScrollExtent) {
                _logic.loadMorePonds();
              }
              return false;
            },
            child: ListView.builder(
              itemCount: _logic.ponds.length,
              itemBuilder: (context, index) {
                final pond = _logic.ponds[index];
                final isActive = pond['pond_status'] == 1;
                final feedWeight = pond['pond_current_feed_weight'] ?? 0;
                final temperature = pond['tempertaure'] ?? 0;
                final ph = pond['ph'] ?? 0;

                return InkWell(
                  onTap: () {

                    _logic._toPondDetailPage(pond["pond_id"]);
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
                              Text(
                                pond['pond_name'] ?? 'Nama Kolam',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: isActive ? GlobalVar.primaryColor : GlobalVar.nonActiveColor,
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
                              Column(
                                children: [
                                  Icon(
                                    Icons.set_meal,
                                    color: isActive ? GlobalVar.dangerColor : Colors.grey,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${pond['feed_weight'] ?? 0} kg",
                                    style: TextStyle(
                                      color: isActive
                                          ? Colors.black
                                          : Colors.grey,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  Icon(
                                    Icons.thermostat,
                                    color: isActive ? Colors.cyan : Colors.grey,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${isActive ? pond['temperature'] ?? 0 : 0}° C",
                                    style: TextStyle(
                                      color: isActive
                                          ? Colors.black
                                          : Colors.grey,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  Icon(
                                    Icons.water_drop,
                                    color: isActive ? Colors.red : Colors.grey,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${isActive ? pond['ph'] ?? 0 : 0}",
                                    style: TextStyle(
                                      color: isActive
                                          ? Colors.black
                                          : Colors.grey,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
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

  // Tambahkan fungsi widget kecil ini untuk kolom info
  Widget _infoColumn({
    required IconData icon,
    required Color color,
    required String label,
  }) {
    return Column(
      children: [
        CircleAvatar(
          // ignore: deprecated_member_use
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}

class PondListPageLogic extends ChangeNotifier {
  // ========================== State ==========================
  String filter = "";
  String sortType = "desc"; // 'desc' atau 'asc'
  String orderBy = "timestamp"; //  'last_timestamp', 'name'
  int? provinceFilter;
  int? cityFilter;

  int pageSize = 10;
  int currentPage = 1;
  int totalPages = 0;
  int totalData = 0;
  int lastFetchedPage = 0;

  bool isFetchingponds = false;
  bool isFetchingpondDetail = false;

  List<Map<String, dynamic>> ponds = [];
  Map<String, dynamic>? currpond;

  int? currProvinceId = 0;

  bool isFetchingAvailableProvinces = false;
  bool isFerchingAvailableCities = false;

  List<Map<String, dynamic>> availableProvincies = [];
  List<Map<String, dynamic>> availableCities = [];

  bool _isDisposed = false;

  // ===================== Public Interface ====================

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void safeNotifyListeners() {
    try {
      notifyListeners();
    } catch (e, stackTrace) {
      Logger.error(
        "safeNotifyListeners",
        "Error calling notifyListeners: $e\n$stackTrace",
      );
    }
  }

  void init() async {
    Logger.debug("PondListPageLogic - init", "Initialize PondListPageLogic");
    //  await _getAvailableProvinceList();
    _searchPonds();
  }

  void updateSortType(String newSortType) {
    sortType = newSortType;
    Logger.debug(
      "PondListPageLogic - updateSortType",
      "New sortType: $sortType",
    );
    safeNotifyListeners();
    // _searchPonds();
  }

  void updateOrderBy(String newOrderBy) {
    orderBy = newOrderBy;
    Logger.debug("PondListPageLogic - updateOrderBy", "New orderBy: $orderBy");
    //  _searchPonds();
  }

  void updateProvinceFilter(int? newProvinceFilter) {
    provinceFilter = newProvinceFilter;
    Logger.debug(
      "updateProvinceFilter",
      "Province filter updated: $provinceFilter",
    );
    // _searchPonds();
  }

  void updateCityFilter(int? newCityFilter) {
    cityFilter = newCityFilter;
    Logger.debug(
      "PondListPageLogic - updateCityFilter",
      "City filter updated: $cityFilter",
    );
    _searchPonds();
  }

  void updateFilter(String newFilter) {
    filter = newFilter;
    Logger.debug(
      "PondListPageLogic - updateFilter",
      "Text filter updated: $filter",
    );
    // _searchPonds();
  }

  void resetScroll() {
    Logger.debug(
      "PondListPageLogic - resetScroll",
      "Resetting scroll & pond data",
    );
    ponds.clear();
    lastFetchedPage = 0;
    currentPage = 1;
    totalPages = 0;
    safeNotifyListeners();
  }

  void _toPondDetailPage(int pondId) {
    Logger.debug(
      "PondListPageLogic - _toPondDetailPage",
      "Navigating to pond ID: $pondId",
    );

    GlobalVar.currPondId = pondId;

    final router = GlobalVar.router;
    if (router != null) {
      router.push("/pond-detail");
    } else {
      Logger.debug(
        "PondListPageLogic - _toPondDetailPage",
        "Router not initialized",
      );
    }
  }

  void _toHomePage() {
    final router = GlobalVar.router;
    Logger.debug("PondListPageLogic - _toHomePage", "Navigating to hoempage");
    if (router != null) {
      router.go("/home-page");
    } else {
      Logger.debug("PondListPageLogic - _toHomePage", "Router not initialized");
    }
  }

  void selectProvince(int selectedId) async {
    provinceFilter = selectedId;
    cityFilter = null; // Reset kota
    availableCities = [];
    safeNotifyListeners();

    Logger.debug(
      "PondListPageLogic - selectProvince",
      "Selected province id: $provinceFilter",
    );
    await _getAvailableCityList(); // Fetch kota berdasarkan provinsi
    // _searchPonds();
  }

  Future<int> getOrganizationId() async {
    final userDataRaw = await SharedPreference.getLocalStorage("user_data");

    if (userDataRaw != null) {
      Map<String, dynamic> userData;

      if (userDataRaw is String) {
        userData = jsonDecode(userDataRaw);
      } else {
        userData = Map<String, dynamic>.from(userDataRaw);
      }

      if (userData['organization_id'] != null) {
        return int.tryParse(userData['organization_id'].toString()) ?? 0;
      }
    }

    Logger.error(
      "PondListPageLogic - getOrganizationId",
      "organization_id not found in user_data",
    );
    return 0;
  }

  // ===================== Business Logic =======================

  void _searchPonds() async {
    Logger.debug(
      "_searchPonds",
      "Initiating search with params: "
          "filter: '$filter', "
          "province: $provinceFilter, "
          "city: $cityFilter, "
          "orderBy: $orderBy, "
          "sortType: $sortType",
    );
    resetScroll();
    await loadMorePonds();
  }

  Future<void> loadMorePonds() async {
    if (isFetchingponds) {
      Logger.debug(
        "PondListPageLogic - loadMorePonds",
        "Still fetching, skipping",
      );
      return;
    }

    // Perbaiki logika paginasi
    if (totalPages > 0 && lastFetchedPage >= totalPages) {
      Logger.debug(
        "PondListPageLogic -loadMorePonds",
        "Reached max pages: $totalPages",
      );
      return;
    }

    final nextPage = lastFetchedPage + 1;
    Logger.debug("PondListPageLogic - loadMorePonds", "Loading page $nextPage");

    final success = await _getPondList(nextPage);
    if (success) {
      lastFetchedPage = nextPage;
    }
  }

  // ===================== API =======================

  Future<bool> _getAvailableProvinceList() async {
    final orgId = await getOrganizationId();
    isFetchingAvailableProvinces = true;
    safeNotifyListeners();

    try {
      final params = {"organization_id": orgId};

      Logger.debug(
        "PondListPageLogic -_getAvailableProvinceList",
        "Fetching with params: $params",
      );

      final response = await RequestHelper.mainProcess(
        processName: "get_available_province_list",
        params: params,
      );

      final errorCode = response['error_code'];
      final payload = response['payload'];

      if (response["status"] != "success" || int.parse(errorCode) != 000) {
        Logger.debug(
          "_getAvailableProvinceList",
          "Error: ${response['error_message']}",
        );
        return false;
      }

      availableProvincies = List<Map<String, dynamic>>.from(
        payload['province_list'],
      );
      safeNotifyListeners();
      return true;
    } catch (e) {
      Logger.debug("_getAvailableProvinceList", "Exception: $e");
      return false;
    } finally {
      isFetchingAvailableProvinces = false;
      safeNotifyListeners();
    }
  }

  Future<bool> _getAvailableCityList() async {
    final orgId = await getOrganizationId();

    if (provinceFilter == null || orgId <= 0) return false;

    isFerchingAvailableCities = true;
    safeNotifyListeners();

    try {
      final params = {"organization_id": orgId, "province_id": provinceFilter};

      Logger.debug(
        "PondListPageLogic - _getAvailableCityList",
        "Fetching with params: $params",
      );

      final response = await RequestHelper.mainProcess(
        processName: "get_available_city_list",
        params: params,
      );

      final errorCode = response['error_code'];
      final payload = response['payload'];

      if (response["status"] != "success" || int.parse(errorCode) != 000) {
        Logger.debug(
          "_getAvailableCityList",
          "Error: ${response['error_message']}",
        );
        return false;
      }

      availableCities = List<Map<String, dynamic>>.from(payload['city_list']);
      safeNotifyListeners();
      return true;
    } catch (e) {
      Logger.debug(
        "PondListPageLogic - _getAvailableCityList",
        "Exception: $e",
      );
      return false;
    } finally {
      isFerchingAvailableCities = false;
      safeNotifyListeners();
    }
  }

  Future<bool> _getPondList(int pageNumber) async {
    final orgId = await getOrganizationId();

    if (isFetchingponds || orgId <= 0) return false;

    isFetchingponds = true;
    safeNotifyListeners();

    try {
      final params = {
        "filter": filter,
        "order_by": orderBy,
        "sort_type": sortType,
        "page_number": pageNumber,
        "page_size": pageSize,
        "province_id": provinceFilter,
        "city_id": cityFilter,
        "organization_id": orgId,
      };

      Logger.debug(
        "PondListPageLogic -_getPondList",
        "Fetching ponds with params: $params",
      );

      final response = await RequestHelper.mainProcess(
        processName: "get_pond_list",
        params: params,
      );

      Logger.debug("PondListPageLogic -_getPondList", "Response: $response");

      final errorCode = response['error_code'];
      final payload = response['payload'];

      if (response["status"] != "success" || int.parse(errorCode) != 000) {
        Logger.debug(
          "PondListPageLogic - _getPondList",
          "Error: ${response['error_message']}",
        );
        return false;
      }

      /*  Process - ✅ Response: {error_code: 000000, error_message: , payload: {
      
      
      
      organization_id: 1, pond_list: [{pond_id: 11, pond_name: Kolam K, pond_feed_status: 0, last_activity_timestamp: 0, pond_feed_capacity_weight: 0, pond_current_feed_weight: 0, last_sensor_timestamp: 0, tempertaure: 0, ph: 0}, {pond_id: 17, pond_name: Kolam Q, pond_feed_status: 0, last_activity_timestamp: 0, pond_feed_capacity_weight: 0, pond_current_feed_weight: 0, last_sensor_timestamp: 0, tempertaure: 0, ph: 0}, {pond_id: 12, pond_name: Kolam L, pond_feed_status: 0, last_activity_timestamp: 0, pond_feed_capacity_weight: 0, pond_current_feed_weight: 0, last_sensor_timestamp: 0, tempertaure: 0, ph: 0}, {pond_id: 10, pond_name: Kolam J, pond_feed_status: 0, last_activity_timestamp: 0, pond_feed_capacity_weight: 0, pond_current_feed_weight: 0, last_sensor_timestamp: 0, tempertaure: 0, ph: 0}, {pond_id: 18, pond_name: Kolam R, pond_feed_status: 0, last_activity_timestamp: 0, pond_feed_cap
I/flutter (21761): [2025-08-03 19:57:43.832] - DigiFloc - DEBUG - 0.2.1 - _getPondList - Response: {error_code: 000000, error_message: , payload: {organization_id: 1, pond_list: [{pond_id: 11, pond_name: Kolam K, pond_feed_status: 0, last_activity_timestamp: 0, pond_feed_capacity_weight: 0, pond_current_feed_weight: 0, last_sensor_timestamp: 0, tempertaure: 0, ph: 0}, {pond_id: 17, pond_name: Kolam Q, pond_feed_status: 0, last_activity_timestamp: 0, pond_feed_capacity_weight: 0, pond_current_feed_weight: 0, last_sensor_timestamp: 0, tempertaure: 0, ph: 0}, {pond_id: 12, pond_name: Kolam L, pond_feed_status: 0, last_activity_timestamp: 0, pond_feed_capacity_weight: 0, pond_current_feed_weight: 0, last_sensor_timestamp: 0, tempertaure: 0, ph: 0}, {pond_id: 10, pond_name: Kolam J, pond_feed_status: 0, last_activity_timestamp: 0, pond_feed_capacity_weight: 0, pond_current_feed_weight: 0, last_sensor_timestamp: 0, tempertaure: 0, ph: 0}, {pond_id: 18, pond_name: Kolam R, pond_feed_status: 0, last_activity_timestamp: 0, pond_feed_ca
I/flutter (21761): [2025-08-03 19:57:43.832] - DigiFloc - DEBUG - 0.2.1 - _getPondList - Page 1 loaded. Total pages: 3 */

      totalData = payload["total_data"];
      final List newPonds = payload["pond_list"] ?? [];

      for (var pond in newPonds) {
        if (!ponds.any((d) => d['pond_id'] == pond['pond_id'])) {
          ponds.add(Map<String, dynamic>.from(pond));
        }
      }

      totalPages = (payload["total_data"] / pageSize).ceil();
      currentPage = pageNumber;

      Logger.debug(
        "PondListPageLogic - _getPondList",
        "Page $pageNumber loaded. Total pages: $totalPages",
      );
      safeNotifyListeners();
      return true;
    } catch (e) {
      Logger.debug("PondListPageLogic - _getPondList", "Exception: $e");
      return false;
    } finally {
      isFetchingponds = false;
    }
  }
}