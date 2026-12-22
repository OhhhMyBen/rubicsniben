class DictionaryTerm {
  final String term;
  final String fullName;
  final String category;
  final String explanation;
  final String? exampleTip;

  const DictionaryTerm({
    required this.term,
    required this.fullName,
    required this.category,
    required this.explanation,
    this.exampleTip,
  });
}
