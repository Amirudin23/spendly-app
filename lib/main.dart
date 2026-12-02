import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const SpendlyApp());
}

class SpendlyApp extends StatelessWidget {
  const SpendlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spendly',
      theme: ThemeData(useMaterial3: true),
      home: const Scaffold(body: SizedBox.expand()),
    );
  }
}
