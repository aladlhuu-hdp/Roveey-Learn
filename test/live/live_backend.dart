import 'dart:math';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Konfigurasi uji terhadap Supabase sungguhan (bukan fake).
///
/// Nilai diambil dari `--dart-define-from-file`. Tanpa nilai tersebut seluruh
/// live test dilewati sehingga `flutter test` biasa tetap berjalan offline.
class LiveBackend {
  LiveBackend._();

  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const bool allowRemote = bool.fromEnvironment('LIVE_TEST_ALLOW_REMOTE');

  static const Set<String> _localHosts = <String>{'127.0.0.1', 'localhost', '10.0.2.2'};

  /// Alasan skip, atau `null` bila live test boleh berjalan.
  ///
  /// Live test membuat akun dan data uji, sehingga proyek Supabase non-lokal
  /// ditolak kecuali diizinkan secara eksplisit.
  static String? get skipReason {
    if (url.isEmpty || anonKey.isEmpty) {
      return 'SUPABASE_URL / SUPABASE_ANON_KEY belum diisi.';
    }
    if (!allowRemote && !_localHosts.contains(Uri.parse(url).host)) {
      return 'Backend bukan lokal; set LIVE_TEST_ALLOW_REMOTE=true untuk mengizinkan.';
    }
    return null;
  }

  static SupabaseClient newClient() => SupabaseClient(
        url,
        anonKey,
        authOptions: const AuthClientOptions(
          authFlowType: AuthFlowType.implicit,
          autoRefreshToken: false,
        ),
      );

  static String uniqueEmail(String prefix) =>
      '$prefix.${DateTime.now().microsecondsSinceEpoch}'
      '${Random().nextInt(9999)}@rooveylearn.test';
}
