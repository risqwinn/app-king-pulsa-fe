import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:king_pulsa/utils/color.dart';

class ServicePage extends StatelessWidget {
  const ServicePage({super.key});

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
          'Hubungi Kami',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: Stack(
        children: [
          Container(
            height: 140,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.textPrimary, Color(0xFF333333)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            children: [
              _serviceCard(
                title: "Divisi Pertanyaan",
                description: "Pertanyaan seputar penggunaan aplikasi.",
                onTap: () {
                  // buka whatsapp
                },
              ),

              const SizedBox(height: 20),

              _serviceCard(
                title: "Divisi Transaksi",
                description:
                    "Menangani masalah yang terjadi ketika melakukan pembelian produk.",
                onTap: () {
                  // buka whatsapp
                },
              ),

              const SizedBox(height: 20),

              _serviceCard(
                title: "Divisi Deposit",
                description:
                    "Menangani masalah yang terjadi ketika melakukan pengisian saldo.",
                onTap: () {
                  // buka whatsapp
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _serviceCard({
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x10000000),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: AppColors.primaryGold.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.support_agent,
                size: 35,
                color: AppColors.primaryGold,
              ),
            ),

            const SizedBox(width: 20),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    description,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
