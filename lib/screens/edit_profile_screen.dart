import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../app/app_scope.dart';
import '../core/theme/koteyo_tokens.dart';
import '../core/utils/validators.dart';
import '../ui/ui.dart';

/// Modification du profil local. En mode [isSetup], sert aussi à créer le
/// profil depuis l'écran de bienvenue.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, this.isSetup = false});

  final bool isSetup;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _picker = ImagePicker();

  late final TextEditingController _name;
  late final TextEditingController _handle;
  late final TextEditingController _bio;

  String? _pickedAvatar;
  bool _removeAvatar = false;
  bool _saving = false;
  bool _initialized = false;

  String? _nameError;
  String? _handleError;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController();
    _handle = TextEditingController();
    _bio = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_initialized) return;
    _initialized = true;

    final profile = AppScope.read(context).profile;
    if (profile != null) {
      _name.text = profile.displayName;
      _handle.text = normalizeHandle(profile.handle);
      _bio.text = profile.bio;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _handle.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        imageQuality: 85,
      );

      if (file == null || !mounted) return;

      setState(() {
        _pickedAvatar = file.path;
        _removeAvatar = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = 'Impossible de choisir cette image : $error');
    }
  }

  Future<void> _save() async {
    final nameError = validateDisplayName(_name.text);
    final handleError = validateHandle(_handle.text);

    setState(() {
      _nameError = nameError;
      _handleError = handleError;
      _error = null;
    });

    if (nameError != null || handleError != null) return;

    final app = AppScope.read(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _saving = true);

    try {
      await app.saveProfile(
        displayName: _name.text,
        handle: _handle.text,
        bio: _bio.text,
        newAvatarSourcePath: _pickedAvatar,
        removeAvatar: _removeAvatar,
      );

      if (widget.isSetup) {
        await app.completeOnboarding();
      }

      navigator.pop();
      if (!widget.isSetup) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Profil enregistré.')),
        );
      }
    } on ArgumentError catch (error) {
      if (!mounted) return;
      final message = '${error.message}';
      setState(() {
        _saving = false;
        if (message.contains('pseudo')) {
          _handleError = message;
        } else {
          _error = message;
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Enregistrement impossible : $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final profile = app.profile;

    final avatarPath = _removeAvatar
        ? null
        : (_pickedAvatar ?? profile?.avatarPath);
    final hasAvatar = avatarPath != null && avatarPath.isNotEmpty;

    return Column(
      children: [
        ScreenHeader(
          title: widget.isSetup ? 'Créer votre profil' : 'Modifier le profil',
          onBack: _saving ? null : () => Navigator.of(context).pop(),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: GestureDetector(
                        onTap: _saving ? null : _pickAvatar,
                        child: Stack(
                          children: [
                            KoteyoAvatar(
                              name: _name.text.isEmpty ? '?' : _name.text,
                              imagePath: avatarPath,
                              size: 96,
                              ring: true,
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: KoteyoColors.violet,
                                ),
                                child: const Icon(
                                  Icons.photo_camera_outlined,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (hasAvatar)
                      TextButton(
                        onPressed: _saving
                            ? null
                            : () => setState(() {
                                _pickedAvatar = null;
                                _removeAvatar = true;
                              }),
                        child: const Text('Retirer la photo'),
                      ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _name,
                      maxLength: 50,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setState(() {}),
                      decoration: koteyoInputDecoration(
                        label: 'Nom affiché',
                        errorText: _nameError,
                      ).copyWith(counterText: ''),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _handle,
                      maxLength: 25,
                      textInputAction: TextInputAction.next,
                      decoration: koteyoInputDecoration(
                        label: 'Pseudo',
                        errorText: _handleError,
                      ).copyWith(prefixText: '@', counterText: ''),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _bio,
                      minLines: 2,
                      maxLines: 4,
                      maxLength: 160,
                      decoration: koteyoInputDecoration(label: 'Bio'),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _error!,
                        style: const TextStyle(color: KoteyoColors.danger),
                      ),
                    ],
                    const SizedBox(height: 20),
                    GradientButton(
                      label: widget.isSetup ? 'Continuer' : 'Enregistrer',
                      loading: _saving,
                      onPressed: _save,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
