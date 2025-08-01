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

class PondPageUI extends StatelessWidget {
  const PondPageUI({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PondPageLogic()..init(),
      child: Scaffold(
        appBar: AppBarUI(),
        body: const Padding(
          padding: EdgeInsets.all(16),
          child: _HomePageContent(),
        ),
      ),
    );
  }
}

class _HomePageContent extends StatelessWidget {
  const _HomePageContent();

  @override
  Widget build(BuildContext context) {
    final logic = Provider.of<PondPageLogic>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ===================== Controls =====================
        Row(
          children: [
            IconButton(
              onPressed: logic._toHomePage,
              icon: const Icon(Icons.arrow_back),
            ),
            SizedBox(height: 10),
            Expanded(
              child: DropdownButtonFormField<String>(
                value: logic.orderBy,
                decoration: const InputDecoration(labelText: 'Pengurutan'),
                items: const [
                  DropdownMenuItem(
                    value: 'last_tstamp',
                    child: Text('Waktu terakhir'),
                  ),
                  DropdownMenuItem(
                    value: 'create_tstamp',
                    child: Text('Tanggal dibuat'),
                  ),
                  DropdownMenuItem(value: 'name', child: Text('Nama')),
                ],
                onChanged: (val) => logic.updateOrderBy(val ?? 'last_tstamp'),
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
              ),
              tooltip: 'Urutan: ${logic.sortType.toUpperCase()}',
            ),
          ],
        ),
        const SizedBox(height: 10),
        // =================== Province & City ===================
        Row(
          children: [
            // Provinsi
            Expanded(
              child: DropdownButtonFormField<int>(
                value: logic.provinceFilter,
                decoration: const InputDecoration(labelText: 'Provinsi'),
                isExpanded: true,
                items: logic.availableProvincies.map<DropdownMenuItem<int>>((
                  p,
                ) {
                  return DropdownMenuItem<int>(
                    value: p['id'] as int,
                    child: Text(p['name']),
                  );
                }).toList(),
                onChanged: logic.isFetchingAvailableProvinces
                    ? null
                    : (val) {
                        if (val != null) {
                          logic.selectProvince(val);
                        }
                      },
              ),
            ),
            const SizedBox(width: 8),
            // Kota
            Expanded(
              child: DropdownButtonFormField<int>(
                value: logic.cityFilter,
                decoration: const InputDecoration(labelText: 'Kota'),
                isExpanded: true,
                items: logic.availableCities.map<DropdownMenuItem<int>>((c) {
                  return DropdownMenuItem<int>(
                    value: c['id'] as int,
                    child: Text(c['name']),
                  );
                }).toList(),
                onChanged: logic.availableCities.isEmpty
                    ? null
                    : (val) {
                        logic.updateCityFilter(val);
                      },
              ),
            ),
          ],
        ),

        // =================== Search Field ===================
        Row(
          children: [
            Expanded(
              child: TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Search',
                  hintText: 'Masukkan Nama pond',
                  border: OutlineInputBorder(),
                ),
                onChanged: (val) {
                  if (val.length <= 30) {
                    logic.updateFilter(val);
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () => logic.updateFilter(logic.filter),
              icon: const Icon(Icons.search),
              tooltip: 'Cari',
            ),
          ],
        ),
        const SizedBox(height: 16),

        // =================== List ===================
        Expanded(
          child: NotificationListener<ScrollNotification>(
            onNotification: (scrollInfo) {
              if (!logic.isFetchingponds &&
                  scrollInfo.metrics.pixels ==
                      scrollInfo.metrics.maxScrollExtent) {
                logic.loadMorePonds();
              }
              return false;
            },
            child: ListView.builder(
              itemCount: logic.ponds.length,
              itemBuilder: (context, index) {
                final pond = logic.ponds[index];
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    title: Text(pond['name'] ?? '-'),
                    subtitle: Text(
                      "Status: ${pond['status'] == 1 ? 'Aktif' : 'Tidak Aktif'}",
                    ),
                    onTap: () => logic._toPondDetailPage(pond['pond_id']),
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

class PondPageLogic extends ChangeNotifier {
  // ========================== State ==========================
  String filter = "";
  String sortType = "desc"; // 'desc' atau 'asc'
  String orderBy = "last_tstamp"; // Misalnya: 'last_tstamp', 'status'
  int? provinceFilter;
  int? cityFilter;

  int pageSize = 10;
  int currentPage = 1;
  int totalPages = 0;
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

  // ===================== Public Interface ====================

  void init() async {
    Logger.debug("init", "Initialize PondPageLogic");
    await _getAvailableProvinceList(); // Load provinsi dulu
    _searchPonds();
  }

  void updateSortType(String newSortType) {
    sortType = newSortType;
    Logger.debug("updateSortType", "New sortType: $sortType");
    _searchPonds();
  }

  void updateOrderBy(String newOrderBy) {
    orderBy = newOrderBy;
    Logger.debug("updateOrderBy", "New orderBy: $orderBy");
    _searchPonds();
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
    Logger.debug("updateCityFilter", "City filter updated: $cityFilter");
    _searchPonds();
  }

  void updateFilter(String newFilter) {
    filter = newFilter;
    Logger.debug("updateFilter", "Text filter updated: $filter");
    _searchPonds();
  }

  void resetScroll() {
    Logger.debug("resetScroll", "Resetting scroll & pond data");
    ponds.clear();
    lastFetchedPage = 0;
    currentPage = 1;
    totalPages = 0;
    notifyListeners();
  }

  void _toPondDetailPage(String pondId) {
    final router = GlobalVar.router;
    Logger.debug("_toPondDetailPage", "Navigating to pond ID: $pondId");
    if (router != null) {
      //router.go("/pond");
    } else {
      Logger.debug("_toPondDetailPage", "Router not initialized");
    }
  }

  void _toHomePage() {
    final router = GlobalVar.router;
    Logger.debug("_toHomePage", "Navigating to hoempage");
    if (router != null) {
      router.go("/home-page");
    } else {
      Logger.debug("_toHomePage", "Router not initialized");
    }
  }

  void selectProvince(int selectedId) async {
    provinceFilter = selectedId;
    cityFilter = null; // Reset kota
    availableCities = [];
    notifyListeners();

    Logger.debug("selectProvince", "Selected province id: $provinceFilter");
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

    Logger.error("getOrganizationId", "organization_id not found in user_data");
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
      Logger.debug("loadMorePonds", "Still fetching, skipping");
      return;
    }

    // Perbaiki logika paginasi
    if (totalPages > 0 && lastFetchedPage >= totalPages) {
      Logger.debug("loadMorePonds", "Reached max pages: $totalPages");
      return;
    }

    final nextPage = lastFetchedPage + 1;
    Logger.debug("loadMorePonds", "Loading page $nextPage");

    final success = await _getPondList(nextPage);
    if (success) {
      lastFetchedPage = nextPage;
    }
  }

  // ===================== API =======================

  Future<bool> _getAvailableProvinceList() async {
    final orgId = await getOrganizationId();
    isFetchingAvailableProvinces = true;
    notifyListeners();

    try {
      final params = {"organization_id": orgId};

      Logger.debug(
        "_getAvailableProvinceList",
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
      notifyListeners();
      return true;
    } catch (e) {
      Logger.debug("_getAvailableProvinceList", "Exception: $e");
      return false;
    } finally {
      isFetchingAvailableProvinces = false;
      notifyListeners();
    }
  }

  Future<bool> _getAvailableCityList() async {
    final orgId = await getOrganizationId();

    if (provinceFilter == null || orgId <= 0) return false;

    isFerchingAvailableCities = true;
    notifyListeners();

    try {
      final params = {"organization_id": orgId, "province_id": provinceFilter};

      Logger.debug("_getAvailableCityList", "Fetching with params: $params");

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
      notifyListeners();
      return true;
    } catch (e) {
      Logger.debug("_getAvailableCityList", "Exception: $e");
      return false;
    } finally {
      isFerchingAvailableCities = false;
      notifyListeners();
    }
  }

  Future<bool> _getPondList(int pageNumber) async {
    final orgId = await getOrganizationId();

    if (isFetchingponds || orgId <= 0) return false;

    isFetchingponds = true;
    notifyListeners();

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

      Logger.debug("_getPondList", "Fetching ponds with params: $params");

      final response = await RequestHelper.mainProcess(
        processName: "get_pond_list",
        params: params,
      );

      Logger.debug("_getPondList", "Response: $response");

      final errorCode = response['error_code'];
      final payload = response['payload'];

      if (response["status"] != "success" || int.parse(errorCode) != 000) {
        Logger.debug("_getPondList", "Error: ${response['error_message']}");
        return false;
      }

      final List newPonds = payload["pond_list"] ?? [];

      for (var pond in newPonds) {
        if (!ponds.any((d) => d['pond_id'] == pond['pond_id'])) {
          ponds.add(Map<String, dynamic>.from(pond));
        }
      }

      totalPages = (payload["total_data"] / pageSize).ceil();
      currentPage = pageNumber;

      Logger.debug(
        "_getPondList",
        "Page $pageNumber loaded. Total pages: $totalPages",
      );
      notifyListeners();
      return true;
    } catch (e) {
      Logger.debug("_getPondList", "Exception: $e");
      return false;
    } finally {
      isFetchingponds = false;
    }
  }
}
