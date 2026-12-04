import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../categories/presentation/category_provider.dart';
import '../../dashboard/presentation/dashboard_provider.dart';
import '../../settings/presentation/profile_provider.dart';
import '../../transactions/presentation/transaction_provider.dart';
import 'auth_provider.dart';
import 'login_screen.dart';
import 'main_shell.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Stream<User?> _authStateChanges;

  @override
  void initState() {
    super.initState();
    _authStateChanges = context.read<AuthProvider>().authStateChanges;
  }

  @override
  Widget build(BuildContext context) {
    final isSigningInOrOut = context.watch<AuthProvider>().isLoading;

    return StreamBuilder<User?>(
      stream: _authStateChanges,
      builder: (context, snapshot) {
        if (isSigningInOrOut ||
            snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: LoadingIndicator());
        }

        if (snapshot.hasError) {
          return const Scaffold(
            body: ErrorState(
              message: 'Status akun tidak dapat dimuat. Silakan buka ulang aplikasi.',
            ),
          );
        }

        final user = snapshot.data;
        if (user == null) return const LoginScreen();

        // Recreate every user-scoped provider when authentication switches UID.
        return MultiProvider(
          key: ValueKey(user.uid),
          providers: [
            ChangeNotifierProvider(
              create: (_) => CategoryProvider(uid: user.uid),
            ),
            ChangeNotifierProvider(
              create: (_) => TransactionProvider(uid: user.uid),
            ),
            ChangeNotifierProvider(
              create: (context) =>
                  DashboardProvider(context.read<TransactionProvider>()),
            ),
            ChangeNotifierProvider(
              create: (_) => ProfileProvider(user: user),
            ),
          ],
          child: const MainShell(),
        );
      },
    );
  }
}
