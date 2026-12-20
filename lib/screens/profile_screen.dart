import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/auth_provider.dart';
import '../providers/favorite_provider.dart';
import '../providers/notes_provider.dart';
import '../providers/theme_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _profileImagePathKey = 'profile_image_path';
  static const _profileImageOwnerKey = 'profile_image_owner';

  String _imageFile = '';
  final ImagePicker picker = ImagePicker();
  String? _loadedImageFor;

  Future<void> _loadImage(String username) async {
    final preferences = await SharedPreferences.getInstance();
    var savedPath = preferences.getString('profile_image_$username') ?? '';
    if (savedPath.isEmpty) {
      final owner = preferences.getString(_profileImageOwnerKey);
      if (owner == null || owner == username) {
        savedPath = preferences.getString(_profileImagePathKey) ?? '';
      }
    }
    if (mounted && _loadedImageFor == username) {
      setState(() {
        _imageFile = savedPath;
      });
    }
  }

  Future<void> _getImage(ImageSource source, String username) async {
    try {
      final pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 720,
        maxHeight: 720,
        imageQuality: 80,
      );
      if (pickedFile == null) return;

      final imagePath = kIsWeb
          ? 'base64:${base64Encode(await pickedFile.readAsBytes())}'
          : pickedFile.path;

      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(_profileImagePathKey, imagePath);
      await preferences.setString(_profileImageOwnerKey, username);
      await preferences.setString('profile_image_$username', imagePath);

      if (mounted) {
        setState(() {
          _imageFile = imagePath;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            source == ImageSource.camera
                ? 'Kamera tidak tersedia pada perangkat ini.'
                : 'Gagal mengambil gambar dari galeri.',
          ),
        ),
      );
    }
  }

  Future<void> _removeImage(String username) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove('profile_image_$username');
    if (preferences.getString(_profileImageOwnerKey) == username) {
      await preferences.remove(_profileImagePathKey);
      await preferences.remove(_profileImageOwnerKey);
    }
    if (mounted) {
      setState(() {
        _imageFile = '';
      });
    }
  }

  void _showPicker(String username) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text(
                  'Sumber Gambar',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Galeri'),
                onTap: () {
                  Navigator.of(context).pop();
                  _getImage(ImageSource.gallery, username);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Kamera'),
                onTap: () {
                  Navigator.of(context).pop();
                  _getImage(ImageSource.camera, username);
                },
              ),
              if (_imageFile.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.delete_outline),
                  title: const Text('Hapus Foto'),
                  onTap: () {
                    Navigator.of(context).pop();
                    _removeImage(username);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  ImageProvider? _buildProfileImage() {
    if (_imageFile.isEmpty) return null;
    if (_imageFile.startsWith('base64:')) {
      return MemoryImage(base64Decode(_imageFile.substring(7)));
    }
    if (kIsWeb) {
      return NetworkImage(_imageFile);
    }
    final file = File(_imageFile);
    if (!file.existsSync()) return null;
    return FileImage(file);
  }

  Future<void> _changeName(String name) async {
    final controller = TextEditingController(text: name);
    final newName = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Ubah nama'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Nama lengkap'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
    controller.dispose();

    if (!mounted) return;
    if (newName != null && newName.isNotEmpty) {
      await context.read<AuthProvider>().updateName(newName);
    }
  }

  Future<void> _signOut() async {
    context.read<FavoriteProvider>().clearAll();
    context.read<NotesProvider>().clearAll();
    final auth = context.read<AuthProvider>();
    final messenger = ScaffoldMessenger.of(context);
    await auth.signOut();
    if (mounted) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Anda telah keluar.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final username = auth.currentUsername;

    if (username == null) {
      _imageFile = '';
      _loadedImageFor = null;
      return Scaffold(
        appBar: AppBar(title: const Text('Profil')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Masuk untuk melihat profil Anda.'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/signin');
                },
                child: const Text('Masuk'),
              ),
            ],
          ),
        ),
      );
    }

    if (_loadedImageFor != username) {
      _loadedImageFor = username;
      _loadImage(username);
    }

    final profileImage = _buildProfileImage();
    final favorites = context.watch<FavoriteProvider>();
    final notes = context.watch<NotesProvider>();
    final theme = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.secondaryContainer,
                  backgroundImage: profileImage,
                  child: profileImage == null
                      ? const Icon(Icons.person, size: 48)
                      : null,
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: IconButton.filled(
                    tooltip: 'Ubah foto profil',
                    onPressed: () => _showPicker(username),
                    icon: const Icon(Icons.camera_alt_outlined),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              auth.fullname ?? username,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          Center(child: Text('@$username')),
          const SizedBox(height: 20),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.favorite_outline),
                  title: const Text('Desa favorit'),
                  trailing: Text('${favorites.count}'),
                ),
                ListTile(
                  leading: const Icon(Icons.sticky_note_2_outlined),
                  title: const Text('Catatan'),
                  trailing: Text('${notes.count}'),
                ),
              ],
            ),
          ),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Ubah nama'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _changeName(auth.fullname ?? ''),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Mode gelap'),
                  value: theme.mode == ThemeMode.dark,
                  onChanged: (_) => theme.toggle(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
            label: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}
