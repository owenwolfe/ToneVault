import 'dart:async';
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';

import 'media.dart';
import 'gear.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_backend.dart';
import 'firebase_options.dart';
import 'retro.dart';
import 'tone.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    FirebaseStartup(
      initialize: () => Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      ),
    ),
  );
}

class FirebaseStartup extends StatefulWidget {
  const FirebaseStartup({super.key, required this.initialize});

  final Future<FirebaseApp> Function() initialize;

  @override
  State<FirebaseStartup> createState() => _FirebaseStartupState();
}

class _FirebaseStartupState extends State<FirebaseStartup> {
  late final _firebase = Future.sync(widget.initialize);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<FirebaseApp>(
      future: _firebase,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return ToneVaultApp(
            auth: FirebaseAuthService(FirebaseAuth.instance),
            toneStoreFor: (uid) =>
                FirestoreToneStore(FirebaseFirestore.instance, uid),
          );
        }
        return MaterialApp(
          title: 'ToneVault',
          debugShowCheckedModeBanner: false,
          theme: retroTheme(),
          home: Scaffold(
            body: Center(
              child: snapshot.hasError
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        snapshot.error is UnsupportedError
                            ? 'Firebase setup is required for this platform. '
                                  'Run FlutterFire configure and select this platform. '
                                  'See the ToneVault README.'
                            : 'Could not start Firebase. Check your project '
                                  'configuration and restart ToneVault.',
                        textAlign: TextAlign.center,
                      ),
                    )
                  : const CircularProgressIndicator(),
            ),
          ),
        );
      },
    );
  }
}

class ToneVaultApp extends StatefulWidget {
  const ToneVaultApp({
    super.key,
    required this.auth,
    required this.toneStoreFor,
  });

  final AuthService auth;
  final ToneStore Function(String uid) toneStoreFor;

  @override
  State<ToneVaultApp> createState() => _ToneVaultAppState();
}

class _ToneVaultAppState extends State<ToneVaultApp> {
  late final _session = widget.auth.authStateChanges();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<String?>(
      stream: _session,
      builder: (context, snapshot) {
        final uid = snapshot.data;
        final Widget home;
        if (snapshot.hasError) {
          home = const Scaffold(
            body: Center(
              child: Text('Could not restore your session. Restart ToneVault.'),
            ),
          );
        } else if (snapshot.connectionState == ConnectionState.waiting) {
          home = const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (uid == null) {
          home = LoginScreen(auth: widget.auth);
        } else {
          home = ToneLibraryScreen(
            store: widget.toneStoreFor(uid),
            onLogout: widget.auth.signOut,
          );
        }
        return MaterialApp(
          // Drop all routes from the previous session when the user changes.
          key: ValueKey(uid),
          title: 'ToneVault',
          debugShowCheckedModeBanner: false,
          theme: retroTheme(),
          home: home,
        );
      },
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.auth});

  final AuthService auth;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit({required bool register}) async {
    final email = _email.text.trim();
    final password = _password.text;
    if (email.isEmpty || password.isEmpty) {
      _showMessage(context, 'Enter your email and password.');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);
    try {
      if (register) {
        await widget.auth.register(email, password);
      } else {
        await widget.auth.signIn(email, password);
      }
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      final message = switch (error.code) {
        'invalid-email' => 'Enter a valid email address.',
        'email-already-in-use' => 'An account already uses that email.',
        'weak-password' =>
          'Firebase requires a password of at least 6 characters.',
        'invalid-credential' ||
        'user-not-found' ||
        'wrong-password' => 'The email or password is incorrect.',
        'network-request-failed' =>
          'Check your internet connection and try again.',
        'too-many-requests' => 'Too many attempts. Try again later.',
        'operation-not-allowed' => 'Email and password sign-in is unavailable.',
        _ => register ? 'Could not create your account.' : 'Could not sign in.',
      };
      _showMessage(context, message);
    } catch (_) {
      if (mounted) {
        _showMessage(
          context,
          register ? 'Could not create your account.' : 'Could not sign in.',
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RetroScaffold(
      stageLabel: 'TONEVAULT',
      appBar: AppBar(title: const Text('ToneVault')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'TONE / VAULT',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: 3,
              ),
            ),
            const SizedBox(height: 8),
            const Text('YOUR SOUND. ON FILE.'),
            const SizedBox(height: 20),
            TextField(
              controller: _email,
              enabled: !_submitting,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _password,
              enabled: !_submitting,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 20),
            if (_submitting) const LinearProgressIndicator(),
            ElevatedButton(
              onPressed: _submitting ? null : () => _submit(register: false),
              child: const Text('Login'),
            ),
            TextButton(
              onPressed: _submitting ? null : () => _submit(register: true),
              child: const Text('Create Account'),
            ),
          ],
        ),
      ),
    );
  }
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

class ToneLibraryScreen extends StatefulWidget {
  const ToneLibraryScreen({
    super.key,
    required this.store,
    required this.onLogout,
  });

  final ToneStore store;
  final Future<void> Function() onLogout;

  @override
  State<ToneLibraryScreen> createState() => _ToneLibraryScreenState();
}

class _ToneLibraryScreenState extends State<ToneLibraryScreen> {
  late final _tones = widget.store.watchTones();
  ToneFilter _filter = ToneFilter.all;
  bool _signingOut = false;
  bool _initializingStarterTones = true;
  bool _starterSetupFailed = false;

  @override
  void initState() {
    super.initState();
    _initializeStarterTones();
  }

  Future<void> _initializeStarterTones() async {
    setState(() {
      _initializingStarterTones = true;
      _starterSetupFailed = false;
    });
    try {
      await widget.store.initializeStarterTones();
    } catch (_) {
      if (mounted) setState(() => _starterSetupFailed = true);
    } finally {
      if (mounted) setState(() => _initializingStarterTones = false);
    }
  }

  Future<void> _logout() async {
    setState(() => _signingOut = true);
    try {
      await widget.onLogout();
    } catch (_) {
      if (mounted) _showMessage(context, 'Could not log out. Try again.');
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RetroScaffold(
      stageLabel: 'THE RECORD CRATE',
      appBar: AppBar(
        title: const Text('My Tones'),
        actions: [
          IconButton(
            tooltip: 'Search tones',
            icon: const Icon(Icons.search),
            onPressed: _signingOut
                ? null
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SearchScreen(
                          store: widget.store,
                          initialFilter: _filter,
                        ),
                      ),
                    );
                  },
          ),
          _ToneFilterMenu(
            value: _filter,
            onSelected: _signingOut
                ? null
                : (filter) => setState(() => _filter = filter),
          ),
          IconButton(
            tooltip: 'Log out',
            icon: _signingOut
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.logout),
            onPressed: _signingOut ? null : _logout,
          ),
        ],
      ),
      body: Column(
        children: [
          if (_starterSetupFailed)
            MaterialBanner(
              content: const Text('Could not add starter tones.'),
              actions: [
                TextButton(
                  onPressed: _signingOut ? null : _initializeStarterTones,
                  child: const Text('Retry'),
                ),
              ],
            ),
          Expanded(
            child: StreamBuilder<List<Tone>>(
              stream: _tones,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Could not load your tones.'),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final tones = snapshot.data!.where(_filter.includes).toList();
                if (tones.isEmpty) {
                  if (_initializingStarterTones &&
                      _filter != ToneFilter.custom) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        _filter == ToneFilter.all
                            ? '[ ARCHIVE EMPTY ]\n\nTap + to save your first tone.'
                            : 'No ${_filter.label.toLowerCase()}.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                return IgnorePointer(
                  ignoring: _signingOut,
                  child: _ToneList(tones: tones, store: widget.store),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _signingOut
            ? null
            : () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CreateToneScreen(store: widget.store),
                  ),
                );
              },
        child: const Icon(Icons.add),
      ),
    );
  }
}

enum ToneFilter {
  all('All tones'),
  starter('Starter tones'),
  custom('Custom tones');

  const ToneFilter(this.label);

  final String label;

  bool includes(Tone tone) => switch (this) {
    all => true,
    starter => tone.isStarter,
    custom => !tone.isStarter,
  };
}

class _ToneFilterMenu extends StatelessWidget {
  const _ToneFilterMenu({required this.value, required this.onSelected});

  final ToneFilter value;
  final ValueChanged<ToneFilter>? onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<ToneFilter>(
      tooltip: 'Filter tones',
      icon: const Icon(Icons.filter_list),
      enabled: onSelected != null,
      initialValue: value,
      onSelected: onSelected,
      itemBuilder: (context) => [
        for (final filter in ToneFilter.values)
          CheckedPopupMenuItem(
            value: filter,
            checked: filter == value,
            child: Text(filter.label),
          ),
      ],
    );
  }
}

class _ToneList extends StatelessWidget {
  const _ToneList({required this.tones, required this.store});

  final List<Tone> tones;
  final ToneStore store;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      itemCount: tones.length,
      itemBuilder: (context, index) {
        final tone = tones[index];
        final subtitle = tone.artist.isEmpty ? tone.guitar : tone.artist;
        return ListTile(
          tileColor: Colors.white,
          leading: const Icon(Icons.music_note),
          trailing: const Icon(Icons.chevron_right),
          title: Text(
            tone.name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            tone.isStarter ? 'Starter tone · $subtitle' : subtitle,
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    ToneDetailsScreen(tone: tone, store: store),
              ),
            );
          },
        );
      },
    );
  }
}

class CreateToneScreen extends StatefulWidget {
  const CreateToneScreen({super.key, required this.store, this.tone});

  final ToneStore store;
  final Tone? tone;

  @override
  State<CreateToneScreen> createState() => _CreateToneScreenState();
}

class _CreateToneScreenState extends State<CreateToneScreen> {
  final name = TextEditingController();
  final artist = TextEditingController();
  final guitar = TextEditingController();
  final ampSettings = TextEditingController();
  final pedalSettings = TextEditingController();
  final notes = TextEditingController();
  final song = TextEditingController();
  final category = TextEditingController();
  AudioRecorder? recorder;
  Timer? limit;
  String? photo, audio;
  bool recording = false, busy = false;
  bool get locked => _saving || busy || recording;

  Future<void> pick(ImageSource source) async {
    setState(() => busy = true);
    try {
      final image = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (mounted && image != null) setState(() => photo = image.path);
    } catch (_) {
      if (mounted) {
        _showMessage(
          context,
          'Could not open the photo. Check camera access or choose from gallery.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> toggleRecording() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final mic = recorder ??= AudioRecorder();
      if (recording) {
        limit?.cancel();
        final result = await mic.stop();
        if (result != null) audio = result;
      } else {
        if (!await mic.hasPermission()) {
          if (mounted) {
            _showMessage(
              context,
              'Allow microphone access in Android Settings to record.',
            );
          }
          return;
        }
        if (!mounted) return;
        await mic.start(
          const RecordConfig(),
          path:
              '${Directory.systemTemp.path}/tone-${DateTime.now().microsecondsSinceEpoch}.m4a',
        );
        if (!mounted) return;
        limit = Timer(const Duration(seconds: 30), toggleRecording);
        recording = true;
        return;
      }
      recording = false;
    } catch (_) {
      recording = false;
      if (mounted) {
        _showMessage(
          context,
          'Recording unavailable. Check the microphone and try again.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final tone = widget.tone;
    if (tone == null) return;
    song.text = tone.song;
    category.text = tone.category;
    name.text = tone.name;
    artist.text = tone.artist;
    guitar.text = tone.guitar;
    ampSettings.text = tone.ampSettings;
    pedalSettings.text = tone.pedalSettings;
    notes.text = tone.notes;
  }

  @override
  void dispose() {
    limit?.cancel();
    recorder?.dispose();
    song.dispose();
    category.dispose();
    name.dispose();
    artist.dispose();
    guitar.dispose();
    ampSettings.dispose();
    pedalSettings.dispose();
    notes.dispose();
    super.dispose();
  }

  Future<void> saveTone() async {
    if (name.text.trim().isEmpty) {
      _showMessage(context, 'Enter a tone name');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    final uploaded = <String>[];
    final previous = widget.tone;
    var uploading = false;
    try {
      uploading = photo != null;
      final photoPath = photo == null
          ? widget.tone?.photoPath ?? ''
          : await uploadAttachment(photo!, photo: true);
      if (photo != null) uploaded.add(photoPath);
      uploading = audio != null;
      final audioPath = audio == null
          ? widget.tone?.audioPath ?? ''
          : await uploadAttachment(audio!, photo: false);
      if (audio != null) uploaded.add(audioPath);
      uploading = false;
      final tone = Tone(
        id: widget.tone?.id,
        isStarter: widget.tone?.isStarter ?? false,
        song: song.text.trim(),
        category: category.text.trim(),
        photoPath: photoPath,
        audioPath: audioPath,
        name: name.text.trim(),
        artist: artist.text.trim(),
        guitar: guitar.text.trim(),
        ampSettings: ampSettings.text.trim(),
        pedalSettings: pedalSettings.text.trim(),
        notes: notes.text.trim(),
      );
      await widget.store.save(tone);
      uploaded.clear();
      if (previous != null) {
        unawaited(
          discardAttachments([
            if (photoPath != previous.photoPath) previous.photoPath,
            if (audioPath != previous.audioPath) previous.audioPath,
          ]),
        );
      }
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.pop(context, tone);
      }
    } catch (error) {
      unawaited(discardAttachments(uploaded));
      if (mounted) {
        _showMessage(
          context,
          uploading &&
                  error is FirebaseException &&
                  error.code == 'object-not-found'
              ? 'Firebase Storage could not find the configured bucket. Discard the new photo or recording to save the tone without it, or set up Storage and retry.'
              : uploading
              ? 'Could not upload the attachment. Check Firebase Storage permissions and your connection. Discard the new attachment to save without it.'
              : 'Could not save this tone. Try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RetroScaffold(
      stageLabel: 'SOUNDCHECK / DIAL IT IN',
      appBar: AppBar(
        title: Text(widget.tone?.id == null ? 'Create Tone' : 'Edit Tone'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            enabled: !_saving,
            controller: name,
            decoration: const InputDecoration(
              labelText: 'Tone Name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            enabled: !_saving,
            controller: artist,
            decoration: const InputDecoration(
              labelText: 'Artist',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            enabled: !_saving,
            controller: guitar,
            decoration: const InputDecoration(
              labelText: 'Guitar / Pickup',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            enabled: !_saving,
            controller: ampSettings,
            decoration: const InputDecoration(
              labelText: 'Amplifier Settings',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            enabled: !_saving,
            controller: pedalSettings,
            decoration: const InputDecoration(
              labelText: 'Pedal Settings',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            enabled: !_saving,
            controller: notes,
            decoration: const InputDecoration(
              labelText: 'Notes',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          for (final field in [(song, 'Song'), (category, 'Category')])
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextField(
                controller: field.$1,
                enabled: !_saving,
                decoration: InputDecoration(
                  labelText: field.$2,
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
          if (photo != null)
            Image.file(
              File(photo!),
              height: 160,
              errorBuilder: (_, _, _) => const Text('Photo unavailable'),
            )
          else if (widget.tone?.photoPath.isNotEmpty == true)
            SavedPhoto(widget.tone!.photoPath),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton(
                onPressed: locked ? null : () => pick(ImageSource.camera),
                child: const Text('Take photo'),
              ),
              OutlinedButton(
                onPressed: locked ? null : () => pick(ImageSource.gallery),
                child: const Text('Choose from gallery'),
              ),
              if (photo != null)
                TextButton(
                  onPressed: locked ? null : () => setState(() => photo = null),
                  child: const Text('Discard new photo'),
                ),
            ],
          ),
          if (!recording && !busy && audio != null)
            SamplePlayer(audio!, local: true, key: ValueKey(audio)),
          if (!recording &&
              !busy &&
              audio == null &&
              widget.tone?.audioPath.isNotEmpty == true)
            SamplePlayer(widget.tone!.audioPath),
          OutlinedButton.icon(
            onPressed: _saving || busy ? null : toggleRecording,
            icon: Icon(recording ? Icons.stop : Icons.mic),
            label: Text(
              recording
                  ? 'Stop recording'
                  : audio == null && widget.tone?.audioPath.isNotEmpty != true
                  ? 'Record sample (30 s max)'
                  : 'Re-record sample',
            ),
          ),
          if (audio != null)
            TextButton(
              onPressed: locked ? null : () => setState(() => audio = null),
              child: const Text('Discard new recording'),
            ),
          const SizedBox(height: 20),
          if (_saving) const LinearProgressIndicator(),
          ElevatedButton(
            onPressed: locked ? null : saveTone,
            child: const Text('Save Tone'),
          ),
        ],
      ),
    );
  }
}

class ToneDetailsScreen extends StatefulWidget {
  const ToneDetailsScreen({super.key, required this.tone, required this.store});

  final Tone tone;
  final ToneStore store;

  @override
  State<ToneDetailsScreen> createState() => _ToneDetailsScreenState();
}

class _ToneDetailsScreenState extends State<ToneDetailsScreen> {
  late Tone tone;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    tone = widget.tone;
  }

  Future<void> editTone() async {
    final updatedTone = await Navigator.push<Tone>(
      context,
      MaterialPageRoute(
        builder: (context) => CreateToneScreen(tone: tone, store: widget.store),
      ),
    );
    if (!mounted || updatedTone == null) return;
    setState(() => tone = updatedTone);
  }

  Future<void> deleteTone() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Tone?'),
        content: Text('Delete "${tone.name}" from your library?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => _deleting = true);
    try {
      await widget.store.delete(tone.id!);
      unawaited(discardAttachments([tone.photoPath, tone.audioPath]));
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        _showMessage(context, 'Could not delete this tone. Try again.');
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RetroScaffold(
      stageLabel: 'ON THE SETLIST',
      appBar: AppBar(title: Text(tone.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            tone.name,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          if (tone.isStarter)
            Text(
              'Starter tone',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          if (tone.artist.isNotEmpty) Text(tone.artist),
          if (tone.song.isNotEmpty) Text(tone.song),
          if (tone.category.isNotEmpty) Text(tone.category),
          const Divider(),
          ListTile(title: const Text('Guitar'), subtitle: Text(tone.guitar)),
          ListTile(
            title: const Text('Amplifier'),
            subtitle: Text(tone.ampSettings),
          ),
          ListTile(
            title: const Text('Pedals'),
            subtitle: Text(tone.pedalSettings),
          ),
          ListTile(title: const Text('Notes'), subtitle: Text(tone.notes)),
          const SizedBox(height: 10),
          if (_deleting) const LinearProgressIndicator(),
          ElevatedButton.icon(
            onPressed: _deleting ? null : editTone,
            icon: const Icon(Icons.edit),
            label: const Text('Edit Tone'),
          ),
          ElevatedButton.icon(
            onPressed: _deleting
                ? null
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CreateToneScreen(
                          tone: tone.asTemplate(),
                          store: widget.store,
                        ),
                      ),
                    );
                  },
            icon: const Icon(Icons.copy),
            label: const Text('Use as Template'),
          ),
          ElevatedButton.icon(
            onPressed: _deleting ? null : deleteTone,
            icon: const Icon(Icons.delete),
            label: const Text('Delete Tone'),
          ),
          if (tone.photoPath.isNotEmpty)
            SavedPhoto(tone.photoPath, key: ValueKey(tone.photoPath)),
          if (tone.audioPath.isNotEmpty)
            SamplePlayer(tone.audioPath, key: ValueKey(tone.audioPath)),
          ElevatedButton(
            onPressed: _deleting
                ? null
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => RecreationScreen(tone: tone),
                      ),
                    );
                  },
            child: const Text('Recreate Tone'),
          ),
        ],
      ),
    );
  }
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.store,
    this.initialFilter = ToneFilter.all,
  });

  final ToneStore store;
  final ToneFilter initialFilter;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final _tones = widget.store.watchTones();
  late ToneFilter _filter = widget.initialFilter;
  String _query = '';
  String field = 'All fields';

  @override
  Widget build(BuildContext context) {
    return RetroScaffold(
      stageLabel: 'TUNE THE FREQUENCY',
      appBar: AppBar(
        title: const Text('Search Tones'),
        actions: [
          _ToneFilterMenu(
            value: _filter,
            onSelected: (filter) => setState(() => _filter = filter),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (value) =>
                  setState(() => _query = value.trim().toLowerCase()),
              decoration: const InputDecoration(
                labelText: 'Search',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          DropdownButton<String>(
            value: field,
            items: [
              for (final label in [
                'All fields',
                'Tone name',
                'Artist',
                'Song',
                'Category',
              ])
                DropdownMenuItem(value: label, child: Text(label)),
            ],
            onChanged: (v) => setState(() => field = v!),
          ),
          Expanded(
            child: StreamBuilder<List<Tone>>(
              stream: _tones,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Could not load your tones.'),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final matches = snapshot.data!.where((tone) {
                  if (!_filter.includes(tone)) return false;
                  final fields = {
                    'Tone name': tone.name,
                    'Artist': tone.artist,
                    'Song': tone.song.isEmpty ? tone.artist : tone.song,
                    'Category': tone.category,
                    'Guitar': tone.guitar,
                  };
                  return fields.entries.any(
                    (e) =>
                        (field == 'All fields' || e.key == field) &&
                        e.value.toLowerCase().contains(_query),
                  );
                }).toList();
                if (matches.isEmpty) {
                  return const Center(child: Text('No matching tones.'));
                }
                return _ToneList(tones: matches, store: widget.store);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class RecreationScreen extends StatelessWidget {
  const RecreationScreen({super.key, required this.tone});

  final Tone tone;

  @override
  Widget build(BuildContext context) {
    return RetroScaffold(
      stageLabel: 'PLUG IN / PLAY IT BACK',
      appBar: AppBar(title: const Text('Recreate Tone')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            tone.name,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          for (final entry in [
            ('Guitar', tone.guitar),
            ('Amplifier', tone.ampSettings),
            ('Pedals', tone.pedalSettings),
          ])
            if (entry.$2.isNotEmpty) GearChecklist(entry.$1, entry.$2),
          if (tone.photoPath.isNotEmpty) SavedPhoto(tone.photoPath),
          if (tone.audioPath.isNotEmpty) SamplePlayer(tone.audioPath),
        ],
      ),
    );
  }
}
