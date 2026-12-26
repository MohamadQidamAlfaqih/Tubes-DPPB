class ApiConfig {
  // Tempel URL REST API dosen di sini (tanpa slash di akhir)
  static const String baseUrl = 'https://GANTI-DENGAN-URL-API-PUBLIK-KAMU.com/api';
  static const Duration requestTimeout = Duration(seconds: 30);

  // Auth (sesuaikan jika dosen pakai /auth/login atau /api-token)
  static const String loginEndpoint = '/login';
  static const String logoutEndpoint = '/logout';

  // Endpoint CRUD kelompok
  static const String pushUpEndpoint = '/push-ups';
  static const String pullUpEndpoint = '/pull-ups';
  static const String jadwalEndpoint = '/jadwal';
  static const String reminderEndpoint = '/reminders';
  static const String plankSikuEndpoint = '/plank-siku';
  static const String jumpingJackEndpoint = '/jumping-jacks';
}