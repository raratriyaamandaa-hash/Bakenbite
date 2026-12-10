import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/finance_provider.dart';
import '../services/pdf_report.dart';
import '../services/report_data.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  ReportPeriod _period = ReportPeriod.bulanan;
  DateTime _anchor = dateOnly(DateTime.now());
  bool _exporting = false;

  static const _labels = {
    ReportPeriod.harian: 'Harian',
    ReportPeriod.mingguan: 'Mingguan',
    ReportPeriod.bulanan: 'Bulanan',
  };

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _anchor,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() => _anchor = dateOnly(picked));
    }
  }

  Future<void> _export(ReportData data, {required bool preview}) async {
    setState(() => _exporting = true);

    try {
      if (preview) {
        await PdfReport.preview(data);
      } else {
        await PdfReport.share(data);
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal membuat PDF: $e')));
    } finally {
      if (mounted) {
        setState(() => _exporting = false);
      }
    }
  }

  void _openExportSheet(ReportData data) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        decoration: const BoxDecoration(
          color: AppColors.putih,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppColors.garis,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.cream,
                child: Icon(
                  Icons.visibility_outlined,
                  color: AppColors.coklatTua,
                ),
              ),
              title: const Text('Pratinjau / cetak'),
              subtitle: const Text('Lihat hasil PDF sebelum disimpan'),
              onTap: () {
                Navigator.pop(ctx);
                _export(data, preview: true);
              },
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.hijauBg,
                child: Icon(Icons.download_rounded, color: AppColors.hijau),
              ),
              title: const Text('Simpan / bagikan PDF'),
              subtitle: const Text(
                'Unduh file atau kirim lewat WhatsApp, dll.',
              ),
              onTap: () {
                Navigator.pop(ctx);
                _export(data, preview: false);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fin = context.watch<FinanceProvider>();

    final data = ReportData.build(
      period: _period,
      anchor: _anchor,
      sales: fin.sales,
      expenses: fin.expenses,
    );

    final buckets = buildBuckets(
      period: _period,
      anchor: _anchor,
      sales: fin.sales,
      expenses: fin.expenses,
    );

    final maxVal = buckets.fold<double>(
      1,
      (m, b) => math.max(m, math.max(b.income, b.expense)),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan'),
        actions: [
          IconButton(
            tooltip: 'Pilih tanggal',
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: _pickDate,
          ),
          IconButton(
            tooltip: 'Export PDF',
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: _exporting ? null : () => _openExportSheet(data),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<FinanceProvider>().loadAll(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          children: [
            // ===== PILIH PERIODE =====
            Row(
              children: ReportPeriod.values.map((p) {
                final selected = p == _period;

                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(
                      _labels[p]!,
                      style: const TextStyle(fontSize: 12),
                    ),
                    selected: selected,
                    onSelected: (_) => setState(() => _period = p),
                    selectedColor: AppColors.coklatTua,
                    labelStyle: TextStyle(
                      color: selected ? AppColors.putih : AppColors.hitam,
                    ),
                    backgroundColor: Colors.white,
                    showCheckmark: false,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                    side: BorderSide(
                      color: selected ? AppColors.coklatTua : AppColors.garis,
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 10),

            // ===== PERIODE TERPILIH =====
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.event_outlined,
                      size: 16,
                      color: AppColors.coklatSusu,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Periode: ${data.range.label}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.coklatTua,
                        ),
                      ),
                    ),
                    const Text(
                      'Ganti',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.coklatSusu,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ===== SISA UANG USAHA =====
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.hitam,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sisa uang usaha',
                    style: TextStyle(color: Color(0xFFCFC5BB), fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatRupiah(data.sisa),
                    style: const TextStyle(
                      color: Color(0xFFE9C9A6),
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Penjualan dikurangi pengeluaran yang tercatat',
                    style: TextStyle(color: Color(0xFFCFC5BB), fontSize: 10),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: _MiniCard(
                    label: 'Total penjualan',
                    value: formatRupiah(data.totalSales),
                    bg: AppColors.hijauBg,
                    fg: AppColors.hijau,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MiniCard(
                    label: 'Total pengeluaran',
                    value: formatRupiah(data.totalExpense),
                    bg: AppColors.merahBg,
                    fg: AppColors.merah,
                  ),
                ),
              ],
            ),

            // ===== GRAFIK =====
            const SizedBox(height: 22),
            Text(
              chartTitle(_period),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 12),

            Container(
              height: 190,
              padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: BarChart(
                BarChartData(
                  maxY: maxVal * 1.2,
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 24,
                        getTitlesWidget: (value, meta) {
                          final i = value.toInt();

                          if (i < 0 || i >= buckets.length) {
                            return const SizedBox();
                          }

                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              buckets[i].label,
                              style: const TextStyle(
                                fontSize: 9,
                                color: AppColors.abu,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: List.generate(buckets.length, (i) {
                    final b = buckets[i];

                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: b.income,
                          color: AppColors.hijau,
                          width: 9,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        BarChartRodData(
                          toY: b.expense,
                          color: const Color(0xFFE3A89A),
                          width: 9,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),

            const SizedBox(height: 8),

            const Row(
              children: [
                _Legend(color: AppColors.hijau, label: 'Penjualan'),
                SizedBox(width: 14),
                _Legend(color: Color(0xFFE3A89A), label: 'Pengeluaran'),
              ],
            ),

            // ===== RINCIAN PENJUALAN =====
            const SizedBox(height: 22),
            const Text(
              'Rincian penjualan',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 8),

            if (data.salesRows.isEmpty)
              const _Empty(text: 'Belum ada penjualan pada periode ini.')
            else
              _TableCard(
                children: [
                  for (final r in data.salesRows)
                    _RowLine(
                      title: r.produk,
                      subtitle: '${r.jumlah} • ${formatDateNum(r.tanggal)}',
                      value: formatRupiah(r.total),
                    ),
                  _RowLine(
                    title: 'Total penjualan',
                    value: formatRupiah(data.totalSales),
                    bold: true,
                  ),
                ],
              ),

            // ===== RINCIAN PENGELUARAN =====
            const SizedBox(height: 22),
            const Text(
              'Rincian pengeluaran',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 8),

            if (data.expenseRows.isEmpty)
              const _Empty(text: 'Belum ada pengeluaran pada periode ini.')
            else
              _TableCard(
                children: [
                  for (final r in data.expenseRows)
                    _RowLine(
                      title: r.namaPengeluaran,
                      subtitle: '${r.kategori} • ${formatDateNum(r.tanggal)}',
                      value: formatRupiah(r.total),
                    ),
                  _RowLine(
                    title: 'Total pengeluaran',
                    value: formatRupiah(data.totalExpense),
                    bold: true,
                  ),
                ],
              ),

            // ===== EXPORT =====
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _exporting ? null : () => _openExportSheet(data),
                icon: _exporting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.putih,
                        ),
                      )
                    : const Icon(Icons.picture_as_pdf_outlined),
                label: Text(_exporting ? 'Membuat PDF...' : 'Export PDF'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniCard extends StatelessWidget {
  final String label;
  final String value;
  final Color bg;
  final Color fg;

  const _MiniCard({
    required this.label,
    required this.value,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.abu),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _TableCard extends StatelessWidget {
  final List<Widget> children;

  const _TableCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: children),
    );
  }
}

class _RowLine extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String value;
  final bool bold;

  const _RowLine({
    required this.title,
    required this.value,
    this.subtitle,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: bold ? Colors.transparent : AppColors.garis,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: bold ? FontWeight.bold : FontWeight.w600,
                    color: AppColors.coklatTua,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: const TextStyle(fontSize: 10, color: AppColors.abu),
                  ),
              ],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.coklatTua,
            ),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  final String text;

  const _Empty({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, color: AppColors.abu),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;

  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.abu)),
      ],
    );
  }
}
