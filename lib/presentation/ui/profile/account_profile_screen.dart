import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:signals_flutter/signals_flutter.dart';

import '../../viewmodels/auth_viewmodel.dart';
import '../shared/account_avatar.dart';

class AccountProfileScreen extends SignalStatefulWidget {
  const AccountProfileScreen({super.key, required this.model});

  final AuthViewModel model;

  @override
  State<AccountProfileScreen> createState() => _AccountProfileScreenState();
}

class _AccountProfileScreenState extends State<AccountProfileScreen> {
  Future<void> _editPhoto({required bool remove}) async {
    final model = widget.model;
    final uid = model.user?.uid;
    String message;
    try {
      if (remove) {
        await model.removeProfilePhoto();
        message = 'Foto local removida.';
      } else {
        if (!await model.changeProfilePhoto()) return;
        message = 'Foto salva neste aparelho.';
      }
    } on FormatException catch (error) {
      message = error.message;
    } catch (_) {
      message = remove
          ? 'Não foi possível remover a foto. Tente novamente.'
          : 'Não foi possível salvar a foto. Tente novamente.';
    }
    if (mounted && model.user?.uid == uid) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _signOut() async {
    final model = widget.model;
    await model.signOut();
    final error = model.error;
    if (mounted && error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final model = widget.model;
    final user = model.user;
    final localPhoto = model.profilePhoto;
    final changingPhoto = model.isChangingProfilePhoto;
    final busy = changingPhoto || model.busy;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meu perfil'),
        leading: BackButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
      ),
      body: user == null
          ? const SizedBox.shrink()
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(
                              child: AccountAvatar(
                                user: user,
                                localPhoto: localPhoto,
                                radius: 48,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              user.name.isEmpty ? 'Minha conta' : user.name,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleLarge,
                            ),
                            if (user.email.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                user.email,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                            const SizedBox(height: 20),
                            FilledButton.icon(
                              onPressed: busy
                                  ? null
                                  : () => _editPhoto(remove: false),
                              icon: changingPhoto
                                  ? const SizedBox.square(
                                      dimension: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.photo_library_outlined),
                              label: const Text('Escolher foto da galeria'),
                            ),
                            if (localPhoto != null) ...[
                              const SizedBox(height: 8),
                              OutlinedButton(
                                onPressed: busy
                                    ? null
                                    : () => _editPhoto(remove: true),
                                child: Text(
                                  user.photo.isEmpty
                                      ? 'Remover foto local'
                                      : 'Restaurar foto do Google',
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            Text(
                              'A foto da galeria fica apenas neste aparelho.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: busy ? null : _signOut,
                      icon: const Icon(Icons.logout),
                      label: const Text('Sair da conta'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
