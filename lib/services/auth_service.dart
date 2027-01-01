import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_profile.dart';

abstract interface class AuthService {
  Future<UserProfile?> currentProfile();
  Future<UserProfile> register({
    required String name,
    required String email,
    required String password,
  });
  Future<UserProfile> signIn({
    required String email,
    required String password,
  });
  Future<UserProfile> updateName(UserProfile profile, String name);
  Future<void> signOut();
  Stream<UserProfile?> authStateChanges();
}

class SupabaseAuthService implements AuthService {
  SupabaseAuthService([SupabaseClient? client]) : _providedClient = client;

  final SupabaseClient? _providedClient;
  SupabaseClient get _client => _providedClient ?? Supabase.instance.client;

  Future<UserProfile> _resolveProfileForUser(
    User user, {
    String? emailOverride,
  }) async {
    final resolvedEmail = emailOverride ?? user.email ?? '';

    try {
      final data = await _client
          .from('profiles')
          .select('id, name, created_at')
          .eq('id', user.id)
          .maybeSingle();

      if (data != null) {
        return UserProfile(
          id: data['id']?.toString() ?? user.id,
          name: data['name']?.toString() ?? user.userMetadata?['name']?.toString() ?? '',
          email: resolvedEmail,
          createdAt: data['created_at']?.toString() ?? user.createdAt,
        );
      }
    } catch (_) {
      // Fallback to auth metadata when profile table lookup fails.
    }

    final metaName = user.userMetadata?['name']?.toString();
    final emailPrefix = (emailOverride ?? user.email)?.split('@').first;
    final fallbackName = (metaName != null && metaName.isNotEmpty)
        ? metaName
        : (emailPrefix ?? 'Pengguna');

    return UserProfile(
      id: user.id,
      name: fallbackName,
      email: resolvedEmail,
      createdAt: user.createdAt,
    );
  }

  @override
  Future<UserProfile?> currentProfile() async {
    final session = _client.auth.currentSession;
    final user = _client.auth.currentUser ?? session?.user;
    if (user == null) return null;

    return _resolveProfileForUser(user);
  }

  @override
  Future<UserProfile> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim().toLowerCase();

    final response = await _client.auth.signUp(
      email: trimmedEmail,
      password: password,
      data: <String, dynamic>{'name': trimmedName},
    );

    final user = response.user;
    if (user == null) {
      throw const AuthException('Pendaftaran gagal. Pengguna tidak terbuat.');
    }
    // Saat konfirmasi email aktif, server membuat akun tanpa sesi. Tanpa sesi
    // pengguna belum boleh dianggap login karena seluruh RPC akan ditolak.
    if (response.session == null) {
      throw const AuthException(
        'Periksa email Anda dan buka tautan konfirmasi, lalu masuk dengan akun tersebut.',
      );
    }

    return UserProfile(
      id: user.id,
      name: trimmedName,
      email: trimmedEmail,
      createdAt: user.createdAt,
    );
  }

  @override
  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim().toLowerCase();
    final response = await _client.auth.signInWithPassword(
      email: trimmedEmail,
      password: password,
    );

    final user = response.user;
    if (user == null) {
      throw const AuthException('Autentikasi gagal.');
    }

    return _resolveProfileForUser(user, emailOverride: trimmedEmail);
  }

  @override
  Future<UserProfile> updateName(UserProfile profile, String name) async {
    final trimmedName = name.trim();
    await _client
        .from('profiles')
        .update(<String, dynamic>{'name': trimmedName})
        .eq('id', profile.id);

    try {
      await _client.auth.updateUser(
        UserAttributes(data: <String, dynamic>{'name': trimmedName}),
      );
    } catch (_) {
      // Non-fatal if metadata update fails
    }

    return profile.copyWith(name: trimmedName);
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  @override
  Stream<UserProfile?> authStateChanges() {
    return _client.auth.onAuthStateChange.asyncMap((event) async {
      final user = event.session?.user;
      if (user == null) return null;
      return currentProfile();
    });
  }
}
