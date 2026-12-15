abstract interface class ToneStore {
  Future<void> initializeStarterTones();
  Stream<List<Tone>> watchTones();
  Future<void> save(Tone tone);
  Future<void> delete(String id);
}

class Tone {
  const Tone({
    this.id,
    required this.name,
    this.artist = '',
    this.guitar = '',
    this.ampSettings = '',
    this.pedalSettings = '',
    this.song = '',
    this.category = '',
    this.photoPath = '',
    this.audioPath = '',
    this.notes = '',
    this.isStarter = false,
  });

  factory Tone.fromMap(String id, Map<String, dynamic> data) => Tone(
    id: id,
    name: data['name'] as String? ?? '',
    artist: data['artist'] as String? ?? '',
    guitar: data['guitar'] as String? ?? '',
    ampSettings: data['ampSettings'] as String? ?? '',
    pedalSettings: data['pedalSettings'] as String? ?? '',
    song: data['song'] as String? ?? '',
    category: data['category'] as String? ?? '',
    photoPath: data['photoPath'] as String? ?? '',
    audioPath: data['audioPath'] as String? ?? '',
    notes: data['notes'] as String? ?? '',
    isStarter: data['isStarter'] == true,
  );

  final String? id;
  final String name;
  final String artist;
  final String guitar;
  final String ampSettings;
  final String pedalSettings;
  final String song;
  final String category;
  final String photoPath;
  final String audioPath;
  final String notes;
  final bool isStarter;

  Tone asTemplate() => Tone(
    name: name,
    artist: artist,
    guitar: guitar,
    ampSettings: ampSettings,
    pedalSettings: pedalSettings,
    song: song,
    category: category,
    notes: notes,
  );

  Map<String, Object> toMap() => {
    'name': name,
    'artist': artist,
    'guitar': guitar,
    'ampSettings': ampSettings,
    'pedalSettings': pedalSettings,
    'song': song,
    'category': category,
    'photoPath': photoPath,
    'audioPath': audioPath,
    'notes': notes,
    'isStarter': isStarter,
  };
}
