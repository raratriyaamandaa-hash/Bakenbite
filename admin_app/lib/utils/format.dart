import 'package:intl/intl.dart';

final _rupiahFormat =
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);
final _dateFormat = DateFormat('d MMMM yyyy', 'id_ID');
final _dateShortFormat = DateFormat('d MMM', 'id_ID');
final _dateNumFormat = DateFormat('dd/MM/yyyy', 'id_ID');
final _monthShortFormat = DateFormat('MMM', 'id_ID');

String formatRupiah(double value) => _rupiahFormat.format(value);
String formatDate(DateTime date) => _dateFormat.format(date);
String formatDateShort(DateTime date) => _dateShortFormat.format(date);
String formatDateNum(DateTime date) => _dateNumFormat.format(date);
String formatMonthShort(DateTime date) => _monthShortFormat.format(date);

String _two(int n) => n.toString().padLeft(2, '0');

/// Format tanggal yang dikirim ke Laravel: yyyy-MM-dd
String formatApiDate(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
