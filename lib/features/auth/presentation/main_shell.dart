import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/widgets/app_svg_icon.dart';
import '../../dashboard/presentation/dashboard_screen.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../transactions/presentation/transaction_list_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late final _pages = [
    const DashboardScreen(),
    const TransactionListScreen(),
    const SettingsScreen(),
  ];

  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: NavigationBar(
        labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: AppSvgIcon(asset: AppIcons.dashboard),
            selectedIcon: AppSvgIcon(asset: AppIcons.dashboardFilled),
            label: 'Dashboard',
            tooltip: 'Dashboard',
          ),
          NavigationDestination(
            icon: AppSvgIcon(asset: AppIcons.transaction),
            selectedIcon: AppSvgIcon(asset: AppIcons.transactionFilled),
            label: 'Transaksi',
            tooltip: 'Transaksi',
          ),
          NavigationDestination(
            icon: AppSvgIcon(asset: AppIcons.settings),
            selectedIcon: AppSvgIcon(asset: AppIcons.settingsFilled),
            label: 'Pengaturan',
            tooltip: 'Pengaturan',
          ),
        ],
      ),
    );
  }
}
