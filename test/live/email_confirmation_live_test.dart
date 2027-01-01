@Tags(<String>['live'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rooveylearn/core/utils/app_error_mapper.dart';
import 'package:rooveylearn/main.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'live_backend.dart';

/// URL Mailpit dari backend dengan `enable_confirmations = true`.
const String _mailpitUrl = String.fromEnvironment('MAILPIT_URL');
const String _password = 'RahasiaUji123';

Future<String> _getBody(HttpClient http, Uri uri) async {
  final response = await (await http.getUrl(uri)).close();
  return response.transform(utf8.decoder).join();
}

Future<Object> _errorOf(Future<Object?> future) async {
  try {
    await future;
  } catch (e) {
    return e;
  }
  fail('Seharusnya gagal.');
}

void main() {
  final skip = LiveBackend.skipReason ??
      (_mailpitUrl.isEmpty ? 'MAILPIT_URL belum diisi (backend konfirmasi email).' : null);

  test('akun baru wajib konfirmasi email sebelum dianggap masuk', () async {
    final client = LiveBackend.newClient();
    addTearDown(client.dispose);
    final auth = SupabaseAuthService(client);
    final email = LiveBackend.uniqueEmail('confirm');

    final pending = await _errorOf(
      auth.register(name: 'Calon Peserta', email: email, password: _password),
    );
    expect(pending, isA<AuthException>());
    expect(AppErrorMapper.toUserMessage(pending), contains('tautan konfirmasi'));
    expect(await auth.currentProfile(), isNull);

    final unconfirmed = await _errorOf(auth.signIn(email: email, password: _password));
    expect(AppErrorMapper.toUserMessage(unconfirmed), contains('belum dikonfirmasi'));

    // Buka tautan konfirmasi dari email yang benar-benar terkirim ke Mailpit.
    final http = HttpClient();
    addTearDown(http.close);
    final search = Uri.parse('$_mailpitUrl/api/v1/search')
        .replace(queryParameters: <String, String>{'query': 'to:$email'});
    final messages = (jsonDecode(await _getBody(http, search)) as Map)['messages'] as List;
    expect(messages, hasLength(1));
    final id = (messages.single as Map)['ID'];
    final mail =
        jsonDecode(await _getBody(http, Uri.parse('$_mailpitUrl/api/v1/message/$id'))) as Map;
    final link = RegExp(r'https?://[^\s"<>)]+/auth/v1/verify[^\s"<>)]+')
        .firstMatch(mail['Text'] as String)!
        .group(0)!
        .replaceAll('&amp;', '&');
    final request = await http.getUrl(Uri.parse(link))
      ..followRedirects = false;
    expect((await request.close()).statusCode, anyOf(302, 303));

    final profile = await auth.signIn(email: email, password: _password);
    expect(profile.name, 'Calon Peserta');
  }, skip: skip);
}
