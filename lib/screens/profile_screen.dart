
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/local_storage_service.dart';
import '../services/theme_service.dart';
import 'register_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, String> _userData = {};
  bool _loading = true;

  String? _avatarPath;

  final List<String> _avatars = [
    'assets/images/profile1.png',
    'assets/images/profile2.png',
    'assets/images/profile3.png',
  ];

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final data = await LocalStorageService.loadUserData();

    final prefs = await SharedPreferences.getInstance();
    final avatar = prefs.getString('profileAvatar');

    if (!mounted) return;

    setState(() {
      _userData = data;
      _avatarPath = avatar;
      _loading = false;
    });
  }

  Future<void> _editProfile() async {
    final nameController = TextEditingController(
      text: _userData['name'] ?? '',
    );

    final emailController = TextEditingController(
      text: _userData['email'] ?? '',
    );

    final formKey = GlobalKey<FormState>();

    String? selectedAvatar = _avatarPath;

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Редагування профілю'),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: "Ім'я",
                            prefixIcon: Icon(Icons.person),
                          ),
                          validator: (value) {
                            if (value == null ||
                                value.trim().length < 2) {
                              return "Введіть коректне ім'я";
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 15),

                        TextFormField(
                          controller: emailController,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.email),
                          ),
                          validator: (value) {
                            if (value == null ||
                                !RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                                    .hasMatch(value.trim())) {
                              return 'Введіть коректний email';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 25),

                        const Text(
                          'Виберіть аватарку',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        GridView.builder(
                          shrinkWrap: true,
                          physics:
                          const NeverScrollableScrollPhysics(),
                          itemCount: _avatars.length,
                          gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 1,
                          ),
                          itemBuilder: (context, index) {
                            final avatar = _avatars[index];
                            final isSelected =
                                selectedAvatar == avatar;

                            return InkWell(
                              borderRadius: BorderRadius.circular(50),
                              onTap: () {
                                setDialogState(() {
                                  selectedAvatar = avatar;
                                });
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected
                                        ? Theme.of(context)
                                        .colorScheme
                                        .primary
                                        : Colors.grey,
                                    width: isSelected ? 4 : 1,
                                  ),
                                ),
                                padding: const EdgeInsets.all(3),
                                child: ClipOval(
                                  child: Image.asset(
                                    avatar,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) {
                                      return const Icon(
                                        Icons.person,
                                        size: 45,
                                      );
                                    },
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text('Скасувати'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      Navigator.pop(dialogContext, true);
                    }
                  },
                  child: const Text('Зберегти'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == true) {
      await LocalStorageService.saveUserData(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
      );

      final prefs = await SharedPreferences.getInstance();

      if (selectedAvatar != null) {
        await prefs.setString('profileAvatar', selectedAvatar!);
      }

      await _loadProfile();
    }

    nameController.dispose();
    emailController.dispose();
  }

  Future<void> _logout() async {
    await LocalStorageService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const RegisterScreen(),
      ),
          (route) => false,
    );
  }

  Widget _buildAvatar() {
    if (_avatarPath != null && _avatarPath!.isNotEmpty) {
      return CircleAvatar(
        radius: 55,
        backgroundColor: const Color(0xFFD7CCC8),
        backgroundImage: AssetImage(_avatarPath!),
      );
    }

    return const CircleAvatar(
      radius: 55,
      backgroundColor: Color(0xFFD7CCC8),
      child: Icon(
        Icons.person,
        size: 65,
        color: Color(0xFF795548),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 25),

          _buildAvatar(),

          const SizedBox(height: 20),

          Text(
            _userData['name'] ?? '',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text('Користувач ресторану'),

          const SizedBox(height: 30),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person),
                  title: const Text("Ім'я"),
                  subtitle: Text(_userData['name'] ?? ''),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.email),
                  title: const Text('Email'),
                  subtitle: Text(_userData['email'] ?? ''),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          ValueListenableBuilder<ThemeMode>(
            valueListenable: ThemeService.themeMode,
            builder: (context, currentTheme, child) {
              final isDark = currentTheme == ThemeMode.dark;

              return Card(
                child: SwitchListTile(
                  secondary: Icon(
                    isDark ? Icons.dark_mode : Icons.light_mode,
                  ),
                  title: const Text('Темна тема'),
                  subtitle: Text(
                    isDark ? 'Увімкнено' : 'Вимкнено',
                  ),
                  value: isDark,
                  onChanged: ThemeService.toggleTheme,
                ),
              );
            },
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _editProfile,
              icon: const Icon(Icons.edit),
              label: const Text('Редагувати профіль'),
            ),
          ),

          const SizedBox(height: 10),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout),
              label: const Text('Вийти з облікового запису'),
            ),
          ),
        ],
      ),
    );
  }
}
