import 'package:flutter/material.dart';
import 'package:king_pulsa/models/operator_model.dart';
import 'package:king_pulsa/pages/product_list_page.dart';
import 'package:king_pulsa/services/operator_service.dart';
import 'package:king_pulsa/utils/color.dart';
import 'package:king_pulsa/services/api_client.dart';

class OperatorListPage extends StatefulWidget {
  final int categoryId;
  final String categoryName;

  const OperatorListPage({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<OperatorListPage> createState() => _OperatorListPageState();
}

class _OperatorListPageState extends State<OperatorListPage> {
  List<OperatorModel> _operators = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOperators();
  }

  Future<void> _loadOperators() async {
    try {
      final data = await OperatorService.getOperators();

      if (mounted) {
        setState(() {
          _operators = data.where((e) => e.isActive).toList();
        });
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
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _getLogoUrl(String logo) {
    final baseUrl = ApiClient.baseUrl.replaceAll('/api', '');
    return '$baseUrl/storage/$logo';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryGold,
        foregroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          'Pilih Operator - ${widget.categoryName}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primaryGold),
            )
          : _operators.isEmpty
          ? const Center(
              child: Text(
                'Tidak ada operator',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          : RefreshIndicator(
              color: AppColors.primaryGold,
              onRefresh: _loadOperators,
              child: ListView.separated(
                itemCount: _operators.length,
                separatorBuilder: (_, __) => const Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.border,
                  indent: 16,
                  endIndent: 16,
                ),
                itemBuilder: (context, index) {
                  final operator = _operators[index];

                  return InkWell(
                    onTap: () async {
                      // Tunggu result dari ProductListPage
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductListPage(
                            operatorName: operator.name,
                            operatorId: operator.id,
                            categoryId: widget.categoryId,
                            categoryName: widget.categoryName,
                          ),
                        ),
                      );

                      // Jika pembelian berhasil, kembali ke HomePage dengan flag true
                      if (result == true && mounted) {
                        Navigator.pop(context, true);
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 18,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 56,
                            height: 56,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: operator.logo.isNotEmpty
                                  ? Image.network(
                                      _getLogoUrl(operator.logo),
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, __, ___) {
                                        return Container(
                                          decoration: BoxDecoration(
                                            color: AppColors.softBackground,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Center(
                                            child: Text(
                                              operator.code.length >= 2
                                                  ? operator.code
                                                        .substring(0, 2)
                                                        .toUpperCase()
                                                  : operator.code.toUpperCase(),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    )
                                  : Container(
                                      decoration: BoxDecoration(
                                        color: AppColors.softBackground,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Center(
                                        child: Text(
                                          operator.code.length >= 2
                                              ? operator.code
                                                    .substring(0, 2)
                                                    .toUpperCase()
                                              : operator.code.toUpperCase(),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              operator.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w400,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            color: AppColors.textSecondary,
                            size: 24,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
