import 'package:flutter/material.dart';
import 'package:king_pulsa/pages/edit_profile_page.dart';
import 'package:king_pulsa/pages/login_page.dart';
import 'package:king_pulsa/models/user_model.dart';
import 'package:king_pulsa/services/auth_service.dart';
import 'package:king_pulsa/utils/color.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  UserModel? _user;
  bool _isLoading = true;
  bool _isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  // Fetch data user
  Future<void> _loadUser() async {
    try {
      final user = await AuthService.me();
      if (mounted) setState(() => _user = user);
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

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Apakah kamu yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Keluar',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoggingOut = true);

    try {
      await AuthService.logout();
    } catch (_) {
      // Tetap logout meskipun API error
    } finally {
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginPage()),
          (route) => false,
        );
      }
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Profile',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: _isLoading
          // Loading 
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primaryGold),
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        width: double.infinity,
                        color: AppColors.primaryGold,
                        padding: const EdgeInsets.only(
                          top: 56,
                          bottom: 32,
                          left: 16,
                          right: 16,
                        ),
                        child: Column(
                          children: [
                            // Avatar — dari URL jika ada
                            CircleAvatar(
                              radius: 46,
                              backgroundColor: AppColors.background,
                              backgroundImage: _user?.avatar != null
                                  ? NetworkImage(
                                      'http://127.0.0.1:8000/storage/${_user!.avatar}',
                                    )
                                  : null,
                              child: _user?.avatar == null
                                  ? Icon(
                                      Icons.person,
                                      size: 52,
                                      color: AppColors.primaryGold,
                                    )
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _user?.name ?? '-',
                              style: const TextStyle(
                                color: AppColors.background,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _user?.email ?? '-',
                              style: TextStyle(
                                color: AppColors.background.withOpacity(0.75),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Tombol edit
                      Positioned(
                        top: 52,
                        right: 16,
                        child: GestureDetector(
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const EditProfilePage(),
                              ),
                            );
                            // Refresh data setelah kembali dari edit
                            _loadUser();
                          },
                          child: const Icon(
                            Icons.edit,
                            color: AppColors.background,
                            size: 22,
                          ),
                        ),
                      ),
                    ],
                  ),

                  Container(
                    color: AppColors.background,
                    child: Column(
                      children: [
                        _buildProfileItem(
                          icon: Icons.person_outline,
                          label: "Name",
                          value: _user?.name ?? '-',
                        ),
                        _buildDivider(),
                        _buildProfileItem(
                          icon: Icons.email_outlined,
                          label: "Email",
                          value: _user?.email ?? '-',
                        ),
                        _buildDivider(),
                        _buildProfileItem(
                          icon: Icons.phone_outlined,
                          label: "Phone",
                          value: _user?.phone ?? '-',
                        ),
                        _buildDivider(),
                      ],
                    ),
                  ),

                  // Tombol Logout
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _isLoggingOut ? null : _logout,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.error,
                          foregroundColor: AppColors.background,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                        ),
                        icon: _isLoggingOut
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.logout, size: 20),
                        label: Text(
                          _isLoggingOut ? 'Keluar...' : 'Logout',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileItem({
    required IconData? icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 32,
            child: icon != null
                ? Icon(icon, color: AppColors.textPrimary, size: 22)
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (value.isNotEmpty)
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      thickness: 1,
      color: AppColors.border,
      indent: 60,
    );
  }
}
