import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';

import 'Menu.dart';

class DetailGambar extends StatefulWidget {
  const DetailGambar({super.key});

  @override
  State<DetailGambar> createState() => _DetailGambarState();
}

class _DetailGambarState extends State<DetailGambar> {
  // ================= CONTROLLER =================
  final TextEditingController idPelangganC = TextEditingController();
  final TextEditingController statusLainC = TextEditingController();

  // ================= IMAGE =================
  final ImagePicker _picker = ImagePicker();
  File? fotoPekerjaan;

  // ================= STATE =================
  bool sending = false;
  String status = "Segel";

  String? waktuFoto;
  double? latitude;
  double? longitude;

  String? namaPetugas;
  String? wilayahUlp;

  // ================= CLOUDINARY =================
  final CloudinaryPublic cloudinary = CloudinaryPublic(
    'deixdgbne',
    'scanpln_unsigned',
    cache: false,
  );

  @override
  void initState() {
    super.initState();
    _getUserData();
  }

  @override
  void dispose() {
    idPelangganC.dispose();
    statusLainC.dispose();
    super.dispose();
  }

  // ================= GET USER DATA =================
  Future<void> _getUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final snap = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (snap.exists) {
      final data = snap.data()!;
      setState(() {
        namaPetugas = data['nama'];
        wilayahUlp = data['ulp'];
      });
    }
  }

  // ================= LOCATION =================
  Future<void> _getLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) return;

    final pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    latitude = pos.latitude;
    longitude = pos.longitude;
  }

  // ================= CAMERA =================
  Future<void> _ambilFoto() async {
    await _getLocation();

    final picked = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );

    if (picked != null) {
      setState(() {
        fotoPekerjaan = File(picked.path);
        waktuFoto =
            DateFormat('dd-MM-yyyy HH:mm:ss').format(DateTime.now());
      });
    }
  }

  // ================= UPLOAD CLOUDINARY =================
  Future<String?> _uploadFoto() async {
    if (fotoPekerjaan == null) return null;

    final res = await cloudinary.uploadFile(
      CloudinaryFile.fromFile(
        fotoPekerjaan!.path,
        folder: "scanPLN/Status",
      ),
    );

    return res.secureUrl;
  }

  // ================= SIMPAN DATA =================
  Future<void> _simpanData() async {
    if (sending) return;

    if (idPelangganC.text.trim().isEmpty) {
      _snack("ID Pelanggan wajib diisi", Colors.orange);
      return;
    }

    if (fotoPekerjaan == null) {
      _snack("Foto wajib diambil", Colors.orange);
      return;
    }

    setState(() => sending = true);

    try {
      final imageUrl = await _uploadFoto();
      if (imageUrl == null) throw "Upload gagal";

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw "User belum login";

      final finalStatus =
      status == "Lain-lain" ? statusLainC.text.trim() : status;

      await FirebaseFirestore.instance.collection("data_scan").add({
        "uid": user.uid,
        "nama_petugas": namaPetugas,
        "ulp": wilayahUlp,
        "id_pelanggan": idPelangganC.text.trim(),
        "status": finalStatus,
        "foto": imageUrl,
        "waktu_foto": waktuFoto,
        "latitude": latitude,
        "longitude": longitude,
        "created_at": FieldValue.serverTimestamp(),
      });

      _snack("Data berhasil disimpan", Colors.green);

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const Menu(namaUser: null)),
            (_) => false,
      );
    } catch (e) {
      debugPrint("Save error: $e");
      _snack("Gagal menyimpan data", Colors.red);
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Pekerjaan"),
        backgroundColor: const Color(0xFF0057A6),
        foregroundColor: Colors.white, // ⬅️ otomatis judul & icon jadi putih
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            /// ===== CARD PETUGAS =====
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _infoRow(Icons.person, "Petugas", namaPetugas),
                    const SizedBox(height: 10),
                    _infoRow(Icons.location_on, "Wilayah ULP", wilayahUlp),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            _input("ID Pelanggan", idPelangganC),

            const SizedBox(height: 12),
            const Text("Status", style: TextStyle(fontWeight: FontWeight.bold)),

            ...[
              "Segel",
              "Faktor K3",
              "Cabut",
              "Karpung",
              "Paskem",
              "Lain-lain"
            ].map(
                  (v) => RadioListTile(
                title: Text(v),
                value: v,
                groupValue: status,
                onChanged: (val) {
                  setState(() {
                    status = val!;
                    if (status != "Lain-lain") statusLainC.clear();
                  });
                },
              ),
            ),

            if (status == "Lain-lain")
              TextField(
                controller: statusLainC,
                decoration: const InputDecoration(
                  hintText: "Isi status lainnya",
                  border: OutlineInputBorder(),
                ),
              ),

            if (fotoPekerjaan != null) ...[
              const SizedBox(height: 12),
              Image.file(fotoPekerjaan!, height: 180),
              Text("Waktu : $waktuFoto"),
              Text("Koordinat : $latitude , $longitude"),
            ],

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: _ambilFoto,
              icon: const Icon(Icons.camera_alt, color: Colors.white),
              label: const Text("Ambil Foto",
                  style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0057A6),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 16),

            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.save, color: Colors.white),
                label: sending
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                  "SIMPAN DATA",
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: sending ? null : _simpanData,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= HELPER =================
  Widget _input(String hint, TextEditingController c) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        decoration: InputDecoration(
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String? value) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF0057A6)),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 12, color: Colors.black54)),
            Text(value ?? "-",
                style:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }
}
