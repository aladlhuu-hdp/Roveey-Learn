# Phase 4 Manual Checklist

Items that cannot be verified with fakes or the headless runner.

## Live Supabase

- [ ] Sign up with a new email and confirm the confirmation email arrives.
- [ ] Log in with valid and invalid credentials; confirm friendly error copy.
- [ ] Session persists after app restart.
- [ ] Password reset / unconfirmed email paths show the mapped messages.
- [ ] Progress changes (welcome, topics, modules, quiz, certificate, simulations) persist and reload.
- [ ] Certificate is issued once and its ID is stored.
- [ ] Offline / timeout behaviour shows the mapped connectivity message.

## On-device (Android)

- [ ] Cold start and welcome animation render smoothly.
- [ ] Bottom navigation and back gesture work across all tabs.
- [ ] Module reader and quiz scroll correctly on a small phone.
- [ ] Simulations record attempts for an authenticated user.
- [ ] No overflow banners on a real 320dp-wide device.
- [ ] Secure storage / platform channels behave after backgrounding.

## Visual

- [ ] Compare key screens against the design reference.
- [ ] Check tablet/desktop centring of content and auth cards.
