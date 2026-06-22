import 'package:flutter/material.dart';
import 'package:rest_api_test/models/mahasiswa.dart';
import 'package:rest_api_test/services/api_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() =>
      _HomePageState();
}

class _HomePageState extends State<HomePage>{
    final nimController = TextEditingController();
    final namaController = TextEditingController();

    List<Mahasiswa> mahasiswaList = [];

    bool isLoading = true;
    bool isEdit = false;
    int? selectedId;

    @override
    void initState() {
        super.initState();
        getData();
    }

    // Get Data
    Future<void> getData() async {
        setState(() {
            isLoading = true;
        });

        try {
            mahasiswaList = await ApiService.getMahasiswa();
        } catch (e) {
            ScaffoldMessenger.of(context)
                .showSnackBar(
                    SnackBar(content: Text('Error: $e'))
                );
        };
        setState(() {
          isLoading = false;
        });
    }

    //Tambah Data
    Future<void> tambahData() async {
        if(nimController.text.isEmpty || namaController.text.isEmpty){
            ScaffoldMessenger.of(
                context,
            ).showSnackBar(const SnackBar(content: Text('Data wajib diisi')));
            return;
        }

        if (isEdit) {
          bool success = await ApiService.updateMahasiswa(
            id: selectedId!,
            nim: nimController.text,
            nama: namaController.text
          );

          if (success) {
            setState(() {
              isEdit = false;
              selectedId = null;
            });

            nimController.clear();
            namaController.clear();

            getData();

            ScaffoldMessenger.of(context,
            ).showSnackBar(const SnackBar(content: Text('Data berhasil di Update')));
          }
          return;
        }

        bool success = await ApiService.tambahMahasiswa (
            nim: nimController.text,
            nama: namaController.text
        );

        //Jika Sukses
        if(success) {
            nimController.clear(); //Kosongkan Form nim
            namaController.clear(); //Kosongkan Form nama

            getData(); //reload ambil data yang kita input muncul !!!
            // Pesan
            ScaffoldMessenger.of(
                context,
            ).showSnackBar(const SnackBar(content: Text('Data Berhasil Disimpan')));
        } else {
            ScaffoldMessenger.of(
                context,
            ).showSnackBar(const SnackBar(content: Text('Gagal Menyimpan Data !')));
        }
    }

    Future<void> hapusData(int id) async {
      bool success = await ApiService.deleteMahasiswa(id);

      if(success) {
        getData();

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Data berhasil di hapus')));
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Gagal Menghapus Data')));
      }
    }

    void konfirmasiHapus(int id) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('konfirmasi'),

            content: const Text('Yakin ingin menghapus data?'),

            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('batal'),
              ),

              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  hapusData(id);
                },
                child: const Text('Hapus'),
              ),
            ],
          );
        }
      );
    }


    void editData (Mahasiswa data) {
      setState(() {
        isEdit = true;
        selectedId = data.id;
      });

      nimController.text = data.nim;
      namaController.text = data.nama;
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(
                title: const Text("REST API FLUTTER"),
            ),

            body: RefreshIndicator(
                onRefresh: getData,
                child: Padding(
                    padding:
                        const EdgeInsets.all(16),
                        child: Column(
                            children: [
                                TextField(
                                    controller: nimController,
                                    decoration: const InputDecoration(
                                        labelText: 'NIM',
                                        border: OutlineInputBorder()
                                    ),
                                ),

                                const SizedBox(height: 12),

                                TextField(
                                    controller: namaController,
                                    decoration: const InputDecoration(
                                        labelText: 'Nama',
                                        border: OutlineInputBorder(),
                                    )
                                ),

                                const SizedBox(height: 12),

                                SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                        onPressed: tambahData,
                                        child: Text(isEdit ? 'Update' : 'Simpan')
                                        ),
                                ),

                                const SizedBox(height: 20),

                                Expanded(child: isLoading ? const Center(
                                    child: CircularProgressIndicator(),
                                ): ListView.builder(
                                    itemCount: mahasiswaList.length,
                                    itemBuilder: (context, index) {
                                        final data = mahasiswaList[index];

                                        //Tampilan Card
                                        return Card(
                                            child:
                                                ListTile(
                                                    leading: CircleAvatar(
                                                        child: Text('${data.id}')
                                                    ),
                                                    title: Text(data.nama),
                                                    subtitle: Text(data.nim),

                                                    trailing: Row(
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        IconButton(
                                                          icon: const Icon(Icons.edit),
                                                          onPressed: () {
                                                            editData(data);
                                                          },
                                                        ),

                                                        IconButton(
                                                          icon: const Icon(Icons.delete),
                                                          onPressed: () {
                                                            konfirmasiHapus(data.id);
                                                          },
                                                        )
                                                      ],
                                                    ),
                                                ),
                                            );
                                        },
                                    )
                                )
                            ],
                        )
                    )
            )
        );
    }
}   