class TermEntity {
  final int id;
  final String termWord;
  final String? sourceLanguage;
  final String? targetLanguage;
  final Set<String> definitions;
  final Set<String> examples;
  final Set<String> exampleDefinitions;

  const TermEntity({
    required this.id,
    required this.termWord,
    this.sourceLanguage,
    this.targetLanguage,
    required this.definitions,
    required this.examples,
    required this.exampleDefinitions,
  });
}
