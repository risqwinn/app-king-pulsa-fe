import 'package:flutter/material.dart';
import 'package:king_pulsa/models/top_up_model.dart';
import 'package:king_pulsa/services/top_up_service.dart';
import 'package:king_pulsa/utils/color.dart';

class AdminTopUpListPage extends StatefulWidget {
  const AdminTopUpListPage({super.key});

  @override
  State<AdminTopUpListPage> createState() => _AdminTopUpListPageState();
}

class _AdminTopUpListPageState extends State<AdminTopUpListPage> {
  List<TopUpModel> _topUpList = [];
  bool _isLoading = true;

  String _selectedFilter = 'all';
  final List<Map<String, String>> _filters = [
    {'value': 'all', 'label': 'Semua'},
    {'value': 'pending', 'label': 'Pending'},
    {'value': 'success', 'label': 'Berhasil'},
    {'value': 'failed', 'label': 'Gagal'},
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final data = await TopUpService.getAllTopUps();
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

  List<TopUpModel> get _filteredList {
    if (_selectedFilter == 'all') return _topUpList;
    return _topUpList.where((t) => t.status == _selectedFilter).toList();
  }

  Future<void> _approve(TopUpModel topUp) async {
    final confirm = await _showConfirmDialog(
      title: 'Approve Top Up',
      content:
          'Approve top up Rp ${_formatNominal(topUp.amount.toInt())} via ${topUp.paymentMethod}?',
      confirmLabel: 'Approve',
      confirmColor: AppColors.success,
    );
    if (confirm != true) return;

    try {
      await TopUpService.approve(topUp.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Top up berhasil di-approve, saldo user bertambah'),
            backgroundColor: AppColors.success,
          ),
        );
        _loadData();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _reject(TopUpModel topUp) async {
    final confirm = await _showConfirmDialog(
      title: 'Reject Top Up',
      content:
          'Reject top up Rp ${_formatNominal(topUp.amount.toInt())} via ${topUp.paymentMethod}?',
      confirmLabel: 'Reject',
      confirmColor: AppColors.error,
    );
    if (confirm != true) return;

    try {
      await TopUpService.reject(topUp.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Top up berhasil di-reject'),
            backgroundColor: AppColors.error,
          ),
        );
        _loadData();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<bool?> _showConfirmDialog({
    required String title,
    required String content,
    required String confirmLabel,
    required Color confirmColor,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: confirmColor,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
  }

  String _formatNominal(int value) {
    return value.toString().replaceAllMapped(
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
        return 'Pending';
      case 'failed':
        return 'Gagal';
      default:
        return status;
    }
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
          'Kelola Top Up',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.background,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _filters.map((filter) {
                  final isSelected = _selectedFilter == filter['value'];
                  return GestureDetector(
                    onTap: () =>
                        setState(() => _selectedFilter = filter['value']!),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primaryGold
                            : AppColors.softBackground,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primaryGold
                              : AppColors.border,
                        ),
                      ),
                      child: Text(
                        filter['label']!,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryGold,
                    ),
                  )
                : _filteredList.isEmpty
                ? Center(
                    child: Text(
                      _selectedFilter == 'all'
                          ? 'Belum ada data top up'
                          : 'Tidak ada top up dengan status ini',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : RefreshIndicator(
                    color: AppColors.primaryGold,
                    onRefresh: _loadData,
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _filteredList.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final topUp = _filteredList[index];
                        return _TopUpAdminCard(
                          topUp: topUp,
                          formatNominal: _formatNominal,
                          formatDate: _formatDate,
                          statusColor: _statusColor,
                          statusLabel: _statusLabel,
                          onApprove: topUp.status == 'pending'
                              ? () => _approve(topUp)
                              : null,
                          onReject: topUp.status == 'pending'
                              ? () => _reject(topUp)
                              : null,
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

class _TopUpAdminCard extends StatelessWidget {
  final TopUpModel topUp;
  final String Function(int) formatNominal;
  final String Function(DateTime?) formatDate;
  final Color Function(String) statusColor;
  final String Function(String) statusLabel;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  const _TopUpAdminCard({
    required this.topUp,
    required this.formatNominal,
    required this.formatDate,
    required this.statusColor,
    required this.statusLabel,
    this.onApprove,
    this.onReject,
  });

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                topUp.paymentMethod,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColor(topUp.status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: statusColor(topUp.status),
                    width: 0.8,
                  ),
                ),
                child: Text(
                  statusLabel(topUp.status),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: statusColor(topUp.status),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),

          _buildInfoRow('ID Top Up', '#${topUp.id}'),
          _buildInfoRow('User ID', '#${topUp.userId}'),
          _buildInfoRow(
            'Nominal',
            'Rp ${formatNominal(topUp.amount.toInt())}',
            valueStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryGold,
            ),
          ),
          if (topUp.expiredAt != null)
            _buildInfoRow(
              'Berlaku hingga',
              formatDate(topUp.expiredAt),
              valueStyle: TextStyle(
                fontSize: 13,
                color: topUp.status == 'pending'
                    ? AppColors.warning
                    : AppColors.textSecondary,
              ),
            ),

          if (onApprove != null || onReject != null) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onReject,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.close, size: 16),
                    label: const Text(
                      'Reject',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Approve
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onApprove,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text(
                      'Approve',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {TextStyle? valueStyle}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style:
                valueStyle ??
                const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
          ),
        ],
      ),
    );
  }
}
