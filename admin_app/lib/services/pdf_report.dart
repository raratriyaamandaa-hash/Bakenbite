import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../utils/format.dart';
import 'report_data.dart';

/// Membuat laporan PDF Bake N' Bite.
class PdfReport {
  static String _rp(double v) => formatRupiah(v).replaceAll('\u00A0', ' ');

  static String _tanggalIndonesia(DateTime tanggal) {
    const bulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${tanggal.day} ${bulan[tanggal.month - 1]} ${tanggal.year}';
  }

  static pw.Widget _cell(
    String text, {
    pw.TextAlign align = pw.TextAlign.left,
    bool bold = false,
    double size = 10,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(
          fontSize: size,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  static pw.Widget _sectionTitle(String text) {
    return pw.Align(
      alignment: pw.Alignment.centerLeft,
      child: pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: pw.BoxDecoration(
          color: PdfColors.grey300,
          borderRadius: pw.BorderRadius.circular(10),
        ),
        child: pw.Text(
          text,
          style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
        ),
      ),
    );
  }

  static pw.Widget _summaryBox(
    String label,
    String value, {
    double valueSize = 18,
  }) {
    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(width: 0.8),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        children: [
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.symmetric(vertical: 4),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey300,
              borderRadius: pw.BorderRadius.only(
                topLeft: pw.Radius.circular(6),
                topRight: pw.Radius.circular(6),
              ),
            ),
            child: pw.Text(
              label,
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 8),
            child: pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: valueSize,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _totalBar(String label, String value, double lastColWidth) {
    return pw.Container(
      decoration: pw.BoxDecoration(
        color: PdfColors.grey300,
        border: pw.Border(
          left: pw.BorderSide(width: 0.6),
          right: pw.BorderSide(width: 0.6),
          bottom: pw.BorderSide(width: 0.6),
        ),
      ),
      child: pw.Row(
        children: [
          pw.Expanded(
            child: _cell(label, align: pw.TextAlign.center, bold: true),
          ),
          pw.Container(
            width: lastColWidth,
            decoration: pw.BoxDecoration(
              border: pw.Border(left: pw.BorderSide(width: 0.6)),
            ),
            child: _cell(value, align: pw.TextAlign.right, bold: true),
          ),
        ],
      ),
    );
  }

  static pw.TableRow _headerRow(List<String> titles) {
    return pw.TableRow(
      repeat: true,
      decoration: pw.BoxDecoration(color: PdfColors.grey300),
      children: titles
          .map((title) => _cell(title, align: pw.TextAlign.center, bold: true))
          .toList(),
    );
  }

  // =========================================================
  // A. RINCIAN PENJUALAN
  // =========================================================

  static pw.Widget _salesTable(ReportData d) {
    const lastW = 82.0;

    final rows = <pw.TableRow>[
      _headerRow([
        'No.',
        'Tanggal Transaksi',
        'Nama Produk',
        'Jumlah Terjual',
        'Harga Satuan',
        'Total Penjualan',
      ]),
    ];

    if (d.salesRows.isEmpty) {
      rows.add(
        pw.TableRow(
          children: [
            _cell('-', align: pw.TextAlign.center),
            _cell('-', align: pw.TextAlign.center),
            _cell('Belum ada penjualan pada periode ini'),
            _cell('-', align: pw.TextAlign.center),
            _cell('-', align: pw.TextAlign.right),
            _cell('-', align: pw.TextAlign.right),
          ],
        ),
      );
    } else {
      for (var i = 0; i < d.salesRows.length; i++) {
        final r = d.salesRows[i];

        rows.add(
          pw.TableRow(
            children: [
              _cell('${i + 1}', align: pw.TextAlign.center),
              _cell(
                formatDateNum(r.tanggal),
                align: pw.TextAlign.center,
                size: 9,
              ),
              _cell(r.produk),
              _cell(r.jumlah, align: pw.TextAlign.center),
              _cell(
                r.hargaSatuan == 0 ? '-' : _rp(r.hargaSatuan),
                align: pw.TextAlign.right,
                size: 9,
              ),
              _cell(_rp(r.total), align: pw.TextAlign.right, size: 9),
            ],
          ),
        );
      }
    }

    return pw.Column(
      children: [
        pw.Table(
          border: pw.TableBorder.all(width: 0.6),
          columnWidths: const {
            0: pw.FixedColumnWidth(28),
            1: pw.FixedColumnWidth(75),
            2: pw.FlexColumnWidth(2),
            3: pw.FixedColumnWidth(52),
            4: pw.FixedColumnWidth(82),
            5: pw.FixedColumnWidth(lastW),
          },
          children: rows,
        ),
        _totalBar('Total Penjualan', _rp(d.totalSales), lastW),
      ],
    );
  }

  // =========================================================
  // B. RINCIAN PENGELUARAN
  // =========================================================

  static pw.Widget _expenseTable(ReportData d) {
    const lastW = 90.0;

    final rows = <pw.TableRow>[
      _headerRow([
        'No.',
        'Tanggal',
        'Nama Pengeluaran',
        'Kategori',
        'Jumlah Biaya',
      ]),
    ];

    if (d.expenseRows.isEmpty) {
      rows.add(
        pw.TableRow(
          children: [
            _cell('-', align: pw.TextAlign.center),
            _cell('-', align: pw.TextAlign.center),
            _cell('Belum ada pengeluaran pada periode ini'),
            _cell('-', align: pw.TextAlign.center),
            _cell('-', align: pw.TextAlign.right),
          ],
        ),
      );
    } else {
      for (var i = 0; i < d.expenseRows.length; i++) {
        final r = d.expenseRows[i];

        rows.add(
          pw.TableRow(
            children: [
              _cell('${i + 1}', align: pw.TextAlign.center),
              _cell(
                formatDateNum(r.tanggal),
                align: pw.TextAlign.center,
                size: 9,
              ),
              _cell(r.namaPengeluaran),
              _cell(r.kategori, size: 9),
              _cell(_rp(r.total), align: pw.TextAlign.right, size: 9),
            ],
          ),
        );
      }
    }

    return pw.Column(
      children: [
        pw.Table(
          border: pw.TableBorder.all(width: 0.6),
          columnWidths: const {
            0: pw.FixedColumnWidth(30),
            1: pw.FixedColumnWidth(75),
            2: pw.FlexColumnWidth(1.8),
            3: pw.FlexColumnWidth(1.3),
            4: pw.FixedColumnWidth(lastW),
          },
          children: rows,
        ),
        _totalBar('Total Pengeluaran', _rp(d.totalExpense), lastW),
      ],
    );
  }

  // =========================================================
  // HEADER LAPORAN
  // =========================================================

  static pw.Widget _header(pw.MemoryImage? logo, ReportData d) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        if (logo != null) ...[
          pw.SizedBox(width: 95, child: pw.Image(logo)),
          pw.Container(
            width: 1,
            height: 75,
            color: PdfColors.black,
            margin: const pw.EdgeInsets.symmetric(horizontal: 12),
          ),
        ],
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text(
                "BAKE N' BITE",
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                'LAPORAN PENJUALAN DAN PENGELUARAN',
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 6),
              pw.Text(
                'Telepon: 089614408366',
                style: pw.TextStyle(fontSize: 9),
              ),
              pw.Text(
                'Instagram: @baken.bite',
                style: pw.TextStyle(fontSize: 9),
              ),
              pw.Text(
                'Email: bakenbite@gmail.com',
                style: pw.TextStyle(fontSize: 9),
              ),
              pw.SizedBox(height: 5),
              pw.Text(
                'Periode: ${d.range.label}',
                style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =========================================================
  // C. RINGKASAN KEUANGAN
  // =========================================================

  static pw.Widget _financialSummary(ReportData d) {
    return pw.Column(
      children: [
        pw.Row(
          children: [
            pw.Expanded(
              child: _summaryBox('Total Penjualan', _rp(d.totalSales)),
            ),
            pw.SizedBox(width: 12),
            pw.Expanded(
              child: _summaryBox('Total Pengeluaran', _rp(d.totalExpense)),
            ),
          ],
        ),
        pw.SizedBox(height: 10),
        _summaryBox('Sisa Uang Usaha', _rp(d.sisa), valueSize: 26),
        pw.SizedBox(height: 4),
        pw.Center(
          child: pw.Text(
            'Penjualan dikurangi pengeluaran yang tercatat.',
            style: pw.TextStyle(fontSize: 9, fontStyle: pw.FontStyle.italic),
          ),
        ),
        pw.SizedBox(height: 10),
        pw.Row(
          children: [
            pw.Expanded(
              child: _summaryBox(
                'Total Produk Terjual',
                '${d.totalProdukTerjual} pcs',
                valueSize: 16,
              ),
            ),
            pw.SizedBox(width: 12),
            pw.Expanded(
              child: _summaryBox(
                'Total Transaksi',
                '${d.totalTransaksi} transaksi',
                valueSize: 16,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // =========================================================
  // TANDA TANGAN
  // =========================================================

  static pw.Widget _signatureColumn({
    required String label,
    required String name,
  }) {
    return pw.Expanded(
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Text(label, style: pw.TextStyle(fontSize: 10)),
          pw.SizedBox(height: 55),
          pw.Text(
            name,
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              decoration: pw.TextDecoration.underline,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _verifikator(DateTime tanggalCetak) {
    return pw.Column(
      children: [
        pw.Align(
          alignment: pw.Alignment.center,
          child: pw.Text(
            'Medan, ${_tanggalIndonesia(tanggalCetak)}',
            style: pw.TextStyle(fontSize: 10),
          ),
        ),
        pw.SizedBox(height: 10),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _signatureColumn(label: 'Dibuat oleh,', name: "Admin Bake N' Bite"),
            _signatureColumn(
              label: 'Diperiksa oleh,',
              name: "Pemilik Bake N' Bite",
            ),
          ],
        ),
      ],
    );
  }

  // =========================================================
  // MEMBUAT PDF
  // =========================================================

  static Future<Uint8List> build(ReportData d) async {
    final doc = pw.Document(
      title: 'Laporan ${d.judulPeriode} Bake N Bite',
      author: "Bake N' Bite",
    );

    pw.MemoryImage? logo;

    try {
      final bytes = await rootBundle.load('assets/logo.png');
      logo = pw.MemoryImage(bytes.buffer.asUint8List());
    } catch (_) {
      logo = null;
    }

    final now = DateTime.now();
    final printedAt = formatDate(now);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(32, 28, 32, 28),
        footer: (ctx) => pw.Column(
          children: [
            pw.Divider(thickness: 1.2),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Dicetak pada: $printedAt',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontStyle: pw.FontStyle.italic,
                  ),
                ),
                if (ctx.pagesCount > 1)
                  pw.Text(
                    'Halaman ${ctx.pageNumber}/${ctx.pagesCount}',
                    style: pw.TextStyle(fontSize: 9),
                  ),
                pw.Text(
                  "Admin Bake N' Bite",
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
        build: (ctx) => [
          _header(logo, d),
          pw.SizedBox(height: 10),
          pw.Divider(thickness: 1.5),
          pw.SizedBox(height: 8),

          _sectionTitle('A. Rincian Penjualan'),
          pw.SizedBox(height: 8),
          _salesTable(d),

          pw.SizedBox(height: 14),

          _sectionTitle('B. Rincian Pengeluaran'),
          pw.SizedBox(height: 8),
          _expenseTable(d),

          pw.SizedBox(height: 14),

          _sectionTitle('C. Ringkasan Keuangan'),
          pw.SizedBox(height: 8),
          _financialSummary(d),

          pw.SizedBox(height: 24),

          _verifikator(now),
        ],
      ),
    );

    return doc.save();
  }

  /// Pratinjau / cetak / simpan lewat dialog bawaan perangkat.
  static Future<void> preview(ReportData d) async {
    final bytes = await build(d);

    await Printing.layoutPdf(
      onLayout: (_) async => bytes,
      name: 'Laporan_BakeNBite_${d.range.fileSuffix}.pdf',
    );
  }

  /// Unduh (web) atau bagikan/simpan (Android).
  static Future<void> share(ReportData d) async {
    final bytes = await build(d);

    await Printing.sharePdf(
      bytes: bytes,
      filename: 'Laporan_BakeNBite_${d.range.fileSuffix}.pdf',
    );
  }

  static bool get isWeb => kIsWeb;
}
