import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:digifloc_mobile_service/features/pond/pond_list/models/pond_list.dart';

class PondListPageLogic extends ChangeNotifier {
  PondList state = PondList();
  Timer? _pollingTimer;

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  void safeNotify() {
    try {
      notifyListeners();
    } catch (_) {}
  }

  void updateSortType(String sortType) {
    state = state.copyWith(sortType: sortType);
    safeNotify();
    _searchPonds();
  }

  void updateOrderBy(String orderBy) {
    state = state.copyWith(orderBy: orderBy);
    safeNotify();
    _searchPonds();
  }

  void updateFilter(String filter) {
    state = state.copyWith(filter: filter);
    safeNotify();
    // optional: langsung search
  }

  /// contoh search ponds
  Future<void> _searchPonds() async {
    state = state.copyWith(currentPage: 1, ponds: []);
    safeNotify();
    await loadMorePonds();
  }

  Future<void> loadMorePonds() async {
    if (state.isFetchingPonds) return;

    final nextPage = state.lastFetchedPage + 1;
    state = state.copyWith(isFetchingPonds: true);
    safeNotify();

    // TODO: panggil API
    await Future.delayed(Duration(milliseconds: 500));
    final newPonds = List.generate(5, (i) => {"id": i, "name": "Pond $i"});

    state = state.copyWith(
      isFetchingPonds: false,
      ponds: [...state.ponds, ...newPonds],
      lastFetchedPage: nextPage,
    );
    safeNotify();
  }
}
