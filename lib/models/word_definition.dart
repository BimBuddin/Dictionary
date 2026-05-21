import 'package:json_annotation/json_annotation.dart';

part 'word_definition.g.dart';

@JsonSerializable()
class WordDefinition {
  final String word;
  final String? phonetic;
  final List<Phonetic>? phonetics;
  final List<Meaning>? meanings;
  final List<String>? sourceUrls;

  WordDefinition({
    required this.word,
    this.phonetic,
    this.phonetics,
    this.meanings,
    this.sourceUrls,
  });

  factory WordDefinition.fromJson(Map<String, dynamic> json) =>
      _$WordDefinitionFromJson(json);

  Map<String, dynamic> toJson() => _$WordDefinitionToJson(this);
}

@JsonSerializable()
class Phonetic {
  final String? text;
  final String? audio;

  Phonetic({this.text, this.audio});

  factory Phonetic.fromJson(Map<String, dynamic> json) =>
      _$PhoneticFromJson(json);

  Map<String, dynamic> toJson() => _$PhoneticToJson(this);
}

@JsonSerializable()
class Meaning {
  final String? partOfSpeech;
  final List<Definition>? definitions;
  final List<String>? synonyms;
  final List<String>? antonyms;

  Meaning({this.partOfSpeech, this.definitions, this.synonyms, this.antonyms});

  factory Meaning.fromJson(Map<String, dynamic> json) =>
      _$MeaningFromJson(json);

  Map<String, dynamic> toJson() => _$MeaningToJson(this);
}

@JsonSerializable()
class Definition {
  final String? definition;
  final String? example;
  final List<String>? synonyms;
  final List<String>? antonyms;

  Definition({this.definition, this.example, this.synonyms, this.antonyms});

  factory Definition.fromJson(Map<String, dynamic> json) =>
      _$DefinitionFromJson(json);

  Map<String, dynamic> toJson() => _$DefinitionToJson(this);
}
