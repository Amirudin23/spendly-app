import 'package:intl/intl.dart';

final NumberFormat _rupiahNumberFormat = NumberFormat.decimalPattern('id_ID');

String formatRupiah(int amount) => 'Rp ${_rupiahNumberFormat.format(amount)}';
