import 'tone.dart';

const starterTones = [
  Tone(
    name: 'Classic Clean',
    category: 'Clean',
    guitar: 'Strat-style guitar, neck single-coil',
    ampSettings: 'Clean channel — Gain: 2  Bass: 5  Mid: 5  Treble: 6',
    pedalSettings: 'Spring reverb — Mix: 2',
    notes:
        'A clear, rounded starting point for chords and arpeggios. '
        'Keep the amp below breakup and set the master volume to suit the room.',
    isStarter: true,
  ),
  Tone(
    name: 'Blues Overdrive',
    category: 'Blues',
    guitar: 'Strat-style guitar, neck single-coil',
    ampSettings: 'Clean channel — Gain: 4  Bass: 4  Mid: 6  Treble: 5',
    pedalSettings: 'Overdrive — Drive: 3  Tone: 5  Level: 6',
    notes:
        'Mild breakup for bends and expressive phrasing. Pick lightly or '
        'roll back the guitar volume for a cleaner sound.',
    isStarter: true,
  ),
  Tone(
    name: 'Classic Rock Crunch',
    category: 'Rock',
    guitar: 'Les Paul-style guitar, bridge humbucker',
    ampSettings: 'Crunch channel — Gain: 5  Bass: 5  Mid: 7  Treble: 6',
    pedalSettings: 'Overdrive boost — Drive: 1  Tone: 5  Level: 6',
    notes:
        'Mid-forward crunch for open chords and classic rock riffs. '
        'Bypass the boost if the amp already has enough bite.',
    isStarter: true,
  ),
  Tone(
    name: 'Heavy Metal Rhythm',
    category: 'Metal',
    guitar: 'Solid-body guitar, high-output bridge humbucker',
    ampSettings: 'High-gain channel — Gain: 6  Bass: 5  Mid: 4  Treble: 6',
    pedalSettings: 'Overdrive boost — Drive: 0  Tone: 6  Level: 8',
    notes:
        'Tight rhythm tone for palm-muted riffs. The low-drive boost '
        'tightens the low end. Back off the amp gain if chords blur together.',
    isStarter: true,
  ),
  Tone(
    name: 'High Gain Lead',
    category: 'Lead',
    guitar: 'Les Paul-style guitar, neck humbucker',
    ampSettings: 'Lead channel — Gain: 7  Bass: 4  Mid: 7  Treble: 5',
    pedalSettings:
        'Delay — Mix: 2  Feedback: 3  Time: 350 ms\n'
        'Plate reverb — Mix: 2',
    notes:
        'A sustained lead tone with enough mids to cut through a mix. '
        'Keep the delay quiet so fast lines stay clear.',
    isStarter: true,
  ),
  Tone(
    name: 'Ambient Clean',
    category: 'Ambient',
    guitar: 'Strat-style guitar, neck and middle single-coils',
    ampSettings: 'Clean channel — Gain: 2  Bass: 4  Mid: 5  Treble: 5',
    pedalSettings:
        'Delay — Mix: 4  Feedback: 4  Time: 450 ms\n'
        'Hall reverb — Mix: 5  Decay: 7',
    notes:
        'A spacious starting point for swells and slow arpeggios. '
        'Reduce reverb mix if the room is already lively.',
    isStarter: true,
  ),
  Tone(
    name: 'Funk Clean',
    category: 'Funk',
    guitar: 'Strat-style guitar, bridge and middle single-coils',
    ampSettings: 'Clean channel — Gain: 2  Bass: 4  Mid: 5  Treble: 7',
    pedalSettings: 'Compressor — Sustain: 4  Attack: 5  Level: 5',
    notes:
        'Bright and percussive for muted sixteenth-note rhythms. '
        'Set the compressor level so bypass and engaged volumes match.',
    isStarter: true,
  ),
  Tone(
    name: 'Fuzz Rock',
    category: 'Rock',
    guitar: 'Solid-body guitar, bridge humbucker',
    ampSettings: 'Clean channel — Gain: 3  Bass: 4  Mid: 6  Treble: 5',
    pedalSettings: 'Fuzz — Sustain: 7  Tone: 5  Level: 5',
    notes:
        'Thick sustain for power chords and single-note riffs. '
        'Trim bass if the fuzz sounds loose, and adjust level to match bypass.',
    isStarter: true,
  ),
];
