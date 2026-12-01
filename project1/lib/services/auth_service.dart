// Login SIMULASI untuk pembelajaran, bukan autentikasi produksi.
// Akun di bawah adalah akun uji (dummy), bukan akun nyata.
class AuthService {
  static const String _dummyId = '12345678';
  static const String _dummyPassword = 'siruang123';

  Future<bool> login({
    required String nim,
    required String password,
  }) async {
    // Jeda 1 detik untuk mensimulasikan proses ke server.
    await Future.delayed(const Duration(seconds: 1));
    return nim == _dummyId && password == _dummyPassword;
  }
}