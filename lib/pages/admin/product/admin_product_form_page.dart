import 'package:flutter/material.dart';
import 'package:king_pulsa/models/category_model.dart';
import 'package:king_pulsa/models/operator_model.dart';
import 'package:king_pulsa/models/product_model.dart';
import 'package:king_pulsa/services/category_service.dart';
import 'package:king_pulsa/services/operator_service.dart';
import 'package:king_pulsa/services/product_service.dart';
import 'package:king_pulsa/utils/color.dart';

class AdminProductFormPage extends StatefulWidget {
  final ProductModel? product;
  const AdminProductFormPage({super.key, this.product});

  @override
  State<AdminProductFormPage> createState() => _AdminProductFormPageState();
}

class _AdminProductFormPageState extends State<AdminProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _priceController = TextEditingController();
  final _sellingPriceController = TextEditingController();

  int? _selectedOperatorId;
  int? _selectedCategoryId;
  bool _isActive = true;
  bool _isLoading = false;

  List<OperatorModel> _operators = [];
  List<CategoryModel> _categories = [];
  bool _isLoadingData = true;

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    _loadData();
    if (_isEdit) {
      _nameController.text = widget.product!.name;
      _codeController.text = widget.product!.code;
      _priceController.text = widget.product!.price.toString();
      _sellingPriceController.text = widget.product!.sellingPrice.toString();
      _selectedOperatorId = widget.product!.operatorId;
      _selectedCategoryId = widget.product!.categoryId;
      _isActive = widget.product!.isActive;
    }
  }

  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        OperatorService.getOperators(),
        CategoryService.getCategories(),
      ]);
      if (mounted) {
        setState(() {
          _operators = results[0] as List<OperatorModel>;
          _categories = results[1] as List<CategoryModel>;
          _isLoadingData = false;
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
        setState(() => _isLoadingData = false);
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      if (_isEdit) {
        await ProductService.updateProduct(
          id: widget.product!.id,
          operatorId: _selectedOperatorId!,
          categoryId: _selectedCategoryId!,
          name: _nameController.text,
          code: _codeController.text,
          price: double.parse(_priceController.text),
          sellingPrice: double.parse(_sellingPriceController.text),
          isActive: _isActive,
        );
      } else {
        await ProductService.createProduct(
          operatorId: _selectedOperatorId!,
          categoryId: _selectedCategoryId!,
          name: _nameController.text,
          code: _codeController.text,
          price: double.parse(_priceController.text),
          sellingPrice: double.parse(_sellingPriceController.text),
          isActive: _isActive,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEdit
                  ? 'Produk berhasil diperbarui'
                  : 'Produk berhasil ditambahkan',
            ),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context, true);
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
      if (mounted) setState(() => _isLoading = false);
    }
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
      filled: true,
      fillColor: AppColors.softBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.primaryGold, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.error),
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
        title: Text(
          _isEdit ? 'Edit Produk' : 'Tambah Produk',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: _isLoadingData
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primaryGold),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(20),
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
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Operator Dropdown
                      DropdownButtonFormField<int>(
                        value: _selectedOperatorId,
                        decoration: _inputDecoration('Operator'),
                        items: _operators.map((op) {
                          return DropdownMenuItem(
                            value: op.id,
                            child: Text(op.name),
                          );
                        }).toList(),
                        onChanged: (value) =>
                            setState(() => _selectedOperatorId = value),
                        validator: (value) =>
                            value == null ? 'Pilih operator' : null,
                      ),
                      const SizedBox(height: 16),

                      // Kategori Dropdown
                      DropdownButtonFormField<int>(
                        value: _selectedCategoryId,
                        decoration: _inputDecoration('Kategori'),
                        items: _categories.map((cat) {
                          return DropdownMenuItem(
                            value: cat.id,
                            child: Text(cat.name),
                          );
                        }).toList(),
                        onChanged: (value) =>
                            setState(() => _selectedCategoryId = value),
                        validator: (value) =>
                            value == null ? 'Pilih kategori' : null,
                      ),
                      const SizedBox(height: 16),

                      // Nama Produk
                      TextFormField(
                        controller: _nameController,
                        style: const TextStyle(color: AppColors.textPrimary),
                        validator: (v) => v?.isEmpty == true
                            ? 'Nama produk harus diisi'
                            : null,
                        decoration: _inputDecoration('Nama Produk'),
                      ),
                      const SizedBox(height: 16),

                      // Kode Produk
                      TextFormField(
                        controller: _codeController,
                        style: const TextStyle(color: AppColors.textPrimary),
                        validator: (v) => v?.isEmpty == true
                            ? 'Kode produk harus diisi'
                            : null,
                        decoration: _inputDecoration('Kode Produk'),
                      ),
                      const SizedBox(height: 16),

                      // Harga Modal
                      TextFormField(
                        controller: _priceController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: AppColors.textPrimary),
                        validator: (v) => v?.isEmpty == true
                            ? 'Harga modal harus diisi'
                            : null,
                        decoration: _inputDecoration('Harga Modal'),
                      ),
                      const SizedBox(height: 16),

                      // Harga Jual
                      TextFormField(
                        controller: _sellingPriceController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: AppColors.textPrimary),
                        validator: (v) => v?.isEmpty == true
                            ? 'Harga jual harus diisi'
                            : null,
                        decoration: _inputDecoration('Harga Jual'),
                      ),
                      const SizedBox(height: 16),

                      // Status Aktif
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.softBackground,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Status Aktif',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Switch(
                              value: _isActive,
                              onChanged: (v) => setState(() => _isActive = v),
                              activeColor: AppColors.primaryGold,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Button Simpan
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _save,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryGold,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  _isEdit
                                      ? 'SIMPAN PERUBAHAN'
                                      : 'TAMBAH PRODUK',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _priceController.dispose();
    _sellingPriceController.dispose();
    super.dispose();
  }
}
