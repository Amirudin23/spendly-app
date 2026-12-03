import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'auth_provider.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/spendly.png',
                    height: 112,
                    width: 112,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 16),
                  Text('Spendly', style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  Text(
                    'Catat pemasukan dan pengeluaran dengan mudah.',
                    style: theme.textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  if (authProvider.errorMessage case final error?) ...[
                    Text(
                      error,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                      textAlign: TextAlign.center,
                      semanticsLabel: error,
                    ),
                    const SizedBox(height: 16),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: authProvider.isLoading
                          ? null
                          : () => context.read<AuthProvider>().signIn(),
                      icon: authProvider.isLoading
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.login),
                      label: Text(
                        authProvider.isLoading
                            ? 'Menghubungkan...'
                            : 'Masuk dengan Google',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
