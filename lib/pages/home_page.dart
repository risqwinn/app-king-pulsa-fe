import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:king_pulsa/models/category_model.dart';
import 'package:king_pulsa/models/user_model.dart';
import 'package:king_pulsa/models/wallet_model.dart';
import 'package:king_pulsa/pages/top_up_page.dart';
import 'package:king_pulsa/utils/color.dart';
import 'package:king_pulsa/pages/operator_list_page.dart';
import 'package:king_pulsa/widgets/button/footer_button.dart';
import 'package:king_pulsa/pages/profile_page.dart';
import 'package:king_pulsa/pages/service_page.dart';
import 'package:king_pulsa/pages/product_list_page.dart';
import 'package:king_pulsa/pages/transaction_history_page.dart';
import 'package:king_pulsa/pages/top_up_history_page.dart';
import 'package:king_pulsa/services/auth_service.dart';
import 'package:king_pulsa/services/wallet_service.dart';
import 'package:king_pulsa/services/category_service.dart';
import 'package:king_pulsa/services/api_client.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  UserModel? _user;
  WalletModel? _wallet;
  List<CategoryModel> _categories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      // Fetch semua data sekaligus
      final results = await Future.wait([
        AuthService.me(),
        WalletService.getMyWallet(),
        CategoryService.getCategories(),
      ]);

      if (mounted) {
        setState(() {
          _user = results[0] as UserModel;
          _wallet = results[1] as WalletModel;
          _categories = results[2] as List<CategoryModel>;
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
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatSaldo(double balance) {
    return balance.toInt().toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }

  // Kategori PLN tidak perlu pilih operator
  bool _isPln(String slug) => slug == 'pln';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softBackground,
      bottomNavigationBar: FooterButton(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
      body: _buildCurrentPage(),
    );
  }

  Widget _buildCurrentPage() {
    switch (_currentIndex) {
      case 0:
        return _buildHomeBody();
      case 1:
        return const TransactionHistoryPage();
      case 2:
        return const TopUpHistoryPage();
      default:
        return _buildHomeBody();
    }
  }

  Widget _buildHomeBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryGold),
      );
    }

    return RefreshIndicator(
      color: AppColors.primaryGold,
      onRefresh: _loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
              color: AppColors.background,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RichText(
                    text: TextSpan(
                      text: "Hai, ",
                      style: GoogleFonts.poppins(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                      ),
                      children: [
                        TextSpan(
                          text: _user?.name ?? '-',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),

                  // Avatar dari API
                  InkWell(
                    borderRadius: BorderRadius.circular(50),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ProfilePage()),
                      );
                      // Refresh setelah balik dari profile
                      _loadData();
                    },
                    child: _buildAvatar(),
                  ),
                ],
              ),
            ),

            // Card Saldo
            Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.textPrimary, Color(0xFF333333)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "KING PULSA",
                        style: GoogleFonts.poppins(
                          color: AppColors.primaryGold,
                          fontWeight: FontWeight.w900,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const TopUpPage(),
                            ),
                          );
                          // Refresh saldo setelah top up
                          if (result == true) {
                            _loadData();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGold,
                          foregroundColor: AppColors.background,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          "Top Up",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "Saldo Anda",
                    style: TextStyle(color: Colors.white.withOpacity(0.8)),
                  ),
                  Text(
                    "Rp ${_formatSaldo(_wallet?.balance ?? 0)}",
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Divider(color: Colors.white.withOpacity(0.2)),
                ],
              ),
            ),

            // Customer Service
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ServicePage()),
                );
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Punya Kendala?",
                      style: GoogleFonts.poppins(
                        color: AppColors.primaryGold,
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Expanded(
                          child: Text("Hubungi tim customer service kami."),
                        ),
                        Icon(
                          Icons.support_agent,
                          size: 40,
                          color: AppColors.primaryGold,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Kategori dari API
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Kategori",
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 20),

                  _categories.isEmpty
                      ? const Center(
                          child: Text(
                            'Tidak ada kategori',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        )
                      : GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _categories.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 4,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 20,
                                childAspectRatio: 0.8,
                              ),
                          itemBuilder: (context, index) {
                            final category = _categories[index];
                            return InkWell(
                              onTap: () async {
                                if (_isPln(category.slug)) {
                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ProductListPage(
                                        operatorName: category.name,
                                        operatorId: 99,
                                        categoryId: category.id,
                                        categoryName: category.name,
                                      ),
                                    ),
                                  );
                                  // Refresh data jika pembelian berhasil
                                  if (result == true) {
                                    _loadData();
                                  }
                                } else {
                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => OperatorListPage(
                                        categoryId: category.id,
                                        categoryName: category.name,
                                      ),
                                    ),
                                  );
                                  // Refresh data jika pembelian berhasil
                                  if (result == true) {
                                    _loadData();
                                  }
                                }
                              },
                              child: _buildMenuIcon(category),
                            );
                          },
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    if (_user?.avatar != null && _user!.avatar!.isNotEmpty) {
      final baseUrl = ApiClient.baseUrl.replaceAll('/api', '');
      print('Avatar value: ${_user?.avatar}');
      print('Full URL: $baseUrl/storage/${_user?.avatar}');
      return CircleAvatar(
        radius: 25,
        backgroundColor: AppColors.primaryGold,
        child: ClipOval(
          child: Image.network(
            '$baseUrl/storage/${_user!.avatar}',
            width: 50,
            height: 50,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Text(
              _user!.name.isNotEmpty ? _user!.name[0].toUpperCase() : 'U',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
        ),
      );
    }

    // Tidak ada avatar → pakai inisial
    final initial = (_user?.name != null && _user!.name.isNotEmpty)
        ? _user!.name[0].toUpperCase()
        : 'U';

    return CircleAvatar(
      radius: 25,
      backgroundColor: AppColors.primaryGold,
      child: Text(
        initial,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
    );
  }

  Widget _buildMenuIcon(CategoryModel category) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.primaryGold.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: category.iconUrl != null && category.iconUrl!.isNotEmpty
              ? Image.network(
                  category.iconUrl!,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) =>
                      Icon(Icons.apps, color: AppColors.primaryGold, size: 28),
                  loadingBuilder: (_, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primaryGold,
                        ),
                      ),
                    );
                  },
                )
              : Icon(Icons.apps, color: AppColors.primaryGold, size: 28),
        ),
        const SizedBox(height: 8),
        Text(
          category.name,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
