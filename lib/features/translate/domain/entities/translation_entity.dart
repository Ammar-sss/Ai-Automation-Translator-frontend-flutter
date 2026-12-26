class TranslationEntity {
  const new({
    required this.termWord,
    required this.exampleSentence,
    required this.termDefinitions,
    required this.exampleDefinition,
  });

  final String termWord;
  final String exampleSentence;
  final Set<String> termDefinitions;
  final String exampleDefinition;
}
