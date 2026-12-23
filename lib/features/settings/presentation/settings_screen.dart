import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_svg_icon.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/user_avatar.dart';
import '../../../core/theme/theme_provider.dart';
import '../../categories/presentation/category_master_screen.dart';
import '../../categories/presentation/category_provider.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../transactions/presentation/import_transactions_screen.dart';
import '../../transactions/presentation/transaction_provider.dart';
import 'profile_provider.dart';
import 'profile_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final version = context.watch<PackageInfo?>()?.version;
    final provider = context.watch<ProfileProvider>();
    final authProvider = context.watch<AuthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final profile = provider.profile;
    final isDarkMode =
        themeProvider.themeMode == ThemeMode.dark ||
        (themeProvider.themeMode == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          Card(
            margin: const EdgeInsets.all(AppSpacing.lg),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  UserAvatar(
                    displayName: profile.displayName,
                    photoBase64: profile.photoBase64,
                    photoUrl: profile.photoUrl,
                    radius: 32,
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.displayName.trim().isEmpty
                              ? 'Pengguna'
                              : profile.displayName,
                          style: theme.textTheme.titleMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (profile.email.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            profile.email,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (provider.isLoading) const LinearProgressIndicator(),
          if (provider.errorMessage case final error?)
            Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.xl,
                right: AppSpacing.xl,
                bottom: AppSpacing.md,
              ),
              child: Text(
                error,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          const Divider(height: 1),
          const Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.xs,
            ),
            child: SectionHeader(title: 'Preferensi'),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Mode gelap'),
            subtitle: const Text('Gunakan tema gelap di aplikasi'),
            value: isDarkMode,
            onChanged: themeProvider.setDarkMode,
          ),
          _SettingsMenuItem(
            icon: const AppSvgIcon(asset: AppIcons.profile),
            title: 'Profil',
            onTap: () => _openProfile(context, provider),
          ),
          _SettingsMenuItem(
            icon: const AppSvgIcon(asset: AppIcons.category),
            title: 'Master Kategori',
            onTap: () =>
                _openCategoryMaster(context, context.read<CategoryProvider>()),
          ),
          _SettingsMenuItem(
            icon: const AppSvgIcon(asset: AppIcons.import),
            title: 'Impor Transaksi',
            onTap: () => _openTransactionImport(
              context,
              context.read<TransactionProvider>(),
            ),
          ),
          _SettingsMenuItem(
            icon: AppSvgIcon(
              asset: AppIcons.logout,
              color: theme.colorScheme.error,
            ),
            title: 'Keluar',
            color: theme.colorScheme.error,
            onTap: () => _confirmSignOut(context),
          ),
          if (authProvider.errorMessage case final error?)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(
                error,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Text(
              version == null || version.isEmpty
                  ? 'Spendly'
                  : 'Spendly $version',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openProfile(
    BuildContext context,
    ProfileProvider provider,
  ) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ChangeNotifierProvider<ProfileProvider>.value(
          value: provider,
          child: const ProfileScreen(),
        ),
      ),
    );
  }

  Future<void> _openCategoryMaster(
    BuildContext context,
    CategoryProvider provider,
  ) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ChangeNotifierProvider<CategoryProvider>.value(
          value: provider,
          child: const CategoryMasterScreen(),
        ),
      ),
    );
  }

  Future<void> _openTransactionImport(
    BuildContext context,
    TransactionProvider provider,
  ) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ChangeNotifierProvider<TransactionProvider>.value(
          value: provider,
          child: const ImportTransactionsScreen(),
        ),
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => const ConfirmDialog(
        title: 'Keluar dari akun?',
        message: 'Anda perlu masuk kembali untuk menggunakan aplikasi.',
        confirmLabel: 'Keluar',
      ),
    );
    if (!context.mounted || confirmed != true) return;
    await context.read<AuthProvider>().signOut();
  }
}

class _SettingsMenuItem extends StatelessWidget {
  const _SettingsMenuItem({
    required this.icon,
    required this.title,
    this.color,
    this.onTap,
  });

  final Widget icon;
  final String title;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: icon,
      title: Text(title, style: color == null ? null : TextStyle(color: color)),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
