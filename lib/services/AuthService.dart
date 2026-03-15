import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class AuthService extends GetxService {
  static const _tokenKey = "token"; 
  final _box = GetStorage();
  final token = RxnString(); 
  Future<AuthService> init() async {
    token.value = _box.read<String>(_tokenKey)?.trim();
    return this;
  }

  Future<void> saveToken(String newToken) async {
    final clean = newToken.trim();
    await _box.write(_tokenKey, clean);
    token.value = clean;
  }

  Future<void> clearToken() async {
    await _box.remove(_tokenKey);
    token.value = null;
  }

  bool get isLoggedIn => (token.value?.isNotEmpty ?? false);
}
