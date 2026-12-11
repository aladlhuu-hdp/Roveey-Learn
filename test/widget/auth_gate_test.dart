import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rooveylearn/widgets/auth/auth_gate.dart';

void main() {
  group('AuthGate', () {
    testWidgets('renders the child when authenticated', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AuthGate(
              isAuthenticated: true,
              child: Text('Konten Pengguna Terautentikasi'),
            ),
          ),
        ),
      );

      expect(find.text('Konten Pengguna Terautentikasi'), findsOneWidget);
      expect(find.text('Masuk untuk Menyimpan Progres'), findsNothing);
    });

    testWidgets('renders the login prompt for guests', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AuthGate(
              isAuthenticated: false,
              featureName: 'Sertifikat',
              child: Text('Konten Pengguna Terautentikasi'),
            ),
          ),
        ),
      );

      expect(find.text('Konten Pengguna Terautentikasi'), findsNothing);
      expect(find.text('Masuk untuk Menyimpan Progres'), findsOneWidget);
      expect(find.text('Masuk ke Akun'), findsOneWidget);
      expect(find.text('Daftar Akun Baru'), findsOneWidget);
      expect(find.textContaining('Sertifikat'), findsWidgets);
    });

    testWidgets('honours a custom guest fallback', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AuthGate(
              isAuthenticated: false,
              guestFallback: Text('Fallback Khusus'),
              child: Text('Konten Pengguna Terautentikasi'),
            ),
          ),
        ),
      );

      expect(find.text('Fallback Khusus'), findsOneWidget);
      expect(find.text('Masuk untuk Menyimpan Progres'), findsNothing);
    });
  });

  group('GuestBanner', () {
    testWidgets('shows warning copy and login action', (tester) async {
      var loginTapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GuestBanner(onLogin: () => loginTapped = true),
          ),
        ),
      );

      expect(
        find.text('Mode Tamu: Progres Tidak Tersimpan'),
        findsOneWidget,
      );
      await tester.tap(find.text('Masuk'));
      await tester.pump();
      expect(loginTapped, isTrue);
    });
  });

  group('RequireLogin.guard', () {
    testWidgets('blocks guests and shows the login modal', (tester) async {
      var actionTriggered = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () {
                  RequireLogin.guard(
                    ctx,
                    isAuthenticated: false,
                    featureName: 'Kuis Evaluasi',
                    onAuthenticatedAction: () => actionTriggered = true,
                  );
                },
                child: const Text('Buka Kuis'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka Kuis'));
      await tester.pumpAndSettle();

      expect(actionTriggered, isFalse);
      expect(find.text('Masuk untuk Menyimpan Progres'), findsOneWidget);
      expect(find.text('Masuk ke Akun'), findsOneWidget);
    });

    testWidgets('executes the action directly when authenticated',
        (tester) async {
      var actionTriggered = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () {
                  RequireLogin.guard(
                    ctx,
                    isAuthenticated: true,
                    featureName: 'Kuis Evaluasi',
                    onAuthenticatedAction: () => actionTriggered = true,
                  );
                },
                child: const Text('Buka Kuis'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka Kuis'));
      await tester.pumpAndSettle();

      expect(actionTriggered, isTrue);
      expect(find.text('Masuk untuk Menyimpan Progres'), findsNothing);
    });
  });
}
