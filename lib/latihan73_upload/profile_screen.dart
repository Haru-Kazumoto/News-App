import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/api_exception.dart';
import 'upload_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _picker = ImagePicker();
  final _upload = UploadService();
  File? _fotoBaru;
  String? _urlFoto;
  bool _mengunggah = false;
  double _progres = 0;

  void _pilihSumber() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Kamera'),
              onTap: () {
                Navigator.pop(context);
                _ambilFoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galeri'),
              onTap: () {
                Navigator.pop(context);
                _ambilFoto(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _ambilFoto(ImageSource sumber) async {
    final foto = await _picker.pickImage(source: sumber);
    if (foto == null) return;

    final file = File(foto.path);
    final ukuran = await file.length();
    if (!mounted) return;

    if (ukuran > 2 * 1024 * 1024) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ukuran foto maksimal 2 MB'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _fotoBaru = file;
    });
  }

  Future<void> _simpan() async {
    setState(() {
      _mengunggah = true;
      _progres = 0;
    });

    try {
      final url = await _upload.uploadFoto(_fotoBaru!.path, (terkirim, total) {
        if (total <= 0 || !mounted) return;
        setState(() {
          _progres = terkirim / total;
        });
      });
      if (!mounted) return;
      setState(() {
        _urlFoto = url;
        _fotoBaru = null;
        _mengunggah = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Foto profil diperbarui')),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _mengunggah = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: Colors.red),
      );
    }
  }

  void _batal() {
    setState(() {
      _fotoBaru = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Latihan 7.3 Upload')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_fotoBaru != null)
                ClipOval(
                  child: Image.file(
                    _fotoBaru!,
                    width: 140,
                    height: 140,
                    fit: BoxFit.cover,
                  ),
                )
              else
                CircleAvatar(
                  radius: 70,
                  backgroundImage: _urlFoto != null
                      ? NetworkImage(_urlFoto!)
                      : null,
                  child: _urlFoto == null
                      ? const Icon(Icons.person, size: 70)
                      : null,
                ),
              const SizedBox(height: 16),
              const Text(
                'Foto Profil',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              if (_fotoBaru == null)
                ElevatedButton.icon(
                  onPressed: _pilihSumber,
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('Ganti Foto'),
                )
              else if (_mengunggah) ...[
                LinearProgressIndicator(value: _progres),
                const SizedBox(height: 8),
                Text('${(_progres * 100).toStringAsFixed(0)}%'),
              ] else
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    OutlinedButton(
                      onPressed: _batal,
                      child: const Text('Batal'),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: _simpan,
                      child: const Text('Simpan'),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
