# Phase 4 Manual Checklist

Checked items were verified by automated tests on 2027-01-01 against local Supabase and/or the Android 9 emulator. Repeat on the hosted project and a physical device before release.

## Live Supabase

- [x] Sign up with a new email and confirm the confirmation email arrives.
- [x] Log in with valid and invalid credentials; confirm friendly error copy.
- [ ] Session persists after the Android process is killed (verified only for an in-process rebuild).
- [ ] Password reset / unconfirmed email paths show the mapped messages.
- [ ] Progress changes (welcome, topics, modules, quiz, certificate, simulations) persist and reload.
- [x] Certificate is issued once and its ID is stored.
- [ ] Offline behaviour on the device (message verified at service level).

## On-device (Android)

- [ ] Cold start and welcome animation render smoothly.
- [ ] Bottom navigation and back gesture work across all tabs.
- [ ] Module reader and quiz scroll correctly on a small phone.
- [x] Simulations record attempts for an authenticated user.
- [ ] No overflow banners on a real 320dp-wide device.
- [ ] Secure storage / platform channels behave after backgrounding.

## Visual

- [ ] Compare key screens against the design reference.
- [ ] Check tablet/desktop centring of content and auth cards.
