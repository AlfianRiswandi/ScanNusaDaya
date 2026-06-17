import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'DetailRiwayat.dart';

class Riwayat extends StatelessWidget {
  const Riwayat({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text("Riwayat Scan"),
        centerTitle: true,
        backgroundColor: const Color(0xFF0057A6),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('data_scan')
            .where('uid', isEqualTo: user.uid)
            .orderBy('created_at', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "Belum ada riwayat scan",
                style: TextStyle(color: Colors.black54),
              ),
            );
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;

              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          DetailRiwayat(documentId: docs[index].id),
                    ),
                  );
                },
                child: Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// ===== HEADER =====
                        Row(
                          children: [
                            const Icon(Icons.confirmation_number,
                                color: Color(0xFF0057A6)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "ID Pelanggan ${data['id_pelanggan']}",
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            _statusChip(data['status']),
                          ],
                        ),

                        const SizedBox(height: 12),

                        /// ===== BODY =====
                        _infoRow(
                          Icons.location_city,
                          "ULP",
                          data['ulp'],
                        ),
                        const SizedBox(height: 6),
                        _infoRow(
                          Icons.access_time,
                          "Waktu",
                          data['waktu_foto'],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// ================= INFO ROW =================
  Widget _infoRow(IconData icon, String label, dynamic value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.black54),
        const SizedBox(width: 8),
        Text(
          "$label : ",
          style: const TextStyle(color: Colors.black54),
        ),
        Expanded(
          child: Text(
            value?.toString() ?? "-",
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  /// ================= STATUS CHIP =================
  Widget _statusChip(String status) {
    Color color;

    switch (status) {
      case "Segel":
        color = Colors.blue;
        break;
      case "Cabut":
        color = Colors.red;
        break;
      case "Paskem":
        color = Colors.orange;
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
