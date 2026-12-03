import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image/image.dart' as image;

import '../../../core/settings/app_settings_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../activities/data/activity_catalog.dart';
import '../../subjects/data/subject_catalog.dart';
import '../../subjects/domain/physics_subject.dart';

class VideoLessonsScreen extends StatefulWidget {
  const VideoLessonsScreen({
    required this.settings,
    this.initialLessonKey,
    super.key,
  });

  final AppSettingsController settings;
  final String? initialLessonKey;

  @override
  State<VideoLessonsScreen> createState() => _VideoLessonsScreenState();
}

class _VideoLessonsScreenState extends State<VideoLessonsScreen> {
  final _searchController = TextEditingController();
  String? _selectedSubject;
  String _query = '';
  bool _favoritesOnly = false;

  @override
  void initState() {
    super.initState();
    final initialKey = widget.initialLessonKey;
    if (initialKey == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final lesson = _lessons.firstWhere(
        (item) => item.key == initialKey,
        orElse: () => _lessons.first,
      );
      _showLesson(lesson);
    });
  }

  List<_VideoLesson> get _lessons => [
    for (final subject in physicsSubjects)
      for (final title in subject.lessons)
        _VideoLesson(subject: subject, title: title),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredLessons = _lessons.where((lesson) {
      final matchesSubject =
          _selectedSubject == null || lesson.subject.name == _selectedSubject;
      final matchesFavorite =
          !_favoritesOnly ||
          widget.settings.favoriteLessonKeys.contains(lesson.key);
      final searchText = '${lesson.title} ${lesson.subject.name}'.toLowerCase();
      return matchesSubject &&
          matchesFavorite &&
          searchText.contains(_query.toLowerCase());
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Videoaulas',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'Explore as aulas por assunto e acompanhe seu progresso.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                _ProgressCard(
                  completed: widget.settings.completedLessonCount,
                  total: _lessons.length,
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value.trim()),
                  decoration: InputDecoration(
                    hintText: 'Buscar aula ou matéria',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Limpar busca',
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilterChip(
                    avatar: Icon(
                      _favoritesOnly ? Icons.bookmark : Icons.bookmark_border,
                      size: 18,
                    ),
                    label: const Text('Somente favoritas'),
                    selected: _favoritesOnly,
                    onSelected: (value) =>
                        setState(() => _favoritesOnly = value),
                    selectedColor: context.appAccentColor.withValues(
                      alpha: 0.18,
                    ),
                    labelStyle: TextStyle(color: context.appPrimaryText),
                    side: BorderSide(
                      color: AppColors.blue.withValues(alpha: 0.35),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 42,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _SubjectFilterChip(
                        label: 'Todas',
                        selected: _selectedSubject == null,
                        onSelected: () =>
                            setState(() => _selectedSubject = null),
                      ),
                      ...physicsSubjects.map(
                        (subject) => _SubjectFilterChip(
                          label: subject.name,
                          selected: _selectedSubject == subject.name,
                          onSelected: () =>
                              setState(() => _selectedSubject = subject.name),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${filteredLessons.length} ${filteredLessons.length == 1 ? 'aula encontrada' : 'aulas encontradas'}',
                  style: TextStyle(color: context.appMutedText, fontSize: 13),
                ),
                const SizedBox(height: 10),
                if (filteredLessons.isEmpty)
                  _EmptySearchResult(
                    favoritesOnly: _favoritesOnly,
                    onClear: () => setState(() {
                      _favoritesOnly = false;
                      _selectedSubject = null;
                      _query = '';
                      _searchController.clear();
                    }),
                  )
                else
                  ...filteredLessons.map(
                    (lesson) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _VideoLessonTile(
                        lesson: lesson,
                        completed: widget.settings.completedLessonKeys.contains(
                          lesson.key,
                        ),
                        favorite: widget.settings.favoriteLessonKeys.contains(
                          lesson.key,
                        ),
                        onFavorite: () async {
                          await _savePreference(
                            context,
                            () => widget.settings.toggleFavoriteLesson(
                              lesson.key,
                            ),
                          );
                          if (mounted) setState(() {});
                        },
                        onTap: () => _showLesson(lesson),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showLesson(_VideoLesson lesson) async {
    await _savePreference(
      context,
      () => widget.settings.recordLessonOpened(lesson.key),
    );
    if (!mounted) return;
    final completed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Image.asset(
                  lesson.subject.iconAsset,
                  width: 68,
                  height: 68,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                lesson.subject.name,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                lesson.title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'O material em vídeo desta aula será disponibilizado em breve.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => Navigator.pop(
                    context,
                    !widget.settings.completedLessonKeys.contains(lesson.key),
                  ),
                  icon: Icon(
                    widget.settings.completedLessonKeys.contains(lesson.key)
                        ? Icons.remove_done
                        : Icons.check_circle_outline,
                  ),
                  label: Text(
                    widget.settings.completedLessonKeys.contains(lesson.key)
                        ? 'Desmarcar conclusão'
                        : 'Marcar como concluída',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (completed != null && mounted) {
      if (completed) {
        await _savePreference(
          context,
          () => widget.settings.markLessonCompleted(lesson.key),
        );
      } else if (widget.settings.completedLessonKeys.contains(lesson.key)) {
        await _savePreference(
          context,
          () => widget.settings.toggleLessonCompleted(lesson.key),
        );
      }
      if (mounted) setState(() {});
    }
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    required this.name,
    required this.settings,
    required this.onSaveName,
    required this.onOpenSettings,
    super.key,
  });

  final String name;
  final AppSettingsController settings;
  final Future<void> Function(String) onSaveName;
  final VoidCallback onOpenSettings;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _nameController;
  bool _editing = false;
  bool _processingPhoto = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_editing && oldWidget.name != widget.name) {
      _nameController.text = widget.name;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.settings,
      builder: (context, _) {
        final totalLessons = physicsSubjects.fold<int>(
          0,
          (total, subject) => total + subject.lessons.length,
        );
        final totalItems = totalLessons + activityCatalog.length;
        final completedItems =
            widget.settings.completedLessonCount +
            widget.settings.completedActivityCount;
        final progress = totalItems == 0 ? 0.0 : completedItems / totalItems;
        final photoBytes = _decodeProfilePhoto(
          widget.settings.profilePhotoBase64,
        );

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(22),
                      decoration: _cardDecoration(context),
                      child: Row(
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              CircleAvatar(
                                radius: 38,
                                backgroundColor: context.appRaisedColor,
                                backgroundImage: photoBytes == null
                                    ? null
                                    : MemoryImage(photoBytes),
                                child: photoBytes == null
                                    ? Text(
                                        _initials(widget.name),
                                        style: TextStyle(
                                          color: context.appAccentColor,
                                          fontSize: 25,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      )
                                    : null,
                              ),
                              Positioned(
                                right: -3,
                                bottom: -3,
                                child: Material(
                                  color: context.appAccentColor,
                                  shape: const CircleBorder(),
                                  child: IconButton(
                                    tooltip: 'Escolher foto de perfil',
                                    visualDensity: VisualDensity.compact,
                                    onPressed: _processingPhoto
                                        ? null
                                        : _pickProfilePhoto,
                                    icon: _processingPhoto
                                        ? SizedBox(
                                            width: 17,
                                            height: 17,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.onPrimary,
                                            ),
                                          )
                                        : Icon(
                                            Icons.camera_alt_outlined,
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.onPrimary,
                                            size: 17,
                                          ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(
                                        color: context.appPrimaryText,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Estudante PhyLabs',
                                  style: TextStyle(color: context.appMutedText),
                                ),
                                const SizedBox(height: 10),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: context.appRaisedColor,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    child: Text(
                                      progress == 0
                                          ? 'Jornada começando'
                                          : progress >= 0.5
                                          ? 'Ritmo constante'
                                          : 'Trilha em andamento',
                                      style: TextStyle(
                                        color: context.appAccentColor,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 4, top: 8),
                      child: Wrap(
                        spacing: 8,
                        children: [
                          TextButton.icon(
                            onPressed: _processingPhoto
                                ? null
                                : _pickProfilePhoto,
                            icon: const Icon(Icons.photo_library_outlined),
                            label: Text(
                              _processingPhoto
                                  ? 'Carregando foto...'
                                  : photoBytes == null
                                  ? 'Adicionar foto'
                                  : 'Trocar foto',
                            ),
                          ),
                          if (photoBytes != null)
                            TextButton.icon(
                              onPressed: _removeProfilePhoto,
                              icon: const Icon(Icons.delete_outline),
                              label: const Text('Remover'),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _ProfileStat(
                            icon: Icons.menu_book_outlined,
                            value: '${widget.settings.completedLessonCount}',
                            label: 'Aulas',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ProfileStat(
                            icon: Icons.task_alt_outlined,
                            value: '${widget.settings.completedActivityCount}',
                            label: 'Desafios',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ProfileStat(
                            icon: Icons.bookmark_border,
                            value:
                                '${widget.settings.favoriteLessonKeys.length}',
                            label: 'Favoritas',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: _cardDecoration(context),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Progresso geral',
                                  style: TextStyle(
                                    color: context.appPrimaryText,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(
                                '${(progress * 100).round()}%',
                                style: TextStyle(
                                  color: context.appAccentColor,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            borderRadius: const BorderRadius.all(
                              Radius.circular(8),
                            ),
                            backgroundColor: context.appProgressTrack,
                            color: context.appAccentColor,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '$completedItems de $totalItems conteúdos concluídos',
                            style: TextStyle(color: context.appMutedText),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Informações pessoais',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: context.appPrimaryText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (_editing) ...[
                      TextField(
                        controller: _nameController,
                        autofocus: true,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _saveName(),
                        decoration: const InputDecoration(
                          labelText: 'Nome de exibição',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    FilledButton.icon(
                      onPressed: _editing ? _saveName : _startEditing,
                      icon: Icon(_editing ? Icons.save_outlined : Icons.edit),
                      label: Text(_editing ? 'Salvar nome' : 'Editar nome'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                    ),
                    if (_editing)
                      Center(
                        child: TextButton(
                          onPressed: () {
                            _nameController.text = widget.name;
                            setState(() => _editing = false);
                          },
                          child: const Text('Cancelar'),
                        ),
                      ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: widget.onOpenSettings,
                      icon: const Icon(Icons.settings_outlined),
                      label: const Text('Preferências do aplicativo'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Center(
                      child: Text(
                        'Seu progresso e suas preferências ficam salvos neste dispositivo.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: context.appMutedText,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _startEditing() => setState(() => _editing = true);

  Future<void> _pickProfilePhoto() async {
    if (_processingPhoto) return;
    setState(() => _processingPhoto = true);
    try {
      final file = await FilePicker.pickFile(
        type: FileType.image,
        dialogTitle: 'Escolha uma foto de perfil',
      );
      if (file == null || !mounted) return;

      final fileLength = file.lengthSync() ?? await file.length();
      if (fileLength != null && fileLength > 15 * 1024 * 1024) {
        _showProfileMessage('Escolha uma imagem de até 15 MB.');
        return;
      }

      final bytes = await file.readAsBytes();
      if (bytes.length > 15 * 1024 * 1024) {
        _showProfileMessage('Escolha uma imagem de até 15 MB.');
        return;
      }
      final decoded = image.decodeImage(bytes);
      if (decoded == null) {
        _showProfileMessage('Não foi possível abrir essa imagem.');
        return;
      }

      final oriented = image.bakeOrientation(decoded);
      final squarePhoto = image.copyResizeCropSquare(
        oriented,
        size: 320,
        interpolation: image.Interpolation.average,
        antialias: true,
      );
      final compactPhoto = image.encodeJpg(squarePhoto, quality: 84);
      await widget.settings.setProfilePhoto(base64Encode(compactPhoto));
      if (mounted) _showProfileMessage('Foto de perfil atualizada.');
    } on Exception catch (error) {
      if (mounted) {
        _showProfileMessage('Não foi possível carregar a foto: $error');
      }
    } finally {
      if (mounted) setState(() => _processingPhoto = false);
    }
  }

  Future<void> _removeProfilePhoto() async {
    try {
      await widget.settings.setProfilePhoto(null);
      if (mounted) _showProfileMessage('Foto removida.');
    } on Exception catch (error) {
      if (mounted) {
        _showProfileMessage('Não foi possível remover a foto: $error');
      }
    }
  }

  void _showProfileMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _saveName() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe um nome para salvar.')),
      );
      return;
    }
    try {
      await widget.onSaveName(name);
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível salvar o nome: $error')),
      );
      return;
    }
    if (!mounted) return;
    setState(() => _editing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Nome salvo neste dispositivo.')),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      decoration: _cardDecoration(context),
      child: Column(
        children: [
          Icon(icon, color: context.appAccentColor, size: 21),
          const SizedBox(height: 5),
          Text(
            value,
            style: TextStyle(
              color: context.appPrimaryText,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: context.appMutedText, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

String _initials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty);
  if (parts.isEmpty) return 'E';
  final first = parts.first.characters.first;
  final last = parts.length > 1 ? parts.last.characters.first : '';
  return '$first$last'.toUpperCase();
}

Uint8List? _decodeProfilePhoto(String? encodedPhoto) {
  if (encodedPhoto == null || encodedPhoto.isEmpty) return null;
  try {
    return base64Decode(encodedPhoto);
  } on FormatException {
    return null;
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({required this.settings, super.key});

  final AppSettingsController settings;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Configurações',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Personalize a aparência e os recursos de estudo.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 22),
                  _SettingsSection(
                    title: 'Aparência',
                    children: [
                      SwitchListTile(
                        value: settings.isDarkMode,
                        onChanged: (value) => _savePreference(
                          context,
                          () => settings.setDarkMode(value),
                        ),
                        secondary: Icon(
                          Icons.dark_mode_outlined,
                          color: context.appAccentColor,
                        ),
                        title: const Text('Modo escuro'),
                        subtitle: Text(
                          settings.isDarkMode
                              ? 'Ativado em todo o aplicativo.'
                              : 'Desativado; usando o tema claro.',
                        ),
                        activeThumbColor: context.appAccentColor,
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tamanho do texto',
                              style: TextStyle(
                                color: context.appPrimaryText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Ajuste a leitura em todas as telas.',
                              style: TextStyle(color: context.appMutedText),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: SegmentedButton<AppTextSize>(
                                segments: [
                                  for (final size in AppTextSize.values)
                                    ButtonSegment(
                                      value: size,
                                      label: Text(size.label),
                                    ),
                                ],
                                selected: {settings.textSize},
                                showSelectedIcon: false,
                                onSelectionChanged: (selection) =>
                                    _savePreference(
                                      context,
                                      () => settings.setTextSize(
                                        selection.single,
                                      ),
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _SettingsSection(
                    title: 'Estudos',
                    children: [
                      SwitchListTile(
                        value: settings.quizSoundsEnabled,
                        onChanged: (value) => _savePreference(
                          context,
                          () => settings.setQuizSoundsEnabled(value),
                        ),
                        secondary: Icon(
                          Icons.volume_up_outlined,
                          color: context.appAccentColor,
                        ),
                        title: const Text('Som ao responder'),
                        subtitle: const Text(
                          'Tocar um som de confirmação nas atividades.',
                        ),
                        activeThumbColor: context.appAccentColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _SettingsSection(
                    title: 'Progresso',
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.insights_outlined,
                          color: context.appAccentColor,
                        ),
                        title: const Text('Seu histórico de estudos'),
                        subtitle: Text(
                          '${settings.completedLessonCount} aulas e ${settings.completedActivityCount} desafios concluídos.',
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.restart_alt),
                        title: const Text('Reiniciar progresso'),
                        subtitle: const Text(
                          'Apaga aulas e desafios marcados como concluídos.',
                        ),
                        onTap: () => _confirmClearProgress(context, settings),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'As preferências são salvas neste dispositivo.',
                    style: TextStyle(color: context.appMutedText, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _confirmClearProgress(
  BuildContext context,
  AppSettingsController settings,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Reiniciar progresso?'),
      content: const Text(
        'As aulas e atividades concluídas serão desmarcadas. Suas aulas favoritas serão preservadas.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Reiniciar'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  try {
    await settings.clearLearningProgress();
  } on Exception catch (error) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Não foi possível reiniciar o progresso: $error')),
    );
    return;
  }
  if (!context.mounted) return;
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(const SnackBar(content: Text('Progresso reiniciado.')));
}

Future<void> _savePreference(
  BuildContext context,
  Future<void> Function() save,
) async {
  try {
    await save();
  } on Exception catch (error) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Não foi possível salvar a preferência: $error')),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: _cardDecoration(context),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.navy,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Image.asset(
                      'assets/images/Logo PhyLabs.png',
                      width: 230,
                      height: 100,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Explore a física. Descubra possibilidades.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: context.appPrimaryText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'O PhyLabs é uma plataforma de estudo criada para aproximar a física do dia a dia por meio de conteúdos organizados e atividades práticas.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.appMutedText, height: 1.5),
                  ),
                  const SizedBox(height: 24),
                  Divider(color: AppColors.blue.withValues(alpha: 0.4)),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.auto_stories_outlined,
                      color: context.appAccentColor,
                    ),
                    title: Text(
                      'Conteúdo',
                      style: TextStyle(color: context.appPrimaryText),
                    ),
                    subtitle: Text(
                      'Matérias de Física do ensino médio.',
                      style: TextStyle(color: context.appMutedText),
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.info_outline,
                      color: context.appAccentColor,
                    ),
                    title: Text(
                      'Versão',
                      style: TextStyle(color: context.appPrimaryText),
                    ),
                    subtitle: Text(
                      'PhyLabs 1.0.0',
                      style: TextStyle(color: context.appMutedText),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.completed, required this.total});

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : completed / total;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Seu progresso',
            style: TextStyle(
              color: context.appPrimaryText,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                '$completed',
                style: TextStyle(
                  color: context.appAccentColor,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                ' de $total aulas concluídas',
                style: TextStyle(color: context.appMutedText),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            borderRadius: const BorderRadius.all(Radius.circular(8)),
            backgroundColor: context.appProgressTrack,
            color: context.appAccentColor,
          ),
        ],
      ),
    );
  }
}

class _SubjectFilterChip extends StatelessWidget {
  const _SubjectFilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
        selectedColor: context.appAccentColor,
        backgroundColor: context.appPanelColor,
        labelStyle: TextStyle(
          color: selected
              ? (context.isDarkTheme ? AppColors.navy : Colors.white)
              : context.appPrimaryText,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
        side: BorderSide(color: AppColors.blue.withValues(alpha: 0.4)),
      ),
    );
  }
}

class _VideoLessonTile extends StatelessWidget {
  const _VideoLessonTile({
    required this.lesson,
    required this.completed,
    required this.favorite,
    required this.onFavorite,
    required this.onTap,
  });

  final _VideoLesson lesson;
  final bool completed;
  final bool favorite;
  final VoidCallback onFavorite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      color: context.appPanelColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.blue.withValues(alpha: 0.28)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Image.asset(lesson.subject.iconAsset, width: 44, height: 44),
        title: Text(
          lesson.title,
          style: TextStyle(
            color: context.appPrimaryText,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          'Videoaula  ·  ${lesson.subject.name}',
          style: TextStyle(color: context.appMutedText),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: favorite ? 'Remover dos favoritos' : 'Favoritar aula',
              onPressed: onFavorite,
              icon: Icon(
                favorite ? Icons.bookmark : Icons.bookmark_border,
                color: context.appAccentColor,
              ),
            ),
            Icon(
              completed ? Icons.check_circle : Icons.play_circle_outline,
              color: context.appAccentColor,
            ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}

class _EmptySearchResult extends StatelessWidget {
  const _EmptySearchResult({
    required this.favoritesOnly,
    required this.onClear,
  });

  final bool favoritesOnly;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(Icons.search_off, color: context.appAccentColor, size: 42),
          const SizedBox(height: 10),
          Text(
            favoritesOnly
                ? 'Nenhuma aula favorita corresponde a esta busca.'
                : 'Nenhuma aula encontrada.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onClear,
            icon: const Icon(Icons.filter_alt_off_outlined),
            label: const Text('Limpar filtros'),
          ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: _cardDecoration(context),
      child: Theme(
        data: theme.copyWith(
          colorScheme: theme.colorScheme.copyWith(
            primary: context.appAccentColor,
            onSurface: context.appPrimaryText,
          ),
          textTheme: theme.textTheme.apply(
            bodyColor: context.appPrimaryText,
            displayColor: context.appPrimaryText,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
                child: Text(
                  title,
                  style: TextStyle(
                    color: context.appAccentColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class _VideoLesson {
  const _VideoLesson({required this.subject, required this.title});

  final PhysicsSubject subject;
  final String title;

  String get key => '${subject.name}::$title';
}

BoxDecoration _cardDecoration(BuildContext context) => BoxDecoration(
  color: context.appPanelColor,
  borderRadius: BorderRadius.circular(14),
  border: Border.all(color: AppColors.blue.withValues(alpha: 0.3)),
);
