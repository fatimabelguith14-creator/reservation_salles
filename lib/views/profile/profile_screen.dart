import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../models/app_user.dart';
import '../../utils/app_theme.dart';
import '../../utils/image_utils.dart';
import '../../utils/validators.dart';
import '../../view_models/auth_view_model.dart';
import '../../view_models/profile_view_model.dart';

/// Écran Profil : photo (Cloudinary), nom, email, déconnexion.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final Stream<AppUser?> _userStream;

  @override
  void initState() {
    super.initState();
    _userStream = context.read<AuthViewModel>().authStateChanges;
  }

  void _showMessage(String text, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), backgroundColor: error ? Colors.red : Colors.green),
    );
  }

  /// Choix de la source (galerie / caméra), puis envoi sur Cloudinary.
  Future<void> _changePhoto() async {
    ImageSource? source = ImageSource.gallery;

    if (!kIsWeb) {
      source = await showModalBottomSheet<ImageSource>(
        context: context,
        builder: (ctx) => SafeArea(
          child: Wrap(children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choisir dans la galerie'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Prendre une photo'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
          ]),
        ),
      );
    }
    if (source == null) return;

    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 800,
      imageQuality: 80,
    );
    if (file == null || !mounted) return;

    final bytes = await file.readAsBytes();
    if (!mounted) return;
    final vm = context.read<ProfileViewModel>();
    final ok = await vm.updatePhoto(bytes, file.name);
    if (!mounted) return;
    ok
        ? _showMessage('Photo de profil mise à jour.')
        : _showMessage(vm.errorMessage ?? 'Erreur', error: true);
  }

  /// Boîte de dialogue pour modifier le nom.
  Future<void> _editName(String currentName) async {
    final controller = TextEditingController(text: currentName);
    final formKey = GlobalKey<FormState>();

    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Modifier le nom'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Nom complet'),
            validator: Validators.name,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx, controller.text.trim());
              }
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (newName == null || newName == currentName || !mounted) return;

    final vm = context.read<ProfileViewModel>();
    final ok = await vm.updateName(newName);
    if (!mounted) return;
    ok
        ? _showMessage('Nom mis à jour.')
        : _showMessage(vm.errorMessage ?? 'Erreur', error: true);
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      await context.read<AuthViewModel>().signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authVm = context.read<AuthViewModel>();
    final isUploading = context.watch<ProfileViewModel>().isLoading;

    return Scaffold(
      body: StreamBuilder<AppUser?>(
        stream: _userStream,
        initialData: authVm.currentUser,
        builder: (context, snapshot) {
          final user = snapshot.data;
          if (user == null) return const SizedBox.shrink();

          final name = user.displayName ?? '';
          final initial = (name.isNotEmpty ? name : user.email)
              .substring(0, 1)
              .toUpperCase();

          return ListView(
            padding: EdgeInsets.zero,
            children: [
              // ===== En-tête dégradé =====
              Container(
                padding: const EdgeInsets.fromLTRB(24, 56, 24, 32),
                decoration: const BoxDecoration(
                  gradient: AppColors.festiveGradient,
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
                ),
                child: Column(
                  children: [
                    Text(
                      'Mon profil',
                      style: GoogleFonts.greatVibes(
                        fontSize: 44,
                        color: AppColors.gold,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Avatar avec bordure dorée
                    Stack(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.gold,
                          ),
                          child: CircleAvatar(
                            radius: 60,
                            backgroundColor: AppColors.cream,
                            backgroundImage: user.photoUrl != null
                                ? NetworkImage(
                                    cloudinaryResize(user.photoUrl!, width: 300))
                                : null,
                            child: user.photoUrl == null
                                ? Text(initial,
                                    style: GoogleFonts.playfairDisplay(
                                        fontSize: 48, color: AppColors.plum))
                                : null,
                          ),
                        ),
                        if (isUploading)
                          const Positioned.fill(
                            child: CircleAvatar(
                              backgroundColor: Colors.black45,
                              child: CircularProgressIndicator(color: Colors.white),
                            ),
                          ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: IconButton.filled(
                            onPressed: isUploading ? null : _changePhoto,
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.gold,
                              foregroundColor: AppColors.plum,
                            ),
                            icon: const Icon(Icons.camera_alt),
                            tooltip: 'Changer la photo',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      name.isEmpty ? 'Invité' : name,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.email,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.8)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ===== Informations =====
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    _ProfileTile(
                      icon: Icons.person_outline,
                      title: 'Nom complet',
                      value: name.isEmpty ? 'Non renseigné' : name,
                      trailing: IconButton(
                        icon: const Icon(Icons.edit, color: AppColors.burgundy),
                        onPressed: isUploading ? null : () => _editName(name),
                      ),
                    ),
                    _ProfileTile(
                      icon: Icons.email_outlined,
                      title: 'Adresse email',
                      value: user.email,
                      trailing: user.emailVerified
                          ? const Tooltip(
                              message: 'Email vérifié',
                              child: Icon(Icons.verified, color: Colors.green),
                            )
                          : null,
                    ),
                    const SizedBox(height: 24),
                    OutlinedButton.icon(
                      onPressed: _logout,
                      icon: const Icon(Icons.logout, color: Colors.red),
                      label: const Text('Se déconnecter',
                          style: TextStyle(color: Colors.red)),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        side: const BorderSide(color: Colors.red),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Ligne d'information du profil (icône dorée + titre + valeur).
class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Widget? trailing;

  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.value,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: AppColors.gold.withValues(alpha: 0.2),
          child: Icon(icon, color: AppColors.burgundy),
        ),
        title: Text(title,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
        subtitle: Text(value,
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87)),
        trailing: trailing,
      ),
    );
  }
}