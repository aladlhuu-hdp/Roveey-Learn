import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/user_profile.dart';
import '../../widgets/common/note_card.dart';
import 'widgets/profile_identity_card.dart';

class AccountProfileScreen extends StatefulWidget {
  const AccountProfileScreen({
    super.key,
    required this.profile,
    required this.onNameChanged,
    required this.onSignOut,
  });

  final UserProfile profile;
  final Future<UserProfile> Function(String name) onNameChanged;
  final Future<void> Function() onSignOut;

  @override
  State<AccountProfileScreen> createState() => _AccountProfileScreenState();
}

class _AccountProfileScreenState extends State<AccountProfileScreen> {
  late UserProfile _profile = widget.profile;
  bool _isSaving = false;

  Future<void> _editName() async {
    final controller = TextEditingController(text: _profile.name);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ubah nama profil'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Nama lengkap'),
        ),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              if (controller.text.trim().length >= 2) {
                Navigator.pop(context, controller.text.trim());
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || !mounted) return;
    setState(() => _isSaving = true);
    try {
      final profile = await widget.onNameChanged(name);
      if (mounted) setState(() => _profile = profile);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _signOut() async {
    await widget.onSignOut();
    if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
  }

  String _memberSince() => DateFormatter.formatDdMmYyyy(
        _profile.createdAt,
        fallback: 'Tanggal tidak tersedia',
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil saya')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppConstants.maxAuthCardWidth),
          child: ListView(
            padding: const EdgeInsets.all(22),
            children: <Widget>[
              ProfileIdentityCard(
                profile: _profile,
                memberSinceText: _memberSince(),
              ),
              const SizedBox(height: 17),
              OutlinedButton.icon(
                onPressed: _isSaving ? null : _editName,
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Ubah nama'),
              ),
              const SizedBox(height: 8),
              const NoteCard(
                text:
                    'Profil dan progres akun ini tersimpan di server RooveyLearn dan dapat dibuka dari perangkat lain.',
              ),
              const SizedBox(height: 20),
              TextButton.icon(
                onPressed: _isSaving ? null : _signOut,
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Keluar dari akun'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
