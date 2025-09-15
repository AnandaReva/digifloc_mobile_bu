import 'package:digifloc_mobile_service/features/common/loading_spinner/model/loading_spinner_model.dart';
import 'package:flutter/material.dart';


class LoadingSpinnerLogic extends ChangeNotifier {
  // --- Singleton instance ---
  static final LoadingSpinnerLogic _instance = LoadingSpinnerLogic._internal();
  LoadingSpinnerLogic._internal();

  static LoadingSpinnerLogic get instance => _instance;

  // --- State ---
  LoadingSpinnerModel _model = LoadingSpinnerModel();
  bool get isLoading => _model.isLoading;

  // --- Static API ---
  static void show() {
    _instance._model = _instance._model.copyWith(isLoading: true);
    _instance.notifyListeners();
  }

  static void hide() {
    _instance._model = _instance._model.copyWith(isLoading: false);
    _instance.notifyListeners();
  }
}
