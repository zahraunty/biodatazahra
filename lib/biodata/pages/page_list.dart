import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:biodatazahra/models/biodata/mbiodata.dart';
import 'page_edit.dart'; 
import 'form_biodata.dart';

class PageListBiodata extends StatefulWidget {
  const PageListBiodata({super.key});

  @override
  State<PageListBiodata> createState() => _PageListBiodataState();
}

class _PageListBiodataState extends State<PageListBiodata> {
  // Ganti localhost:4306 jika port MySQL Anda 4306
  final String urlList = 'http://localhost/biodata/list.php';
  final String urlDelete = 'http://localhost/biodata/delete.php';

  Future<List<MBiodata>> getBiodata() async {
    try {
      final response = await http.get(Uri.parse(urlList));
      if (response.statusCode == 200) {
        return mBiodataFromJson(response.body);
      } else {
        throw Exception('Gagal memuat data');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // --- FUNGSI DETAIL DENGAN DESAIN DIALOG ---
  void _showDetailBiodata(MBiodata item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.blue.shade100,
              child: const Icon(Icons.person, size: 50, color: Colors.blue),
            ),
            const SizedBox(height: 10),
            const Text("Detail Biodata", style: TextStyle(fontWeight: FontWeight.bold)),
            Text(item.nama ?? "", style: const TextStyle(fontSize: 16, color: Colors.grey)),
            const Divider(),
          ],
        ),
        content: SingleChildScrollView(
          child: ListBody(
            children: [
              _buildDetailRow(Icons.email, "Email", item.email),
              _buildDetailRow(Icons.location_on, "Tempat Lahir", item.tplahir),
              _buildDetailRow(Icons.calendar_month, "Tanggal Lahir", item.tglahir),
              _buildDetailRow(Icons.wc, "Jenis Kelamin", item.kelamin),
              _buildDetailRow(Icons.mosque, "Agama", item.agama),
              _buildDetailRow(Icons.home, "Alamat", item.alamat),
            ],
          ),
        ),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Tombol EDIT
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                onPressed: () async {
                  Navigator.pop(context); // Tutup Detail
                  bool? updated = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => PageEditBiodata(data: item)),
                  );
                  if (updated == true) setState(() {});
                },
                child: const Text("EDIT", style: TextStyle(color: Colors.white)),
              ),
              // Tombol HAPUS
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () {
                  Navigator.pop(context); // Tutup Detail
                  _confirmDelete(item.id.toString(), item.nama!);
                },
                child: const Text("HAPUS", style: TextStyle(color: Colors.white)),
              ),
              // Tombol TUTUP
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("TUTUP"),
              ),
            ],
          )
        ],
      ),
    );
  }

  // Widget Pembantu untuk Baris Detail
  Widget _buildDetailRow(IconData icon, String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue, size: 20),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                Text(value ?? "-", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- FUNGSI HAPUS ---
  Future<void> _deleteData(String id) async {
    final response = await http.post(Uri.parse(urlDelete), body: {"id": id});
    final data = jsonDecode(response.body);
    if (data['status'] == "success") {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Data dihapus")));
    }
  }

  void _confirmDelete(String id, String nama) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Konfirmasi"),
        content: Text("Hapus data $nama?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          TextButton(onPressed: () { Navigator.pop(context); _deleteData(id); }, child: const Text("Ya, Hapus")),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daftar Biodata Lengkap"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<MBiodata>>(
        future: getBiodata(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Data Kosong"));
          }

          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              var item = snapshot.data![index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(item.nama ?? ""),
                  subtitle: Text(item.email ?? ""),
                  onTap: () => _showDetailBiodata(item), // Klik Muncul Detail
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (context) => const BiodataForm()));
          setState(() {});
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}