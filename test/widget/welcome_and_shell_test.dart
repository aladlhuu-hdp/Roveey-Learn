import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rooveylearn/models/user_profile.dart';

import '../helpers/fake_services.dart';
import '../helpers/test_app.dart';

const UserProfile _user = UserProfile(
  id: 'user-001',
  name: 'Budi Pesisir',
  email: 'budi@pesisir.org',
  createdAt: '2026-10-18T00:00:00Z',
);

void main() {
  group('WelcomeScreen', () {
    testWidgets('renders onboarding actions', (tester) async {
      await pumpRooveyLearnApp(tester);

      expect(find.text('ROOVEYLEARN'), findsWidgets);
      expect(find.textContaining('Belajar untuk'), findsOneWidget);
      expect(find.text('Buat akun'), findsOneWidget);
      expect(find.text('Masuk'), findsOneWidget);
      expect(find.text('Jelajah tanpa akun'), findsOneWidget);
    });

    testWidgets('opens the registration form', (tester) async {
      await pumpRooveyLearnApp(tester);

      await tester.tap(find.text('Buat akun'));
      await settleFrames(tester);

      expect(find.text('MULAI PERJALANANMU'), findsOneWidget);
      expect(find.text('Buat akun baru.'), findsOneWidget);
      expect(find.text('Ulangi kata sandi'), findsOneWidget);
    });

    testWidgets('opens the login form', (tester) async {
      await pumpRooveyLearnApp(tester);

      await tester.tap(find.text('Masuk'));
      await settleFrames(tester);

      expect(find.text('AKUN ROOVEYLEARN'), findsOneWidget);
      expect(find.text('Selamat datang\nkembali.'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Kata sandi'), findsOneWidget);
    });
  });

  group('Guest mode', () {
    testWidgets('enters the app shell and shows the guest banner',
        (tester) async {
      await pumpRooveyLearnApp(tester);

      await tester.tap(find.text('Jelajah tanpa akun'));
      await settleFrames(tester);

      expect(find.text('Halo, Penjaga Pesisir'), findsOneWidget);
      expect(
        find.text('Mode Tamu: Progres Tidak Tersimpan'),
        findsOneWidget,
      );
    });

    testWidgets('switches through all four navigation tabs', (tester) async {
      await pumpRooveyLearnApp(tester);
      await tester.tap(find.text('Jelajah tanpa akun'));
      await settleFrames(tester);

      await tester.tap(find.byIcon(Icons.explore_outlined));
      await settleFrames(tester);
      expect(find.text('JELAJAH EKOSISTEM'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.menu_book_outlined));
      await settleFrames(tester);
      expect(find.text('JALUR BELAJAR'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.insights_outlined));
      await settleFrames(tester);
      expect(find.text('PERJALANAN BELAJARMU'), findsOneWidget);
      expect(
        find.text('Masuk untuk Menyimpan Progres'),
        findsOneWidget,
      );

      await tester.tap(find.byIcon(Icons.home_outlined));
      await settleFrames(tester);
      expect(find.text('Halo, Penjaga Pesisir'), findsOneWidget);
    });

    testWidgets('opens the account screen from the profile action',
        (tester) async {
      await pumpRooveyLearnApp(tester);
      await tester.tap(find.text('Jelajah tanpa akun'));
      await settleFrames(tester);

      await tester.tap(find.byIcon(Icons.person_outline_rounded));
      await settleFrames(tester);

      expect(find.text('AKUN ROOVEYLEARN'), findsOneWidget);
    });
  });

  group('Authenticated session', () {
    testWidgets('greets the authenticated user by first name', (tester) async {
      await pumpRooveyLearnApp(
        tester,
        authService: FakeAuthService(initialUser: _user),
        progressService: FakeProgressService(welcomeCompleted: true),
      );

      expect(find.text('Halo, Budi'), findsOneWidget);
      expect(find.text('0/5 Modul'), findsOneWidget);
      expect(
        find.text('Mode Tamu: Progres Tidak Tersimpan'),
        findsNothing,
      );
    });

    testWidgets('signing out leaves the profile screen', (tester) async {
      await pumpRooveyLearnApp(
        tester,
        authService: FakeAuthService(initialUser: _user),
        progressService: FakeProgressService(welcomeCompleted: true),
      );
      await tester.tap(find.byTooltip('Profil'));
      await settleFrames(tester);
      await tester.tap(find.text('Keluar dari akun'));
      await settleFrames(tester, frames: 8);

      expect(find.text('Profil saya'), findsNothing);
      expect(find.text('Halo, Penjaga Pesisir'), findsOneWidget);
    });
  });
}
