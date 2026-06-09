import 'dart:io';
import 'package:excel/excel.dart';
import 'package:flutter/material.dart';
import 'package:king_pulsa/models/wallet_model.dart';
import 'package:king_pulsa/services/wallet_service.dart';
import 'package:king_pulsa/utils/color.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

class AdminWalletListPage extends StatefulWidget {
  const AdminWalletListPage({super.key});

  @override
  State<AdminWalletListPage> createState() => _AdminWalletListPageState();
}

class _AdminWalletListPageState extends State<AdminWalletListPage> {
  List<WalletModel> _wallets = [];
  bool _isLoading = true;
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    _loadWallets();
  }

  Future<void> _loadWallets() async {
    setState(() => _isLoading = true);
    try {
      final data = await WalletService.getAllWallets();
      if (mounted) setState(() => _wallets = data);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatSaldo(double balance) {
    return balance.toInt().toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }

  // Export PDF
  Future<void> _exportPdf() async {
    setState(() => _isExporting = true);
    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (context) => [
            // Header
            pw.Text(
              'Laporan Data Wallet User',
              style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(
              'King Pulsa — ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
              style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey),
            ),
            pw.SizedBox(height: 20),

            // Table
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300),
              columnWidths: {
                0: const pw.FixedColumnWidth(30),
                1: const pw.FlexColumnWidth(2),
                2: const pw.FlexColumnWidth(2.5),
                3: const pw.FlexColumnWidth(2),
                4: const pw.FlexColumnWidth(2),
              },
              children: [
                // Header row
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.amber),
                  children: [
                    _pdfCell('No', isHeader: true),
                    _pdfCell('Nama', isHeader: true),
                    _pdfCell('Email', isHeader: true),
                    _pdfCell('Phone', isHeader: true),
                    _pdfCell('Saldo', isHeader: true),
                  ],
                ),
                // Data rows
                ..._wallets.asMap().entries.map((entry) {
                  final i = entry.key;
                  final w = entry.value;
                  return pw.TableRow(
                    decoration: pw.BoxDecoration(
                      color: i.isEven ? PdfColors.white : PdfColors.grey50,
                    ),
                    children: [
                      _pdfCell('${i + 1}'),
                      _pdfCell(w.user?.name ?? 'User #${w.userId}'),
                      _pdfCell(w.user?.email ?? '-'),
                      _pdfCell(w.user?.phone ?? '-'),
                      _pdfCell('Rp ${_formatSaldo(w.balance)}'),
                    ],
                  );
                }),
              ],
            ),
            pw.SizedBox(height: 16),

            // Total
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.end,
              children: [
                pw.Text(
                  'Total Saldo: Rp ${_formatSaldo(_wallets.fold(0.0, (sum, w) => sum + w.balance))}',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      );

      // Preview/Print PDF
      await Printing.layoutPdf(
        onLayout: (format) async => pdf.save(),
        name: 'wallet_report.pdf',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal export PDF: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  pw.Widget _pdfCell(String text, {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 10,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: isHeader ? PdfColors.white : PdfColors.black,
        ),
      ),
    );
  }

  // Export Excel
  Future<void> _exportExcel() async {
    setState(() => _isExporting = true);
    try {
      final excel = Excel.createExcel();
      final sheet = excel['Wallet Users'];

      // Header style
      final headerStyle = CellStyle(
        bold: true,
        backgroundColorHex: ExcelColor.fromHexString('#D4AF37'),
        fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
      );

      // Header row
      final headers = ['No', 'Nama', 'Email', 'Phone', 'Saldo'];
      for (var i = 0; i < headers.length; i++) {
        final cell = sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0),
        );
        cell.value = TextCellValue(headers[i]);
        cell.cellStyle = headerStyle;
      }

      // Data rows
      for (var i = 0; i < _wallets.length; i++) {
        final w = _wallets[i];
        final rowData = [
          (i + 1).toString(),
          w.user?.name ?? 'User #${w.userId}',
          w.user?.email ?? '-',
          w.user?.phone ?? '-',
          'Rp ${_formatSaldo(w.balance)}',
        ];

        for (var j = 0; j < rowData.length; j++) {
          sheet
              .cell(CellIndex.indexByColumnRow(columnIndex: j, rowIndex: i + 1))
              .value = TextCellValue(
            rowData[j],
          );
        }
      }

      // Total row
      final totalRow = _wallets.length + 1;
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: totalRow))
          .value = TextCellValue(
        'Total Saldo:',
      );
      final totalCell = sheet.cell(
        CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: totalRow),
      );
      totalCell.value = TextCellValue(
        'Rp ${_formatSaldo(_wallets.fold(0.0, (sum, w) => sum + w.balance))}',
      );
      totalCell.cellStyle = CellStyle(bold: true);

      // Simpan file
      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/wallet_report.xlsx';
      final fileBytes = excel.save();
      if (fileBytes != null) {
        final file = File(path);
        await file.writeAsBytes(fileBytes);

        // Share file
        await Share.shareXFiles([
          XFile(path),
        ], subject: 'Laporan Wallet User - King Pulsa');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal export Excel: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  // Show export options
  void _showExportOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Export Data',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),

            // PDF
            ListTile(
              onTap: () {
                Navigator.pop(context);
                _exportPdf();
              },
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.picture_as_pdf_outlined,
                  color: AppColors.error,
                ),
              ),
              title: const Text(
                'Export PDF',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text('Preview & cetak laporan'),
              trailing: const Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
              ),
            ),
            const Divider(height: 1, color: AppColors.border),

            // Excel
            ListTile(
              onTap: () {
                Navigator.pop(context);
                _exportExcel();
              },
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.table_chart_outlined,
                  color: AppColors.success,
                ),
              ),
              title: const Text(
                'Export Excel',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text('Download file .xlsx'),
              trailing: const Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softBackground,
      appBar: AppBar(
        backgroundColor: AppColors.primaryGold,
        foregroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'Daftar Wallet User',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          // Tombol export
          _isExporting
              ? const Padding(
                  padding: EdgeInsets.all(14),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.download_outlined),
                  onPressed: _wallets.isEmpty ? null : _showExportOptions,
                  tooltip: 'Export',
                ),
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadWallets),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primaryGold),
            )
          : _wallets.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 64,
                    color: AppColors.textSecondary,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Belum ada wallet',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                // Summary bar
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  color: AppColors.background,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_wallets.length} user',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        'Total: Rp ${_formatSaldo(_wallets.fold(0.0, (sum, w) => sum + w.balance))}',
                        style: const TextStyle(
                          color: AppColors.primaryGold,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),

                // List
                Expanded(
                  child: RefreshIndicator(
                    color: AppColors.primaryGold,
                    onRefresh: _loadWallets,
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _wallets.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final wallet = _wallets[index];
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryGold.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.account_balance_wallet_outlined,
                                  color: AppColors.primaryGold,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      wallet.user?.name ??
                                          'User #${wallet.userId}',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      wallet.user?.email ?? '-',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      wallet.user?.phone ?? '-',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text(
                                    'Saldo',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    'Rp ${_formatSaldo(wallet.balance)}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primaryGold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
