import 'package:flutter/material.dart';
import 'package:king_pulsa/models/top_up_model.dart';
import 'package:king_pulsa/services/top_up_service.dart';
import 'package:king_pulsa/utils/color.dart';

class TopUpHistoryPage extends StatefulWidget {
  const TopUpHistoryPage({super.key});

  @override
  State<TopUpHistoryPage> createState() => _TopUpHistoryPageState();
}

class _TopUpHistoryPageState extends State<TopUpHistoryPage> {
  List<TopUpModel> _topUpList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTopUps();
  }

  Future<void> _loadTopUps() async {
    try {
      final data = await TopUpService.getMyTopUps();
      if (mounted) setState(() => _topUpList = data);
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

  String _formatHarga(double value) {
    return value.toInt().toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primaryGold),
            )
          : _topUpList.isEmpty
          ? const Center(
              child: Text(
                'Belum ada riwayat top up',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          : RefreshIndicator(
              color: AppColors.primaryGold,
              onRefresh: _loadTopUps,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _topUpList.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final topUp = _topUpList[index];
                  return _TopUpCard(
                    topUp: topUp,
                    formatHarga: _formatHarga,
                    formatDate: _formatDate,
                  );
                },
              ),
            ),
    );
  }
}

class _TopUpCard extends StatelessWidget {
  final TopUpModel topUp;
  final String Function(double) formatHarga;
  final String Function(DateTime?) formatDate;

  const _TopUpCard({
    required this.topUp,
    required this.formatHarga,
    required this.formatDate,
  });

  Color _statusColor(String status) {
    switch (status) {
      case 'success':
        return AppColors.success;
      case 'pending':
        return AppColors.warning;
      case 'failed':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'success':
        return 'Berhasil';
      case 'pending':
        return 'Menunggu';
      case 'failed':
        return 'Gagal';
      default:
        return status;
    }
  }

  IconData _paymentIcon(String method) {
    switch (method) {
      case 'QRIS':
        return Icons.qr_code;
      case 'Transfer Bank':
        return Icons.account_balance_outlined;
      case 'Virtual Account':
        return Icons.credit_card_outlined;
      case 'Minimarket':
        return Icons.store_outlined;
      default:
        return Icons.payment_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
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
          // Icon metode pembayaran
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primaryGold.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _paymentIcon(topUp.paymentMethod),
              color: AppColors.primaryGold,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),

          // Info top up
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  topUp.paymentMethod,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                if (topUp.expiredAt != null && topUp.status == 'pending')
                  Text(
                    'Berlaku hingga: ${formatDate(topUp.expiredAt)}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.warning,
                    ),
                  ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _statusColor(topUp.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _statusColor(topUp.status),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    _statusLabel(topUp.status),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _statusColor(topUp.status),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Nominal
          Text(
            'Rp ${formatHarga(topUp.amount)}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
