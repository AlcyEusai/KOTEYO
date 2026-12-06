import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../app/app_scope.dart';
import '../core/platform/media_platform.dart';
import '../core/theme/koteyo_tokens.dart';
import '../core/utils/format.dart';
import '../ui/ui.dart';
import '../widgets/network_required.dart';
import '../widgets/video_player_widget.dart';

/// Création d'une publication : vidéo, photo ou texte.
class PublishScreen extends StatefulWidget {
  const PublishScreen({super.key});

  @override
  State<PublishScreen> createState() => _PublishScreenState();
}

class _PublishScreenState extends State<PublishScreen> {
  static const _modeLabels = ['Vidéo', 'Photo', 'Texte'];

  final _picker = ImagePicker();
  final _caption = TextEditingController();

  int _mode = 0;
  String? _mediaPath;
  String? _mediaType;
  final List<String> _tags = [];
  bool _localOnly = false;
  bool _localOnlyInitialized = false;
  bool _publishing = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_localOnlyInitialized) {
      _localOnlyInitialized = true;
      _localOnly = AppScope.read(context).settings.defaultLocalOnly;
    }
  }

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  bool get _isTextMode => _mode == 2;

  String get _expectedMediaType => _mode == 0 ? 'video' : 'image';

  bool get _canPublish {
    if (_publishing) return false;
    if (_isTextMode) return _caption.text.trim().isNotEmpty;
    return _mediaPath != null && _mediaType == _expectedMediaType;
  }

  void _changeMode(int mode) {
    if (mode == _mode) return;

    setState(() {
      _mode = mode;
      _error = null;
      if (_mediaType != null &&
          (mode == 2 || _mediaType != _expectedMediaType)) {
        _mediaPath = null;
        _mediaType = null;
      }
    });
  }

  Future<void> _pickMedia() async {
    try {
      final XFile? file = _mode == 0
          ? await _picker.pickVideo(source: ImageSource.gallery)
          : await _picker.pickImage(
              source: ImageSource.gallery,
              imageQuality: 90,
            );

      if (file == null || !mounted) return;

      setState(() {
        _mediaPath = file.path;
        _mediaType = _expectedMediaType;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = 'Impossible de choisir ce fichier : $error');
    }
  }

  void _removeMedia() {
    setState(() {
      _mediaPath = null;
      _mediaType = null;
    });
  }

  Future<void> _addTag() async {
    final raw = await showDialog<String>(
      context: context,
      builder: (dialogContext) => const _AddTagDialog(),
    );

    if (raw == null || !mounted) return;

    final tag = normalizeHashtag(raw);
    if (tag.isEmpty || _tags.contains(tag)) return;

    setState(() => _tags.add(tag));
  }

  Future<void> _publish() async {
    if (!_canPublish) return;

    final app = AppScope.read(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    setState(() {
      _publishing = true;
      _error = null;
    });

    try {
      await app.publish(
        text: appendMissingHashtags(_caption.text.trim(), _tags),
        visibility: _localOnly ? 'local_only' : 'everyone',
        mediaSourcePath: _isTextMode ? null : _mediaPath,
        mediaType: _isTextMode ? null : _mediaType,
      );

      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Publication enregistrée.')),
      );
    } on ArgumentError catch (error) {
      if (!mounted) return;
      setState(() {
        _error = '${error.message}';
        _publishing = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Publication impossible : $error';
        _publishing = false;
      });
    }
  }

  Widget _mediaArea() {
    final path = _mediaPath;
    final isVideoMode = _mode == 0;

    if (path == null) {
      return Semantics(
        button: true,
        label: isVideoMode ? 'Choisir une vidéo' : 'Choisir une photo',
        child: InkWell(
          onTap: _pickMedia,
          borderRadius: BorderRadius.circular(KoteyoRadius.card),
          child: Container(
            height: 220,
            decoration: BoxDecoration(
              color: KoteyoColors.surface,
              borderRadius: BorderRadius.circular(KoteyoRadius.card),
              border: Border.all(color: KoteyoColors.violetBorder),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isVideoMode
                      ? Icons.video_call_outlined
                      : Icons.add_photo_alternate_outlined,
                  size: 44,
                  color: KoteyoColors.turquoise,
                ),
                const SizedBox(height: 10),
                Text(
                  isVideoMode ? 'Choisir une vidéo' : 'Choisir une photo',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Depuis la galerie de cet appareil',
                  style: TextStyle(
                    color: KoteyoColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final radius = BorderRadius.circular(KoteyoRadius.card);

    return Stack(
      children: [
        if (isVideoMode)
          KoteyoVideoPlayer(
            key: ValueKey(path),
            videoPath: path,
            autoplay: false,
            muted: true,
            borderRadius: radius,
          )
        else
          ClipRRect(
            borderRadius: radius,
            child: buildLocalImage(
              path,
              width: double.infinity,
              height: 280,
              fit: BoxFit.cover,
              fallback: (context) => const SizedBox(
                height: 120,
                child: Center(child: Text('Aperçu indisponible')),
              ),
            ),
          ),
        Positioned(
          top: 8,
          right: 8,
          child: IconButton.filled(
            onPressed: _publishing ? null : _removeMedia,
            tooltip: 'Retirer le média',
            style: IconButton.styleFrom(backgroundColor: Colors.black54),
            icon: const Icon(Icons.close, color: Colors.white),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: KoteyoBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: _publishing
                              ? null
                              : () => Navigator.of(context).pop(),
                          tooltip: 'Fermer',
                          icon: const Icon(Icons.close),
                        ),
                        const Expanded(
                          child: Text(
                            'Créer une publication',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 4),
                    child: UnderlineTabs(
                      labels: _modeLabels,
                      selectedIndex: _mode,
                      onChanged: _changeMode,
                      fontSize: 15,
                      spacing: 32,
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!_isTextMode) ...[
                            _mediaArea(),
                            const SizedBox(height: 16),
                          ],
                          TextField(
                            controller: _caption,
                            minLines: _isTextMode ? 6 : 2,
                            maxLines: _isTextMode ? 12 : 5,
                            maxLength: 2000,
                            onChanged: (_) => setState(() {}),
                            decoration: koteyoInputDecoration(
                              hint: _isTextMode
                                  ? 'Que souhaitez-vous partager ?'
                                  : 'Ajouter une légende…',
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              for (final tag in _tags)
                                TagChip(
                                  label: tag,
                                  onDeleted: () =>
                                      setState(() => _tags.remove(tag)),
                                ),
                              Semantics(
                                button: true,
                                label: 'Ajouter un hashtag',
                                child: InkWell(
                                  onTap: _addTag,
                                  borderRadius: BorderRadius.circular(
                                    KoteyoRadius.pill,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.all(7),
                                    decoration: BoxDecoration(
                                      color: KoteyoColors.surfaceInput,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: KoteyoColors.border,
                                      ),
                                    ),
                                    child: const Icon(Icons.add, size: 18),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          KoteyoCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 4,
                            ),
                            child: Column(
                              children: [
                                SettingsTile(
                                  icon: Icons.public,
                                  title: _localOnly
                                      ? 'Cet appareil uniquement'
                                      : 'Tout le monde',
                                  subtitle: _localOnly
                                      ? 'Cette publication ne sera jamais envoyée.'
                                      : 'Éligible à la synchronisation future.',
                                ),
                                const Divider(),
                                SettingsSwitchTile(
                                  icon: Icons.lock_outline,
                                  title: 'Local uniquement',
                                  value: _localOnly,
                                  onChanged: (value) =>
                                      setState(() => _localOnly = value),
                                ),
                                const Divider(),
                                SettingsTile(
                                  icon: Icons.groups_outlined,
                                  title: 'Communauté',
                                  subtitle: 'Nécessite un service en ligne',
                                  onTap: () => showNetworkRequiredDialog(
                                    context,
                                    message:
                                        'Publier dans une communauté nécessite un '
                                        'service en ligne.',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              _error!,
                              style: const TextStyle(
                                color: KoteyoColors.danger,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                    child: GradientButton(
                      label: 'Publier',
                      loading: _publishing,
                      onPressed: _canPublish ? _publish : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Boîte de dialogue de saisie d'un hashtag (possède et libère son contrôleur).
class _AddTagDialog extends StatefulWidget {
  const _AddTagDialog();

  @override
  State<_AddTagDialog> createState() => _AddTagDialogState();
}

class _AddTagDialogState extends State<_AddTagDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ajouter un hashtag'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 30,
        decoration: koteyoInputDecoration(hint: 'voyage'),
        onSubmitted: (value) => Navigator.of(context).pop(value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('Ajouter'),
        ),
      ],
    );
  }
}
