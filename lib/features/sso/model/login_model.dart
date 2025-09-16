/// Model untuk step 1: Login
class LoginModel {
  String usernameLogin;
  String halfNonce;
  String fullNonce;
  String salt;

  LoginModel({
    this.usernameLogin = "",
    this.halfNonce = "",
    this.fullNonce = "",
    this.salt = "",
  });

  Map<String, dynamic> toJson() {
    return {
      "username": usernameLogin,
      "half_nonce": halfNonce,
      "full_nonce": fullNonce,
      "salt": salt,
    };
  }
}
