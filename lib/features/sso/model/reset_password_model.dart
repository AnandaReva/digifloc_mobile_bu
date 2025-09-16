class ResetPasswordModel {
  bool isLoading;
  String emailError;
  int? expireTime;
  String? resetToken; 
  ResetPasswordModel({
    this.isLoading = false,
    this.emailError = "",
    this.expireTime,
    this.resetToken,
  });

  ResetPasswordModel copyWith({
    bool? isLoading,
    String? emailError,
    int? expireTime,
    String? resetToken,
  }) {
    return ResetPasswordModel(
      isLoading: isLoading ?? this.isLoading,
      emailError: emailError ?? this.emailError,
      expireTime: expireTime ?? this.expireTime,
      resetToken: resetToken ?? this.resetToken,
    );
  }
}
