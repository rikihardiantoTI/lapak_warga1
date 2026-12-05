import 'package:flutter/material.dart';

import 'chat_support_widgets.dart';

class ChatComposer extends StatelessWidget {
  final TextEditingController controller;
  final bool showEmojiPicker;
  final bool isRecording;
  final bool isPreparingLocation;
  final bool isOpeningCamera;
  final VoidCallback onTakePhoto;
  final VoidCallback onShareLocation;
  final VoidCallback onToggleEmojiPicker;
  final VoidCallback onShowAttachmentOptions;
  final ValueChanged<String> onMessageChanged;
  final VoidCallback onSendMessage;
  final VoidCallback onSendOrRecord;
  final VoidCallback onCancelRecording;
  final String recordingDuration;

  const ChatComposer({
    super.key,
    required this.controller,
    required this.showEmojiPicker,
    required this.isRecording,
    required this.isPreparingLocation,
    required this.isOpeningCamera,
    required this.onTakePhoto,
    required this.onShareLocation,
    required this.onToggleEmojiPicker,
    required this.onShowAttachmentOptions,
    required this.onMessageChanged,
    required this.onSendMessage,
    required this.onSendOrRecord,
    required this.onCancelRecording,
    required this.recordingDuration,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 10,
      shadowColor: const Color(0xFF07142B).withValues(alpha: 0.08),
      shape: const Border(top: BorderSide(color: Color(0xFFB2CEE8))),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isRecording)
              _RecordingStatus(
                duration: recordingDuration,
                onCancel: onCancelRecording,
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 10, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  IconButton(
                    key: const Key('chat-camera-button'),
                    tooltip: 'Ambil foto',
                    onPressed: isOpeningCamera ? null : onTakePhoto,
                    icon: isOpeningCamera
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.photo_camera_rounded),
                    color: const Color(0xFF005FA3),
                  ),
                  IconButton(
                    key: const Key('chat-location-button'),
                    tooltip: 'Kirim lokasi',
                    onPressed: isPreparingLocation ? null : onShareLocation,
                    icon: isPreparingLocation
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.location_on_rounded),
                    color: const Color(0xFFE15D52),
                  ),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFDFEEFA),
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(color: const Color(0xFFB2CEE8)),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            key: const Key('chat-emoji-button'),
                            tooltip: showEmojiPicker
                                ? 'Tutup emoji'
                                : 'Tambah emoji',
                            onPressed: onToggleEmojiPicker,
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              showEmojiPicker
                                  ? Icons.keyboard_rounded
                                  : Icons.emoji_emotions_outlined,
                              color: const Color(0xFF005FA3),
                              size: 21,
                            ),
                          ),
                          Expanded(
                            child: TextField(
                              key: const Key('chat-message-input'),
                              controller: controller,
                              minLines: 1,
                              maxLines: 4,
                              textCapitalization: TextCapitalization.sentences,
                              textInputAction: TextInputAction.send,
                              onSubmitted: (_) => onSendMessage(),
                              onChanged: onMessageChanged,
                              decoration: InputDecoration(
                                hintText: 'Tulis pesan...',
                                hintStyle: TextStyle(
                                  color: const Color(0xFF5C7699),
                                  fontSize: 13,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                  horizontal: 2,
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Lampiran lainnya',
                            onPressed: onShowAttachmentOptions,
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(
                              Icons.add_circle_outline_rounded,
                              color: Color(0xFF2C4263),
                              size: 21,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _SendOrRecordButton(
                    hasText: controller.text.trim().isNotEmpty,
                    isRecording: isRecording,
                    onPressed: onSendOrRecord,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ChatEmojiPicker extends StatelessWidget {
  final List<String> emojis;
  final ValueChanged<String> onSelect;
  final VoidCallback onClose;

  const ChatEmojiPicker({
    super.key,
    required this.emojis,
    required this.onSelect,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 164,
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE8EFED))),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Pilih emoji',
                  style: TextStyle(
                    color: Color(0xFF304541),
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Tutup emoji',
                onPressed: onClose,
                icon: const Icon(Icons.close_rounded, size: 19),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          Expanded(
            child: GridView.builder(
              key: const Key('chat-emoji-picker'),
              itemCount: emojis.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 8,
                mainAxisSpacing: 2,
                crossAxisSpacing: 2,
              ),
              itemBuilder: (context, index) => InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => onSelect(emojis[index]),
                child: Center(
                  child: Text(
                    emojis[index],
                    style: const TextStyle(fontSize: 23),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordingStatus extends StatelessWidget {
  final String duration;
  final VoidCallback onCancel;

  const _RecordingStatus({required this.duration, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFFFF1EF),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
      child: Row(
        children: [
          const ChatRecordingIndicator(),
          const SizedBox(width: 9),
          const Expanded(
            child: Text(
              'Merekam pesan suara',
              style: TextStyle(
                color: Color(0xFF9D3932),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            duration,
            style: const TextStyle(
              color: Color(0xFF9D3932),
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          IconButton(
            tooltip: 'Batalkan rekaman',
            onPressed: onCancel,
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Color(0xFF9D3932),
            ),
          ),
        ],
      ),
    );
  }
}

class _SendOrRecordButton extends StatelessWidget {
  final bool hasText;
  final bool isRecording;
  final VoidCallback onPressed;

  const _SendOrRecordButton({
    required this.hasText,
    required this.isRecording,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isSend = hasText && !isRecording;
    final icon = isRecording
        ? Icons.stop_rounded
        : isSend
        ? Icons.send_rounded
        : Icons.mic_rounded;
    final tooltip = isRecording
        ? 'Selesai dan kirim voice note'
        : isSend
        ? 'Kirim pesan'
        : 'Rekam voice note';

    return SizedBox(
      width: 46,
      height: 46,
      child: IconButton.filled(
        key: const Key('chat-send-or-record-button'),
        tooltip: tooltip,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: isRecording
              ? const Color(0xFFE3564A)
              : const Color(0xFF005FA3),
          foregroundColor: Colors.white,
        ),
        icon: Icon(icon, size: 21),
      ),
    );
  }
}
