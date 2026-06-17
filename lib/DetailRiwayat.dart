import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

class DetailRiwayat extends StatelessWidget {
  final String documentId;

  const DetailRiwayat({super.key, required this.documentId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text("Detail Riwayat"),
        backgroundColor: const Color(0xFF0057A6),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection("data_scan")
            .doc(documentId)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Data tidak ditemukan"));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          final double lat =
          (data['latitude'] is num) ? data['latitude'].toDouble() : 0.0;
          final double lng =
          (data['longitude'] is num) ? data['longitude'].toDouble() : 0.0;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                /// ================= FOTO =================
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.network(
                    data['foto'],
                    height: 220,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    loadingBuilder: (c, w, p) =>
                    p == null
                        ? w
                        : const SizedBox(
                      height: 220,
                      child: Center(
                          child: CircularProgressIndicator()),
                    ),
                    errorBuilder: (_, __, ___) => const SizedBox(
                      height: 220,
                      child: Center(child: Icon(Icons.broken_image, size: 60)),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                /// ================= DATA =================
                _infoCard([
                  _infoRow(Icons.confirmation_number, "ID Pelanggan",
                      data['id_pelanggan']),
                  _infoRow(Icons.person, "Petugas", data['nama_petugas']),
                  _infoRow(Icons.location_city, "ULP", data['ulp']),
                  _infoRow(
                      Icons.assignment_turned_in, "Status", data['status']),
                  _infoRow(Icons.access_time, "Waktu Foto", data['waktu_foto']),
                  _infoRow(Icons.gps_fixed, "Koordinat", "$lat , $lng"),
                ]),

                const SizedBox(height: 20),

                /// ================= BUTTON MAP =================
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: lat == 0 || lng == 0
                        ? null
                        : () => _openMap(context, lat, lng),
                    icon: const Icon(Icons.map, color: Colors.white),
                    label: const Text(
                      "Buka Lokasi",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      disabledBackgroundColor: Colors.grey,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// ================= CARD DATA =================
  Widget _infoCard(List<Widget> children) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: children),
      ),
    );
  }

  /// ================= ROW =================
  Widget _infoRow(IconData icon, String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF0057A6)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 12, color: Colors.black54)),
                Text(
                  value?.toString() ?? "-",
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ================= OPEN MAP (APP → WEB FALLBACK) =================
  Future<void> _openMap(
      BuildContext context, double lat, double lng) async {
    final Uri googleMapsWeb = Uri.parse(
        "https://www.google.com/maps/search/?api=1&query=$lat,$lng");

    try {
      // LANGSUNG buka web (pasti ada)
      await launchUrl(
        googleMapsWeb,
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Tidak dapat membuka peta"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
