import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rooveylearn/core/utils/app_error_mapper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('AppErrorMapper - PostgrestException', () {
    test('maps 42501 RLS violation', () {
      const exception = PostgrestException(
        message: 'new row violates row-level security policy',
        code: '42501',
      );
      expect(
        AppErrorMapper.toUserMessage(exception),
        contains('Akses ditolak'),
      );
    });

    test('maps P0001 sequential module violation', () {
      const exception = PostgrestException(
        message:
            'Alur belajar bertahap: Anda harus menyelesaikan modul sebelumnya (Modul 1) terlebih dahulu.',
        code: 'P0001',
      );
      expect(
        AppErrorMapper.toUserMessage(exception),
        contains('Alur belajar bertahap'),
      );
    });

    test('maps P0001 certificate prerequisite violation', () {
      const exception = PostgrestException(
        message:
            'Syarat belum terpenuhi: Anda baru menyelesaikan 3 dari 5 modul pembelajaran wajib.',
        code: 'P0001',
      );
      expect(
        AppErrorMapper.toUserMessage(exception),
        contains('Syarat belum terpenuhi'),
      );
    });

    test('maps P0001 when the failure is the 80% threshold', () {
      const exception = PostgrestException(
        message: 'Nilai minimal 80% belum tercapai.',
        code: 'P0001',
      );
      expect(
        AppErrorMapper.toUserMessage(exception),
        contains('80%'),
      );
    });

    test('maps P0001 with empty message to a generic prerequisite message', () {
      const exception = PostgrestException(message: '', code: 'P0001');
      expect(
        AppErrorMapper.toUserMessage(exception),
        contains('Persyaratan belajar'),
      );
    });

    test('maps P0002 missing content', () {
      const exception = PostgrestException(message: 'missing', code: 'P0002');
      expect(
        AppErrorMapper.toUserMessage(exception),
        contains('tidak ditemukan'),
      );
    });

    test('maps P0003 attempt rate limit', () {
      const exception = PostgrestException(
        message: 'Batas percobaan tercapai',
        code: 'P0003',
      );
      final message = AppErrorMapper.toUserMessage(exception);
      expect(message, contains('Batas percobaan tercapai'));
      expect(message, contains('3 kali dalam 24 jam'));
    });

    test('maps P0004 module quiz prerequisite', () {
      const exception = PostgrestException(
        message:
            'Kuis modul belum lulus: kerjakan kuis Modul 1 dengan nilai minimal 80% terlebih dahulu.',
        code: 'P0004',
      );
      final message = AppErrorMapper.toUserMessage(exception);
      expect(message, contains('Kuis modul belum lulus'));
      expect(message, contains('80%'));
    });

    test('maps P0004 with empty message to a fallback', () {
      const exception = PostgrestException(message: '', code: 'P0004');
      expect(
        AppErrorMapper.toUserMessage(exception),
        contains('Kuis modul belum lulus'),
      );
    });

    test('maps 22023 invalid parameter', () {
      const exception = PostgrestException(message: 'invalid', code: '22023');
      expect(
        AppErrorMapper.toUserMessage(exception),
        contains('tidak valid'),
      );
    });

    test('returns raw message for unknown non-empty codes', () {
      const exception = PostgrestException(
        message: 'Constraint violation on table',
        code: '23503',
      );
      expect(
        AppErrorMapper.toUserMessage(exception),
        'Constraint violation on table',
      );
    });

    test('hides raw SQL syntax errors and exposes the code', () {
      const exception = PostgrestException(
        message: 'syntax error at or near "select"',
        code: '42601',
      );
      expect(
        AppErrorMapper.toUserMessage(exception),
        contains('42601'),
      );
    });

    test('handles null code with unknown fallback', () {
      const exception = PostgrestException(message: '');
      expect(
        AppErrorMapper.toUserMessage(exception),
        contains('UNKNOWN'),
      );
    });
  });

  group('AppErrorMapper - AuthException', () {
    test('maps invalid credentials and unconfirmed email', () {
      expect(
        AppErrorMapper.toUserMessage(
          const AuthException('Invalid login credentials'),
        ),
        contains('Email atau kata sandi tidak cocok'),
      );
      const unconfirmed = AuthException('Email not confirmed');
      expect(
        AppErrorMapper.toUserMessage(unconfirmed),
        contains('Email belum dikonfirmasi'),
      );
    });

    test('maps network failures wrapped by gotrue to connectivity message', () {
      expect(
        AppErrorMapper.toUserMessage(
          AuthRetryableFetchException(
            message: 'ClientException with SocketException: Connection refused',
          ),
        ),
        contains('Gagal terhubung ke server'),
      );
    });

    test('maps already registered email', () {
      expect(
        AppErrorMapper.toUserMessage(
          const AuthException('User already registered'),
        ),
        contains('sudah terdaftar'),
      );
      expect(
        AppErrorMapper.toUserMessage(
          const AuthException('Email already in use'),
        ),
        contains('sudah terdaftar'),
      );
    });

    test('maps short password', () {
      expect(
        AppErrorMapper.toUserMessage(
          const AuthException('Password should be at least 6 characters'),
        ),
        contains('minimal terdiri dari 6 karakter'),
      );
      expect(
        AppErrorMapper.toUserMessage(
          const AuthException('password is too short'),
        ),
        contains('minimal terdiri dari 6 karakter'),
      );
    });

    test('maps invalid email format', () {
      expect(
        AppErrorMapper.toUserMessage(
          const AuthException('Invalid valid email format'),
        ),
        contains('email tidak valid'),
      );
    });

    test('passes through unknown auth messages and falls back when empty', () {
      expect(
        AppErrorMapper.toUserMessage(
          const AuthException('Something unexpected'),
        ),
        'Something unexpected',
      );
      expect(
        AppErrorMapper.toUserMessage(const AuthException('')),
        contains('Gagal melakukan proses autentikasi'),
      );
    });
  });

  group('AppErrorMapper - connectivity and generic errors', () {
    test('maps SocketException and TimeoutException', () {
      expect(
        AppErrorMapper.toUserMessage(const SocketException('Failed host lookup')),
        contains('Periksa koneksi internet'),
      );
      expect(
        AppErrorMapper.toUserMessage(TimeoutException('timeout')),
        contains('Periksa koneksi internet'),
      );
    });

    test('maps string-encoded client/connection errors', () {
      expect(
        AppErrorMapper.toUserMessage(Exception('ClientException: failed')),
        contains('Periksa koneksi internet'),
      );
      expect(
        AppErrorMapper.toUserMessage(Exception('Connection refused')),
        contains('Periksa koneksi internet'),
      );
    });

    test('strips the Exception prefix from plain exceptions', () {
      expect(
        AppErrorMapper.toUserMessage(Exception('Pesan khusus')),
        'Pesan khusus',
      );
    });

    test('falls back to a generic system message', () {
      expect(
        AppErrorMapper.toUserMessage(StateError('unknown')),
        contains('Terjadi kendala pada sistem'),
      );
    });
  });
}
