import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class InformasiAplikasi extends StatelessWidget {
  const InformasiAplikasi({super.key});

  Future<void> _openWhatsApp(BuildContext context) async {
    const String phoneNumber = '6281804033089';
    const String message = 'Halo Pengembang Aplikasi Tusbung';

    final Uri appUri =
    Uri.parse('whatsapp://send?phone=$phoneNumber&text=$message');
    final Uri webUri = Uri.parse(
      'https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}',
    );

    try {
      if (await canLaunchUrl(appUri)) {
        await launchUrl(appUri, mode: LaunchMode.externalApplication);
      } else if (await canLaunchUrl(webUri)) {
        await launchUrl(webUri, mode: LaunchMode.externalApplication);
      } else {
        _snack(context);
      }
    } catch (_) {
      _snack(context);
    }
  }

  void _snack(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('WhatsApp tidak tersedia')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text('Informasi Aplikasi'),
        centerTitle: true,
        backgroundColor: const Color(0xFF0057A6),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// ================= HEADER =================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0057A6), Color(0xFF1E88E5)],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TUSBUNG',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Aplikasi Pendataan Lapangan',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// ================= INFORMASI =================
            Expanded(
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        _SectionTitle(
                          icon: Icons.info_outline,
                          title: "Deskripsi Aplikasi",
                        ),
                        SizedBox(height: 8),
                        Text(
                          "Aplikasi Tusbung merupakan aplikasi mobile yang digunakan oleh petugas "
                              "lapangan untuk melakukan pendataan status pekerjaan pelanggan. "
                              "Petugas dapat mencatat ID pelanggan, mengambil foto kondisi lapangan, "
                              "serta merekam lokasi koordinat GPS dan waktu pengambilan data "
                              "secara real-time.",
                          textAlign: TextAlign.justify,
                        ),

                        SizedBox(height: 18),

                        _SectionTitle(
                          icon: Icons.check_circle_outline,
                          title: "Fungsi Utama",
                        ),
                        SizedBox(height: 8),
                        _Bullet("Pendataan ID pelanggan"),
                        _Bullet("Pengambilan foto status pekerjaan"),
                        _Bullet("Perekaman koordinat GPS & timestamp"),
                        _Bullet("Penyimpanan data ke database"),
                        _Bullet("Riwayat dan detail pekerjaan petugas"),

                        SizedBox(height: 18),

                        _SectionTitle(
                          icon: Icons.star_outline,
                          title: "Manfaat Aplikasi",
                        ),
                        SizedBox(height: 8),
                        _Bullet("Meningkatkan akurasi data lapangan"),
                        _Bullet("Mempermudah monitoring pekerjaan petugas"),
                        _Bullet("Mempercepat proses pelaporan"),
                        _Bullet("Data terintegrasi dan tersimpan dengan aman"),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            /// ================= KONTAK =================
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () => _openWhatsApp(context),
                icon: const Icon(Icons.chat, color: Colors.white),
                label: const Text(
                  'Kontak Pengembang',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ================= SECTION TITLE =================
class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionTitle({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF0057A6)),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

/// ================= BULLET =================
class _Bullet extends StatelessWidget {
  final String text;

  const _Bullet(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("• ",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
