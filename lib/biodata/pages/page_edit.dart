import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:biodatazahra/models/biodata/mbiodata.dart';

class PageEditBiodata extends StatefulWidget {
  final MBiodata data; // Menerima data biodata yang akan diedit
  const PageEditBiodata({super.key, required this.data});

  @override
  _PageEditBiodataState createState() => _PageEditBiodataState();
}

class _PageEditBiodataState extends State<PageEditBiodata> {
  final _formKey = GlobalKey<FormState>();
  
  // Controller diisi dengan data awal dari parameter widget
  late TextEditingController _namaController;
  late TextEditingController _emailController;
  late TextEditingController _alamatController;
  late TextEditingController _tplahirController;
  late TextEditingController _tglController;
  
  String? _kelamin;
  String? _agama;

  final List<String> _listKelamin = ["Laki-laki", "Perempuan"];
  final List<String> _listAgama = ["Islam", "Katholik", "Protestan", "Hindu", "Budha", "Khonghucu", "Kepercayaan"];

  @override
  void initState() {
    super.initState();
    // Inisialisasi controller dengan data yang sudah ada
    _namaController = TextEditingController(text: widget.data.nama);
    _emailController = TextEditingController(text: widget.data.email);
    _alamatController = TextEditingController(text: widget.data.alamat);
    _tplahirController = TextEditingController(text: widget.data.tplahir);
    _tglController = TextEditingController(text: widget.data.tglahir);
    _kelamin = widget.data.kelamin;
    _agama = widget.data.agama;
  }

  Future<void> _updateData() async {
    if (_formKey.currentState!.validate()) {
      showDialog(context: context, builder: (context) => const Center(child: CircularProgressIndicator()));

      try {
        var response = await http.post(
          Uri.parse('http://localhost/biodata/update.php'), // Sesuai file update.php Anda
          body: {
            "id": widget.data.id, // ID sebagai kunci update
            "nama": _namaController.text,
            "email": _emailController.text,
            "alamat": _alamatController.text,
            "tplahir": _tplahirController.text,
            "tglahir": _tglController.text,
            "kelamin": _kelamin,
            "agama": _agama,
          },
        );

        Navigator.pop(context); // Tutup loading
        var res = jsonDecode(response.body);
        if (res['status'] == "success") {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Perubahan berhasil disimpan!")));
          Navigator.pop(context, true); // Kembali ke list dengan tanda sukses
        }
      } catch (e) {
        Navigator.pop(context);
        print("Error: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Biodata"), backgroundColor: Colors.orange),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              _buildField(_namaController, "Nama Lengkap", Icons.person),
              const SizedBox(height: 15),
              _buildField(_tplahirController, "Tempat Lahir", Icons.location_city),
              const SizedBox(height: 15),
              _buildDateField(),
              const SizedBox(height: 15),
              _buildDropdown("Agama", _agama, _listAgama, (v) => setState(() => _agama = v)),
              const SizedBox(height: 15),
              _buildDropdown("Jenis Kelamin", _kelamin, _listKelamin, (v) => setState(() => _kelamin = v)),
              const SizedBox(height: 15),
              _buildField(_alamatController, "Alamat", Icons.home, maxLines: 2),
              const SizedBox(height: 15),
              _buildField(_emailController, "Email", Icons.email),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
                  onPressed: _updateData,
                  child: const Text("SIMPAN PERUBAHAN", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget pendukung (Field, Date, Dropdown)
  Widget _buildField(TextEditingController controller, String label, IconData icon, {int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))),
      validator: (v) => v!.isEmpty ? "$label wajib diisi" : null,
    );
  }

  Widget _buildDateField() {
    return TextFormField(
      controller: _tglController,
      readOnly: true,
      decoration: InputDecoration(labelText: 'Tanggal Lahir', prefixIcon: const Icon(Icons.calendar_today), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))),
      onTap: () async {
        DateTime? picked = await showDatePicker(context: context, initialDate: DateTime.parse(widget.data.tglahir!), firstDate: DateTime(1950), lastDate: DateTime.now());
        if (picked != null) _tglController.text = DateFormat('yyyy-MM-dd').format(picked);
      },
    );
  }

  Widget _buildDropdown(String label, String? val, List<String> items, ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(labelText: label, border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))),
      value: val,
      items: items.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
      onChanged: onChanged,
    );
  }
}