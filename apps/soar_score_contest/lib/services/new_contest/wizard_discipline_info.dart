/// One heading and the lines under it in a discipline's additional info, as
/// shown in the dialog a discipline card opens.
class DisciplineAdditionalInfo {
  const DisciplineAdditionalInfo({
    required this.header,
    this.text,
    this.items = const [],
  });

  final String header;
  final String? text;
  final List<String> items;
}
