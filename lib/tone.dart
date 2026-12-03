abstract interface class ToneStore {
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
    this.notes = '',
  });

  factory Tone.fromMap(String id, Map<String, dynamic> data) => Tone(
    id: id,
    name: data['name'] as String? ?? '',
    artist: data['artist'] as String? ?? '',
    guitar: data['guitar'] as String? ?? '',
    ampSettings: data['ampSettings'] as String? ?? '',
    pedalSettings: data['pedalSettings'] as String? ?? '',
    notes: data['notes'] as String? ?? '',
  );

  final String? id;
  final String name;
  final String artist;
  final String guitar;
  final String ampSettings;
  final String pedalSettings;
  final String notes;

  Map<String, String> toMap() => {
    'name': name,
    'artist': artist,
    'guitar': guitar,
    'ampSettings': ampSettings,
    'pedalSettings': pedalSettings,
    'notes': notes,
  };
}
