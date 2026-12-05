import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/chat_message.dart';
import '../models/lapak_model.dart';
import '../widgets/chat/chat_composer.dart';
import '../widgets/chat/chat_support_widgets.dart';
import '../widgets/chat_message_bubble.dart';

class ChatScreen extends StatefulWidget {
  final LapakItem lapak;

  const ChatScreen({super.key, required this.lapak});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  static const _emojis = [
    '😀',
    '😄',
    '😁',
    '😂',
    '🥰',
    '😍',
    '😎',
    '🤗',
    '😊',
    '🙂',
    '😉',
    '😅',
    '🤔',
    '🙏',
    '👍',
    '👎',
    '👏',
    '🙌',
    '💪',
    '🤝',
    '❤️',
    '💚',
    '✨',
    '🎉',
    '🔥',
    '✅',
    '📍',
    '🏡',
    '🍜',
    '☕',
    '🛵',
    '📦',
  ];

  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final AudioRecorder _recorder = AudioRecorder();
  final ImagePicker _imagePicker = ImagePicker();
  final List<ChatMessage> _messages = [
    ChatMessage(
      id: 'welcome',
      isMine: false,
      createdAt: DateTime.now(),
      type: ChatMessageType.text,
      text: 'Halo, Tetangga! Ada yang bisa dibantu? Silakan tanya ketersediaan atau bagikan lokasi Anda.',
    ),
  ];

  bool _showEmojiPicker = false;
  bool _isRecording = false;
  bool _isPreparingLocation = false;
  bool _isOpeningCamera = false;
  Duration _recordingDuration = Duration.zero;
  DateTime? _recordingStartedAt;
  Timer? _recordingTimer;

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    unawaited(_recorder.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEDF5FC),
      appBar: _buildAppBar(),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(child: _buildMessageList()),
            if (_showEmojiPicker)
              ChatEmojiPicker(
                emojis: _emojis,
                onSelect: _insertEmoji,
                onClose: () => setState(() => _showEmojiPicker = false),
              ),
            ChatComposer(
              controller: _messageController,
              showEmojiPicker: _showEmojiPicker,
              isRecording: _isRecording,
              isPreparingLocation: _isPreparingLocation,
              isOpeningCamera: _isOpeningCamera,
              onTakePhoto: _takePhoto,
              onShareLocation: _shareLocation,
              onToggleEmojiPicker: _toggleEmojiPicker,
              onShowAttachmentOptions: _showAttachmentOptions,
              onMessageChanged: (_) => setState(() {}),
              onSendMessage: _sendMessage,
              onSendOrRecord: () {
                if (_isRecording) {
                  _stopVoiceNote();
                } else if (_messageController.text.trim().isNotEmpty) {
                  _sendMessage();
                } else {
                  _startVoiceNote();
                }
              },
              onCancelRecording: _cancelVoiceNote,
              recordingDuration: _formatDuration(_recordingDuration),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      toolbarHeight: 72,
      foregroundColor: const Color(0xFF07142B),
      backgroundColor: const Color(0xFFA8D5FA),
      flexibleSpace: const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Color(0xFFDFEEFA), Color(0xFFA8D5FA)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
      ),
      titleSpacing: 0,
      title: Row(
        children: [
          ChatContactAvatar(name: widget.lapak.pemilik, size: 42),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.lapak.pemilik,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: widget.lapak.isBuka
                            ? const Color(0xFF047857)
                            : const Color(0xFF5C7699),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        widget.lapak.isBuka
                            ? 'Online · ${widget.lapak.judul}'
                            : 'Offline · ${widget.lapak.judul}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: widget.lapak.isBuka
                              ? const Color(0xFF2C4263)
                              : const Color(0xFF5C7699),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Telepon ${widget.lapak.pemilik}',
          onPressed: _callOwner,
          icon: const Icon(Icons.call_rounded),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: 0.9),
            foregroundColor: const Color(0xFF07142B),
            side: const BorderSide(color: Color(0xFFB2CEE8)),
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildMessageList() {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFEDF5FC), Color(0xFFCFE5F7)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: ListView.builder(
        key: const Key('chat-message-list'),
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 22),
        itemCount: _messages.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) return const ChatDateDivider();
          return ChatMessageBubble(
            message: _messages[index - 1],
            onOpenLocation: _openLocation,
          );
        },
      ),
    );
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isRecording) return;

    _messageController.clear();
    setState(() => _showEmojiPicker = false);
    _appendMessage(
      ChatMessage(
        id: _newMessageId(),
        isMine: true,
        createdAt: DateTime.now(),
        type: ChatMessageType.text,
        text: text,
      ),
    );
  }

  void _appendMessage(ChatMessage message) {
    if (!mounted) return;
    setState(() => _messages.add(message));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _insertEmoji(String emoji) {
    final value = _messageController.value;
    final selection = value.selection;
    final start = selection.isValid ? selection.start : value.text.length;
    final end = selection.isValid ? selection.end : value.text.length;
    final updatedText = value.text.replaceRange(start, end, emoji);

    _messageController.value = TextEditingValue(
      text: updatedText,
      selection: TextSelection.collapsed(offset: start + emoji.length),
    );
    setState(() {});
  }

  void _toggleEmojiPicker() {
    FocusScope.of(context).unfocus();
    setState(() => _showEmojiPicker = !_showEmojiPicker);
  }

  Future<void> _showAttachmentOptions() async {
    final action = await showModalBottomSheet<_AttachmentAction>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 2, 18, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                  'Kirim sesuatu',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
              ChatAttachmentTile(
                icon: Icons.photo_library_rounded,
                color: const Color(0xFF7C5CC4),
                title: 'Pilih dari galeri',
                subtitle: 'Bagikan foto dengan penjual',
                onTap: () => Navigator.pop(context, _AttachmentAction.gallery),
              ),
              ChatAttachmentTile(
                icon: Icons.location_on_rounded,
                color: const Color(0xFFE3564A),
                title: 'Bagikan lokasi saya',
                subtitle: 'Kirim pin lokasi perangkat saat ini',
                onTap: () => Navigator.pop(context, _AttachmentAction.location),
              ),
            ],
          ),
        ),
      ),
    );

    if (!mounted || action == null) return;
    switch (action) {
      case _AttachmentAction.gallery:
        await _pickImage(ImageSource.gallery);
      case _AttachmentAction.location:
        await _shareLocation();
    }
  }

  Future<void> _takePhoto() => _pickImage(ImageSource.camera);

  Future<void> _pickImage(ImageSource source) async {
    setState(() => _isOpeningCamera = true);
    try {
      final file = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 84,
        requestFullMetadata: false,
      );
      if (file == null || !mounted) return;

      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        _showMessage('Foto tidak dapat dibaca. Coba pilih gambar lain.');
        return;
      }
      _appendMessage(
        ChatMessage(
          id: _newMessageId(),
          isMine: true,
          createdAt: DateTime.now(),
          type: ChatMessageType.image,
          imageBytes: bytes,
        ),
      );
    } on PlatformException {
      if (mounted) {
        _showMessage(
          source == ImageSource.camera
              ? 'Kamera tidak dapat dibuka. Periksa izin kamera perangkat.'
              : 'Galeri tidak dapat dibuka. Periksa izin foto perangkat.',
        );
      }
    } finally {
      if (mounted) setState(() => _isOpeningCamera = false);
    }
  }

  Future<void> _shareLocation() async {
    final approved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.location_on_rounded, color: Color(0xFFE3564A)),
        title: const Text('Bagikan lokasi Anda?'),
        content: Text(
          'Lokasi perangkat saat ini akan dikirim ke ${widget.lapak.pemilik}. '
          'Anda bisa membatalkan sebelum membagikannya.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.near_me_rounded, size: 17),
            label: const Text('Lanjutkan'),
          ),
        ],
      ),
    );

    if (approved != true || !mounted) return;
    setState(() => _isPreparingLocation = true);

    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _showMessage('Aktifkan layanan lokasi untuk membagikan pin.');
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.unableToDetermine) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _showMessage(
          'Izin lokasi belum diberikan. Izinkan akses lalu coba lagi.',
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      _appendMessage(
        ChatMessage(
          id: _newMessageId(),
          isMine: true,
          createdAt: DateTime.now(),
          type: ChatMessageType.location,
          latitude: position.latitude,
          longitude: position.longitude,
        ),
      );
    } on LocationServiceDisabledException {
      _showMessage('Layanan lokasi sedang mati. Aktifkan lalu coba lagi.');
    } on PermissionDeniedException {
      _showMessage(
        'Izin lokasi ditolak. Ubah izin lokasi di pengaturan perangkat.',
      );
    } on TimeoutException {
      _showMessage(
        'Lokasi belum ditemukan. Coba lagi di area dengan sinyal GPS.',
      );
    } on PlatformException {
      _showMessage('Lokasi tidak dapat diambil. Periksa pengaturan perangkat.');
    } finally {
      if (mounted) setState(() => _isPreparingLocation = false);
    }
  }

  Future<void> _openLocation(ChatMessage message) async {
    final latitude = message.latitude;
    final longitude = message.longitude;
    if (latitude == null || longitude == null) {
      _showMessage('Tautan lokasi tidak tersedia.');
      return;
    }

    final uri = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': '$latitude,$longitude',
    });
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && mounted) {
        _showMessage('Tidak dapat membuka aplikasi peta.');
      }
    } on PlatformException {
      if (mounted) {
        _showMessage('Tidak dapat membuka aplikasi peta.');
      }
    }
  }

  Future<void> _callOwner() async {
    final phone = widget.lapak.noHp.replaceAll(RegExp(r'[^0-9+]'), '');
    if (phone.isEmpty) {
      _showMessage('Nomor telepon penjual belum tersedia.');
      return;
    }

    try {
      final opened = await launchUrl(
        Uri(scheme: 'tel', path: phone),
        mode: LaunchMode.externalApplication,
      );
      if (!opened && mounted) {
        _showMessage('Tidak dapat membuka aplikasi telepon.');
      }
    } on PlatformException {
      if (mounted) {
        _showMessage('Tidak dapat membuka aplikasi telepon.');
      }
    }
  }

  Future<void> _startVoiceNote() async {
    try {
      if (!await _recorder.hasPermission()) {
        _showMessage('Izin mikrofon diperlukan untuk merekam voice note.');
        return;
      }

      final fileName = 'voice_${DateTime.now().microsecondsSinceEpoch}.m4a';
      final outputPath = kIsWeb
          ? fileName
          : path.join((await getTemporaryDirectory()).path, fileName);
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 64000,
          sampleRate: 44100,
          numChannels: 1,
        ),
        path: outputPath,
      );

      if (!mounted) {
        await _recorder.cancel();
        return;
      }

      _recordingStartedAt = DateTime.now();
      setState(() {
        _isRecording = true;
        _recordingDuration = Duration.zero;
        _showEmojiPicker = false;
      });
      _recordingTimer?.cancel();
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        final startedAt = _recordingStartedAt;
        if (startedAt == null || !mounted) return;
        setState(
          () => _recordingDuration = DateTime.now().difference(startedAt),
        );
      });
    } on PlatformException {
      if (mounted) {
        _showMessage('Rekaman tidak dapat dimulai. Periksa mikrofon.');
      }
    }
  }

  Future<void> _stopVoiceNote() async {
    if (!_isRecording) return;
    _recordingTimer?.cancel();
    final duration = _recordingStartedAt == null
        ? _recordingDuration
        : DateTime.now().difference(_recordingStartedAt!);

    try {
      final audioPath = await _recorder.stop();
      if (!mounted) return;
      setState(() {
        _isRecording = false;
        _recordingDuration = Duration.zero;
        _recordingStartedAt = null;
      });

      if (audioPath == null) {
        _showMessage('Voice note tidak tersimpan. Coba rekam kembali.');
        return;
      }

      _appendMessage(
        ChatMessage(
          id: _newMessageId(),
          isMine: true,
          createdAt: DateTime.now(),
          type: ChatMessageType.voice,
          audioPath: audioPath,
          audioDuration: duration,
        ),
      );
    } on PlatformException {
      if (mounted) {
        _showMessage('Voice note gagal disimpan. Coba rekam kembali.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isRecording = false;
          _recordingDuration = Duration.zero;
          _recordingStartedAt = null;
        });
      }
    }
  }

  Future<void> _cancelVoiceNote() async {
    if (!_isRecording) return;
    _recordingTimer?.cancel();
    try {
      await _recorder.cancel();
      if (!mounted) return;
      setState(() {
        _isRecording = false;
        _recordingDuration = Duration.zero;
        _recordingStartedAt = null;
      });
    } on PlatformException {
      if (mounted) _showMessage('Rekaman tidak dapat dibatalkan.');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _newMessageId() => DateTime.now().microsecondsSinceEpoch.toString();

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

enum _AttachmentAction { gallery, location }
