import 'dart:io';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';

Future<String> uploadAttachment(String path, {required bool photo}) async {
  final uid = FirebaseAuth.instance.currentUser!.uid;
  final file = File(path);
  final ref = FirebaseStorage.instance.ref(
    'users/$uid/tones/${DateTime.now().microsecondsSinceEpoch}-${photo ? 'photo' : 'audio'}',
  );
  await ref.putFile(
    file,
    SettableMetadata(
      contentType: photo
          ? 'image/${path.toLowerCase().endsWith('.png') ? 'png' : 'jpeg'}'
          : 'audio/mp4',
    ),
  );
  return ref.fullPath;
}

Future<void> discardAttachments(Iterable<String> paths) async {
  for (final path in paths.where((p) => p.isNotEmpty)) {
    try {
      await FirebaseStorage.instance.ref(path).delete();
    } on FirebaseException catch (error) {
      if (error.code != 'object-not-found') {
        debugPrint('Attachment cleanup failed: ${error.code}');
      }
    }
  }
}

class SavedPhoto extends StatefulWidget {
  const SavedPhoto(this.path, {super.key});
  final String path;
  @override
  State<SavedPhoto> createState() => _SavedPhotoState();
}

class _SavedPhotoState extends State<SavedPhoto> {
  late final photo = FirebaseStorage.instance
      .ref(widget.path)
      .getData(12 * 1024 * 1024);
  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List?>(
    future: photo,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const LinearProgressIndicator();
      }
      if (!snapshot.hasData) return const Text('Equipment photo unavailable.');
      return Image.memory(
        snapshot.data!,
        height: 200,
        semanticLabel: 'Equipment photo',
        errorBuilder: (_, _, _) => const Text('Cannot display this photo.'),
      );
    },
  );
}

class SamplePlayer extends StatefulWidget {
  const SamplePlayer(this.path, {this.local = false, super.key});
  final String path;
  final bool local;
  @override
  State<SamplePlayer> createState() => _SamplePlayerState();
}

class _SamplePlayerState extends State<SamplePlayer> {
  AudioPlayer? player;
  bool loading = false;
  @override
  void dispose() {
    player?.dispose();
    super.dispose();
  }

  Future<void> play() async {
    setState(() => loading = true);
    try {
      final audio = player ??= AudioPlayer();
      if (audio.state == PlayerState.playing) {
        await audio.stop();
      } else {
        final source = widget.local
            ? DeviceFileSource(widget.path)
            : BytesSource(
                (await FirebaseStorage.instance
                    .ref(widget.path)
                    .getData(12 * 1024 * 1024))!,
                mimeType: 'audio/mp4',
              );
        if (mounted) await audio.play(source);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not play this recording. Check the file and connection.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<PlayerState>(
    stream: player?.onPlayerStateChanged,
    builder: (context, _) => OutlinedButton.icon(
      onPressed: loading ? null : play,
      icon: const Icon(Icons.audiotrack),
      label: Text(
        loading
            ? 'Loading sample…'
            : player?.state == PlayerState.playing
            ? 'Stop playback'
            : widget.local
            ? 'Preview recording'
            : 'Play Tone Recording',
      ),
    ),
  );
}
