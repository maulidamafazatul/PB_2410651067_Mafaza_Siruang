// Status login sederhana (disimpan di memori, hilang saat aplikasi ditutup).
// Pengguna yang belum login dianggap Tamu.
class UserSession {
  static String? _nim;

  static bool get isLoggedIn => _nim != null;
  static String? get nim => _nim;

  static void login(String nim) {
    _nim = nim;
  }

  static void logout() {
    _nim = null;
  }
}