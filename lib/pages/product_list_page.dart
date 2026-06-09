import 'package:flutter/material.dart';
import 'package:king_pulsa/models/product_model.dart';
import 'package:king_pulsa/services/product_service.dart';
import 'package:king_pulsa/services/transaction_service.dart';
import 'package:king_pulsa/utils/color.dart';

class ProductListPage extends StatefulWidget {
  final String operatorName;
  final int operatorId;
  final int categoryId;
  final String categoryName;

  const ProductListPage({
    super.key,
    required this.operatorName,
    required this.operatorId,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  List<ProductModel> _products = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    try {
      // Panggil API dengan filter categoryId dan operatorId
      final data = await ProductService.getProducts(
        operatorId: widget.operatorId,
        categoryId: widget.categoryId,
      );

      if (mounted) {
        setState(() {
          // Filter tambahan untuk memastikan hanya product dengan category yang sesuai
          _products = data.where((p) {
            return p.operatorId == widget.operatorId &&
                p.categoryId == widget.categoryId && // FILTER CATEGORY
                p.isActive;
          }).toList();
        });

        // Debug: lihat product apa saja yang masuk
        print('Category ID: ${widget.categoryId}');
        print('Operator ID: ${widget.operatorId}');
        print('Total products: ${_products.length}');
        for (var p in _products) {
          print('Product: ${p.name}, CategoryId: ${p.categoryId}');
        }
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

  String _formatHarga(double value) {
    return value.toInt().toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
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
        title: Text(
          '${widget.categoryName} ${widget.operatorName}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primaryGold),
            )
          : _products.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_bag_outlined,
                    size: 64,
                    color: AppColors.textSecondary.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Tidak ada produk tersedia',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Kategori: ${widget.categoryName}',
                    style: TextStyle(
                      color: AppColors.textSecondary.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _products.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final product = _products[index];
                return _ProductCard(
                  product: product,
                  formatHarga: _formatHarga,
                  onPurchaseSuccess: () {
                    Navigator.pop(context, true);
                  },
                );
              },
            ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final ProductModel product;
  final String Function(double) formatHarga;
  final VoidCallback onPurchaseSuccess;

  const _ProductCard({
    required this.product,
    required this.formatHarga,
    required this.onPurchaseSuccess,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _showBuyBottomSheet(context),
      borderRadius: BorderRadius.circular(12),
      child: Container(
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
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primaryGold.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.sim_card_outlined,
                color: AppColors.primaryGold,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.code,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              'Rp ${formatHarga(product.sellingPrice)}',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryGold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showBuyBottomSheet(BuildContext context) async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _BuyBottomSheet(
        product: product,
        formatHarga: formatHarga,
        onPurchaseSuccess: onPurchaseSuccess,
      ),
    );

    if (result == true) {
      onPurchaseSuccess();
    }
  }
}

class _BuyBottomSheet extends StatefulWidget {
  final ProductModel product;
  final String Function(double) formatHarga;
  final VoidCallback onPurchaseSuccess;

  const _BuyBottomSheet({
    required this.product,
    required this.formatHarga,
    required this.onPurchaseSuccess,
  });

  @override
  State<_BuyBottomSheet> createState() => _BuyBottomSheetState();
}

class _BuyBottomSheetState extends State<_BuyBottomSheet> {
  final TextEditingController _phoneController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _confirmPurchase() async {
    final phone = _phoneController.text.trim();

    if (phone.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Masukkan nomor HP tujuan')));
      return;
    }

    String formattedPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');

    if (formattedPhone.startsWith('8')) {
      formattedPhone = '0$formattedPhone';
    }

    if (!RegExp(r'^(08|628)[0-9]{8,12}$').hasMatch(formattedPhone)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Nomor HP tidak valid')));
      return;
    }

    // Show konfimasi
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Pembelian'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Produk: ${widget.product.name}'),
            const SizedBox(height: 8),
            Text(
              'Harga: Rp ${widget.formatHarga(widget.product.sellingPrice)}',
            ),
            const SizedBox(height: 8),
            Text('Nomor: $formattedPhone'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGold,
            ),
            child: const Text('Ya, Beli'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _processPurchase(formattedPhone);
    }
  }

  Future<void> _processPurchase(String phoneNumber) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final result = await TransactionService.createTransaction(
        productId: widget.product.id,
        phoneNumber: phoneNumber,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        // Tampilkan pesan sukses
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message']),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );

        // Kembali ke halaman produk dengan flag sukses
        Navigator.pop(context, true);
      } else {
        throw Exception(result['message'] ?? 'Transaksi gagal');
      }
    } catch (e) {
      if (!mounted) return;

      String errorMessage = e.toString().replaceAll('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 3),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.product.name,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text('Rp ${widget.formatHarga(widget.product.sellingPrice)}'),
          const SizedBox(height: 16),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Nomor HP Tujuan',
              hintText: 'Contoh: 081234567890',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _confirmPurchase,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGold,
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Beli Sekarang'),
            ),
          ),
        ],
      ),
    );
  }
}
