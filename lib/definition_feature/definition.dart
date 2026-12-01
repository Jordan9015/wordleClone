// Model for mapping API response to get word definition
class DictionaryResponse {
  final String word;
  final List<Meaning> meanings;

  DictionaryResponse({
    required this.word, 
    required this.meanings});

  factory DictionaryResponse.fromJson(Map<String, dynamic> json) {
    var meaningsJson = json['meanings'] as List<dynamic>;
    List<Meaning> meaningsList = meaningsJson
        .map((meaningJson) => Meaning.fromJson(meaningJson))
        .toList();

    return DictionaryResponse(
      word: json['word'] as String,
      meanings: meaningsList,
    );
  }
}

class Meaning {
  final String partOfSpeech;
  final List<Definition> definitions;
  final List<String> synonyms;
  final List<String> antonyms;

  Meaning({
    required this.partOfSpeech,
    required this.definitions,
    this.synonyms = const [],
    this.antonyms = const [],
  });

  factory Meaning.fromJson(Map<String, dynamic> json) {
    var definitionsJson = json['definitions'] as List<dynamic>;
    List<Definition> definitionsList = definitionsJson
        .map((definitionJson) => Definition.fromJson(definitionJson))
        .toList();

    return Meaning(
      partOfSpeech: json['partOfSpeech'] as String,
      definitions: definitionsList,
    );
  }
}

class Definition {
  final String definition;
  final List<String> synonyms;
  final List<String> antonyms;

  Definition({
    required this.definition,
    this.synonyms = const [],
    this.antonyms = const [],
  });

  factory Definition.fromJson(Map<String, dynamic> json) {
    return Definition(
      definition: json['definition'] as String,
      synonyms: List<String>.from(json['synonyms'] ?? []),
      antonyms: List<String>.from(json['antonyms'] ?? []),
    );
  }

}
