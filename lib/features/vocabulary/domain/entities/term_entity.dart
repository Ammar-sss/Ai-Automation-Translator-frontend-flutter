class TermEntity {
  const new({
    required this.id,
    required this.termWord,
    required this.definitions,
    required this.examples,
    required this.exampleDefinitions,
    this.sourceLanguage,
    this.targetLanguage,
  });

  final int id;
  final String termWord;
  final String? sourceLanguage;
  final String? targetLanguage;
  final Set<String> definitions;
  final Set<String> examples;
  final Set<String> exampleDefinitions;
}
