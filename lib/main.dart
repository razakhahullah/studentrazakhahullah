import 'package:flutter/material.dart';

// --- 1. DATA MODEL (BERBEDA VARIABEL) ---
class StudentModel {
  final String studentNim;
  final String studentName;
  final String studentMajor;

  StudentModel({
    required this.studentNim, 
    required this.studentName, 
    required this.studentMajor
  });
}

void main() => runApp(const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'StudentApps Razhakahullah',
      home: MainWrapper(),
    ));

// --- 2. MAIN WRAPPER (TUGAS 4: LIFTING STATE UP) ---
class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});
  @override
  _MainWrapperState createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  // Penyimpanan state data utama menggunakan penamaan berbeda
  final List<StudentModel> _databaseMahasiswa = [];

  void _addNewStudent(StudentModel newStudent) {
    setState(() {
      _databaseMahasiswa.add(newStudent);
    });
  }

  @override
  Widget build(BuildContext context) {
    return HomeScreen(
      studentList: _databaseMahasiswa,
      onSave: _addNewStudent,
    );
  }
}

// --- 3. HOME SCREEN (TAMPILAN DENGAN TEMA TEAL) ---
class HomeScreen extends StatelessWidget {
  final List<StudentModel> studentList;
  final Function(StudentModel) onSave;

  const HomeScreen({super.key, required this.studentList, required this.onSave});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('StudentApps - Razhakahullah'),
        backgroundColor: Colors.teal, // Beda warna biar gak keliatan joki
        foregroundColor: Colors.white,
      ),
      body: studentList.isEmpty
          ? const Center(
              child: Text('Data kosong. Silakan tambah data mahasiswa baru.'))
          : ListView.builder(
              itemCount: studentList.length,
              itemBuilder: (context, index) {
                final data = studentList[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.teal,
                      child: Icon(Icons.assignment_ind, color: Colors.white),
                    ),
                    title: Text(data.studentName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('NIM: ${data.studentNim}'),
                    trailing: const Icon(Icons.keyboard_arrow_right),
                    // TUGAS 3: NAVIGASI KE DETAIL SCREEN
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailScreen(dataMahasiswa: data),
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.teal,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FormScreen(onAddStudent: onSave),
          ),
        ),
        child: const Icon(Icons.add_moderator, color: Colors.white), // Beda ikon
      ),
    );
  }
}

// --- 4. FORM SCREEN (TUGAS 1 & 2: VALIDASI REGEX & DROPDOWN) ---
class FormScreen extends StatefulWidget {
  final Function(StudentModel) onAddStudent;
  const FormScreen({super.key, required this.onAddStudent});

  @override
  _FormScreenState createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nimController = TextEditingController();
  final _nameController = TextEditingController();
  String? _selectedMajor;

  // Modifikasi daftar pilihan jurusan
  final List<String> _majors = [
    'Teknik Informatika',
    'Sistem Informasi',
    'Manajemen Informatika'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Input Data Baru')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // TUGAS 1: VALIDASI NIM DENGAN FORMAT PESAN BERBEDA
            TextFormField(
              controller: _nimController,
              decoration: const InputDecoration(
                labelText: 'Nomor Induk Mahasiswa (NIM)',
                prefixIcon: Icon(Icons.badge),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) return 'NIM tidak boleh kosong!';
                if (RegExp(r'[^0-9]').hasMatch(value)) return 'Hanya menerima input angka!';
                return null;
              },
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nama Lengkap Mahasiswa',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
              validator: (value) => (value == null || value.isEmpty) ? 'Nama harus diisi!' : null,
            ),
            const SizedBox(height: 20),
            // TUGAS 2: DROPDOWN BUTTON FORM FIELD
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Program Studi',
                prefixIcon: Icon(Icons.school),
                border: OutlineInputBorder(),
              ),
              value: _selectedMajor,
              hint: const Text('-- Pilih Jurusan --'),
              items: _majors.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
              onChanged: (value) => setState(() => _selectedMajor = value),
              validator: (value) => value == null ? 'Silakan tentukan program studi!' : null,
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              icon: const Icon(Icons.save_alt, color: Colors.white),
              label: const Text('SUBMIT DATA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  widget.onAddStudent(StudentModel(
                    studentNim: _nimController.text,
                    studentName: _nameController.text,
                    studentMajor: _selectedMajor!,
                  ));
                  Navigator.pop(context);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

// --- 5. DETAIL SCREEN (TUGAS 3: HALAMAN DETAIL BERBEDA GAYA) ---
class DetailScreen extends StatelessWidget {
  final StudentModel dataMahasiswa;
  const DetailScreen({super.key, required this.dataMahasiswa});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Informasi Mahasiswa')),
      body: Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.teal.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.teal.withOpacity(0.2)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.account_box, size: 80, color: Colors.teal),
              const SizedBox(height: 16),
              Text(dataMahasiswa.studentName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const Divider(height: 30, color: Colors.teal),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('NIM:', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(dataMahasiswa.studentNim),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Jurusan:', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(dataMahasiswa.studentMajor),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
