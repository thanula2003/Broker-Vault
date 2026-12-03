import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/theme/app_colors.dart';
import '../../data/repositories/property_repository.dart';
import '../../l10n/l10n_ext.dart';
import '../../services/auth_service.dart';
import '../../services/media_service.dart';
import '../../state/data_changes.dart';
import '../../state/locale_controller.dart';
import '../../widgets/language_selector.dart';
import '../../widgets/common.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.user});
  final User user;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int? _count;
  int? _bytes;
  late final DataChanges _changes;

  @override
  void initState() {
    super.initState();
    _changes = context.read<DataChanges>()..addListener(_loadStats);
    _loadStats();
  }

  @override
  void dispose() {
    _changes.removeListener(_loadStats);
    super.dispose();
  }

  Future<void> _loadStats() async {
    final count = await context.read<PropertyRepository>().count(widget.user.uid);
    final bytes = await MediaService.instance.storageUsedBytes();
    if (mounted) {
      setState(() {
        _count = count;
        _bytes = bytes;
      });
    }
  }

  String _initial(User u) {
    final s = (u.displayName?.trim().isNotEmpty ?? false) ? u.displayName!.trim() : (u.email ?? '?');
    return s.isEmpty ? '?' : s.characters.first.toUpperCase();
  }

  String _size(int? b) {
    if (b == null) return '…';
    if (b < 1024 * 1024) return '${(b / 1024).toStringAsFixed(0)} KB';
    if (b < 1024 * 1024 * 1024) return '${(b / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(b / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  Future<void> _signOut() async {
    final l = context.l10n;
    final ok = await confirmDialog(
      context,
      title: l.signOutTitle,
      message: l.signOutMsg,
      confirmText: l.signOut,
    );
    if (ok) await AuthService.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.user;
    final l = context.l10n;
    final langName = LocaleController.languages[context.watch<LocaleController>().code] ?? '';
    return Scaffold(
      appBar: AppBar(title: Text(l.navProfile)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.gdk, AppColors.glt]),
              borderRadius: BorderRadius.circular(AppColors.radius),
              boxShadow: AppColors.shadowH,
            ),
            child: Row(children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: Colors.white,
                backgroundImage: u.photoURL != null ? NetworkImage(u.photoURL!) : null,
                child: u.photoURL == null
                    ? Text(
                        _initial(u),
                        style: const TextStyle(fontSize: 26, color: AppColors.g, fontWeight: FontWeight.w700),
                      )
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(u.displayName ?? l.broker,
                      style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(u.email ?? '', style: TextStyle(color: Colors.white.withValues(alpha: .85))),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: _stat(Icons.home_work_outlined, l.properties, _count?.toString() ?? '…')),
            const SizedBox(width: 12),
            Expanded(child: _stat(Icons.sd_storage_outlined, l.mediaStorage, _size(_bytes))),
          ]),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.goldp,
              borderRadius: BorderRadius.circular(AppColors.radius),
              border: Border.all(color: AppColors.gold.withValues(alpha: .4)),
            ),
            child: Row(children: [
              const Icon(Icons.cloud_upload_outlined, color: AppColors.gold, size: 30),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    Text(l.cloudBackup, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.txt, fontSize: 15)),
                    Pill(text: l.comingSoon, bg: AppColors.gold, fg: Colors.white),
                  ]),
                  const SizedBox(height: 4),
                  Text(
                    l.cloudMsg,
                    style: const TextStyle(color: AppColors.soft, fontSize: 13),
                  ),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(children: [
              ListTile(
                leading: const Icon(Icons.language_rounded, color: AppColors.g),
                title: Text(l.language),
                subtitle: Text(langName),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => showLanguageSheet(context),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.info_outline_rounded, color: AppColors.g),
                title: Text(l.about),
                subtitle: const Text('${AppConstants.appName} v1.0.0'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.logout_rounded, color: AppColors.danger),
                title: Text(l.signOut, style: const TextStyle(color: AppColors.danger)),
                onTap: _signOut,
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _stat(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppColors.radius),
        border: Border.all(color: AppColors.bdr),
        boxShadow: AppColors.shadow,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: AppColors.g),
        const SizedBox(height: 10),
        Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.txt)),
        Text(label, style: const TextStyle(color: AppColors.soft, fontSize: 13)),
      ]),
    );
  }
}
