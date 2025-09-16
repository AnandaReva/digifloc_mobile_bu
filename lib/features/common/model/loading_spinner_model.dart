class LoadingSpinnerModel {
  bool isLoading;

  LoadingSpinnerModel({this.isLoading = false});

  LoadingSpinnerModel copyWith({bool? isLoading}) {
    return LoadingSpinnerModel(
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
