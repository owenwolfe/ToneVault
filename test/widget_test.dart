import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tonevault/firebase_backend.dart';
import 'package:tonevault/main.dart';
import 'package:tonevault/retro.dart';
import 'package:tonevault/starter_tones.dart';
import 'package:tonevault/tone.dart';

const fieldLabels = [
  'Tone Name',
  'Artist',
  'Guitar / Pickup',
  'Amplifier Settings',
  'Pedal Settings',
  'Notes',
];

void main() {
  testWidgets('missing platform options show Firebase setup instructions', (
    tester,
  ) async {
    await tester.pumpWidget(
      FirebaseStartup(
        initialize: () => throw UnsupportedError('Missing platform options'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Firebase setup is required'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('compact layout keeps content visible', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SizedBox(
          height: 300,
          child: RetroScaffold(
            appBar: PreferredSize(preferredSize: Size.zero, child: SizedBox()),
            body: Text('Content stays visible'),
          ),
        ),
      ),
    );
    // A small viewport gets the compact signal strip.
    await tester.binding.setSurfaceSize(const Size(320, 400));
    await tester.pumpAndSettle();
    expect(find.text('LIVE AT TONEVAULT'), findsNothing);
    expect(find.text('Content stays visible'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('details hides missing attachments', (tester) async {
    await pumpApp(tester, FakeAuth(), FakeToneStore());
    await enterCredentials(tester);
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enter Sandman'));
    await tester.pumpAndSettle();
    expect(find.text('Play Tone Recording'), findsNothing);
    expect(find.text('View Equipment Photo'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('filters the library by song and category', (tester) async {
    final store = FakeToneStore();
    await store.save(
      const Tone(name: 'Demo tone', song: 'Demo song', category: 'Rock'),
    );
    await pumpApp(tester, FakeAuth(uid: 'test-user'), store);
    await tester.tap(find.byTooltip('Search tones'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'demo song');
    await tester.pumpAndSettle();
    expect(find.text('Demo tone'), findsOneWidget);
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Category').last);
    await tester.pumpAndSettle();
    expect(find.text('No matching tones.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'ROCK');
    await tester.pumpAndSettle();
    expect(find.text('Demo tone'), findsOneWidget);
  });

  testWidgets('filters, searches, recreates and customizes a starter tone', (
    tester,
  ) async {
    final starter = starterTones.first;
    final store = FakeToneStore();
    await store.save(starter);
    await pumpApp(tester, FakeAuth(uid: 'test-user'), store);

    await tester.tap(find.byTooltip('Filter tones'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(CheckedPopupMenuItem<ToneFilter>, 'Starter tones'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Enter Sandman'), findsNothing);
    expect(find.textContaining('Starter tone ·'), findsOneWidget);

    await tester.tap(find.byTooltip('Search tones'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'clean');
    await tester.pumpAndSettle();
    expect(find.text('Clean Tone'), findsNothing);
    await tester.tap(find.text(starter.name));
    await tester.pumpAndSettle();
    expect(find.text('Starter tone'), findsOneWidget);

    await tapListAction(tester, 'Recreate Tone');
    expect(find.widgetWithText(CheckboxListTile, 'Gain: 2'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.widgetWithText(CheckboxListTile, 'Mix: 2'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.widgetWithText(CheckboxListTile, 'Mix: 2'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tapListAction(tester, 'Use as Template');
    expect(find.text('Create Tone'), findsOneWidget);
    for (final (label, value) in [
      ('Tone Name', starter.name),
      ('Guitar / Pickup', starter.guitar),
      ('Amplifier Settings', starter.ampSettings),
      ('Pedal Settings', starter.pedalSettings),
      ('Notes', starter.notes),
      ('Category', starter.category),
    ]) {
      final field = find.widgetWithText(TextField, label);
      await tester.scrollUntilVisible(
        field,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.widget<TextField>(field).controller!.text, value);
      if (label == 'Tone Name') await tester.enterText(field, 'My clean tone');
      if (label == 'Category') await tester.enterText(field, 'Practice');
    }
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tapListAction(tester, 'Save Tone');

    final original = store._tones.singleWhere((tone) => tone.isStarter);
    final copy = store._tones.singleWhere(
      (tone) => tone.name == 'My clean tone',
    );
    expect(copy.id, isNot(original.id));
    expect(copy.category, 'Practice');
    expect(original.category, starter.category);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Filter tones'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(CheckedPopupMenuItem<ToneFilter>, 'Custom tones'),
    );
    await tester.pumpAndSettle();
    expect(find.text(starter.name), findsNothing);
    await tester.tap(find.text(copy.name));
    await tester.pumpAndSettle();
    await tapListAction(tester, 'Edit Tone');
    await tester.enterText(find.byType(TextField).first, 'Edited clean tone');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tapListAction(tester, 'Save Tone');
    expect(
      store._tones.singleWhere((tone) => tone.id == copy.id).name,
      'Edited clean tone',
    );
    expect(
      store._tones.singleWhere((tone) => tone.id == original.id).name,
      starter.name,
    );
  });

  test('a user tone template copies settings without sharing attachments', () {
    const source = Tone(
      id: 'attached',
      name: 'Attached tone',
      artist: 'Artist',
      song: 'Song',
      photoPath: 'source-photo',
      audioPath: 'source-recording',
    );
    final template = source.asTemplate();
    expect(template.id, isNull);
    expect(template.toMap(), {
      ...source.toMap(),
      'photoPath': '',
      'audioPath': '',
    });
  });

  testWidgets('starter setup failure leaves the library usable and can retry', (
    tester,
  ) async {
    final store = FakeToneStore()..rejectStarterSetup = true;
    await pumpApp(tester, FakeAuth(uid: 'test-user'), store);
    expect(find.text('Could not add starter tones.'), findsOneWidget);
    expect(find.text('Enter Sandman'), findsOneWidget);

    store.rejectStarterSetup = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Could not add starter tones.'), findsNothing);
  });

  testWidgets('edit, recreate, and delete a saved tone', (tester) async {
    await pumpApp(tester, FakeAuth(uid: 'test-user'), FakeToneStore());
    await tester.tap(find.text('Enter Sandman'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Edit Tone'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit Tone'));
    await tester.pumpAndSettle();

    final original = [
      'Enter Sandman',
      'Metallica',
      'ESP - Bridge Pickup',
      'Gain: 7  Bass: 6  Mid: 4  Treble: 7',
      'Overdrive - Gain: 3  Level: 8',
      'Heavy rhythm tone',
    ];
    final updated = [
      'Updated tone',
      'Updated artist',
      'Telecaster',
      'Gain 5',
      'Delay 3',
      'Updated notes',
    ];
    for (var i = 0; i < original.length; i++) {
      final field = find.widgetWithText(TextField, fieldLabels[i]);
      await tester.scrollUntilVisible(
        field,
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(field).controller!.text, original[i]);
      await tester.enterText(field, updated[i]);
    }
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Save Tone'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Tone'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, 1000));
    await tester.pumpAndSettle();
    for (final value in updated.skip(1)) {
      await tester.scrollUntilVisible(
        find.text(value),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text(value), findsOneWidget);
    }
    await tester.scrollUntilVisible(
      find.text('Recreate Tone'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recreate Tone'));
    await tester.pumpAndSettle();
    expect(find.text('Updated tone'), findsOneWidget);
    expect(find.text('Gain 5'), findsWidgets);
    final check = find.byType(CheckboxListTile).first;
    await tester.tap(check);
    await tester.pump();
    expect(tester.widget<CheckboxListTile>(check).value, isTrue);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Updated tone'), findsOneWidget);
    expect(find.text('Updated artist'), findsOneWidget);
    expect(find.text('Enter Sandman'), findsNothing);

    await tester.tap(find.text('Updated tone'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Edit Tone'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit Tone'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Unsaved change');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Unsaved change'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Delete Tone'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete Tone'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(ToneDetailsScreen), findsOneWidget);
    await tester.tap(find.text('Delete Tone'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.byType(ToneLibraryScreen), findsOneWidget);
    expect(find.text('Updated tone'), findsNothing);
    expect(find.byType(ListTile), findsNWidgets(2));
  });

  testWidgets('save a tone and open its details', (tester) async {
    await pumpApp(tester, FakeAuth(), FakeToneStore());
    await enterCredentials(tester);
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    final values = [
      'My tone',
      'My song',
      'Telecaster',
      'Gain 4',
      'Delay 2',
      'Practice',
    ];
    for (var i = 0; i < values.length; i++) {
      final field = find.widgetWithText(TextField, fieldLabels[i]);
      await tester.scrollUntilVisible(
        field,
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.enterText(field, values[i]);
    }
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Save Tone'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Tone'));
    await tester.pumpAndSettle();
    expect(find.text('My tone'), findsOneWidget);

    await tester.tap(find.text('My tone'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, 1000));
    await tester.pumpAndSettle();
    for (final value in values.skip(1)) {
      await tester.scrollUntilVisible(
        find.text(value),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text(value), findsOneWidget);
    }
  });

  testWidgets('blank name stays on the form and back cancels', (tester) async {
    await pumpApp(tester, FakeAuth(uid: 'test-user'), FakeToneStore());
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '   ');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Save Tone'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Tone'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a tone name'), findsOneWidget);
    expect(find.byType(CreateToneScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(ListTile), findsNWidgets(3));
  });

  testWidgets('register, log out, and sign back in', (tester) async {
    final auth = FakeAuth();
    await pumpApp(tester, auth, FakeToneStore());

    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your email and password.'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    await enterCredentials(tester);
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();
    expect(auth.registrations, 1);
    expect(find.text('My Tones'), findsOneWidget);

    await tester.tap(find.byTooltip('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Enter Sandman'), findsNothing);

    await enterCredentials(tester);
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Enter Sandman'), findsOneWidget);
  });

  testWidgets('shows sign-in and save errors without leaving the form', (
    tester,
  ) async {
    final auth = FakeAuth()..rejectLogin = true;
    final store = FakeToneStore()..rejectSave = true;
    await pumpApp(tester, auth, store);

    await enterCredentials(tester);
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('The email or password is incorrect.'), findsOneWidget);

    auth.rejectLogin = false;
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Unsaved tone');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Save Tone'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save Tone'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Tone'));
    await tester.pumpAndSettle();
    expect(find.byType(CreateToneScreen), findsOneWidget);
    expect(find.text('Could not save this tone. Try again.'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, 1000));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField).first).controller!.text,
      'Unsaved tone',
    );
  });
}

Future<void> tapListAction(WidgetTester tester, String label) async {
  final action = find.text(label);
  await tester.scrollUntilVisible(
    action,
    160,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.ensureVisible(action);
  await tester.pumpAndSettle();
  await tester.tap(action);
  await tester.pumpAndSettle();
}

Future<void> pumpApp(
  WidgetTester tester,
  FakeAuth auth,
  FakeToneStore store,
) async {
  addTearDown(auth.changes.close);
  addTearDown(store.changes.close);
  await tester.pumpWidget(ToneVaultApp(auth: auth, toneStoreFor: (_) => store));
  await tester.pumpAndSettle();
}

Future<void> enterCredentials(WidgetTester tester) async {
  await tester.enterText(
    find.widgetWithText(TextField, 'Email'),
    'guitarist@example.com',
  );
  await tester.enterText(
    find.widgetWithText(TextField, 'Password'),
    'example!',
  );
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

class FakeAuth implements AuthService {
  FakeAuth({this.uid});

  final changes = StreamController<String?>.broadcast();
  String? uid;
  int registrations = 0;
  bool rejectLogin = false;

  @override
  Stream<String?> authStateChanges() async* {
    yield uid;
    yield* changes.stream;
  }

  @override
  Future<void> signIn(String email, String password) async {
    if (rejectLogin) throw FirebaseAuthException(code: 'invalid-credential');
    uid = 'test-user';
    changes.add(uid);
  }

  @override
  Future<void> register(String email, String password) async {
    registrations++;
    await signIn(email, password);
  }

  @override
  Future<void> signOut() async {
    uid = null;
    changes.add(null);
  }
}

class FakeToneStore implements ToneStore {
  final changes = StreamController<List<Tone>>.broadcast();
  bool rejectSave = false;
  bool rejectStarterSetup = false;
  int _nextId = 0;
  final _tones = [
    const Tone(
      id: 'sandman',
      name: 'Enter Sandman',
      artist: 'Metallica',
      guitar: 'ESP - Bridge Pickup',
      ampSettings: 'Gain: 7  Bass: 6  Mid: 4  Treble: 7',
      pedalSettings: 'Overdrive - Gain: 3  Level: 8',
      notes: 'Heavy rhythm tone',
    ),
    const Tone(id: 'clean', name: 'Clean Tone', guitar: 'Stratocaster'),
    const Tone(id: 'blues', name: 'Blues Lead', guitar: 'Les Paul'),
  ];

  @override
  Future<void> initializeStarterTones() async {
    if (rejectStarterSetup) throw StateError('Starter setup failed');
  }

  @override
  Stream<List<Tone>> watchTones() async* {
    yield List.of(_tones);
    yield* changes.stream;
  }

  @override
  Future<void> save(Tone tone) async {
    if (rejectSave) throw StateError('Save failed');
    final index = _tones.indexWhere((saved) => saved.id == tone.id);
    if (index == -1) {
      _tones.add(Tone.fromMap('new-tone-${_nextId++}', tone.toMap()));
    } else {
      _tones[index] = tone;
    }
    changes.add(List.of(_tones));
  }

  @override
  Future<void> delete(String id) async {
    _tones.removeWhere((tone) => tone.id == id);
    changes.add(List.of(_tones));
  }
}
