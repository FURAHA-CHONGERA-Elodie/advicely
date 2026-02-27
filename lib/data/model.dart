class Conseil {
  final String conseilTexte;
  Conseil({required this.conseilTexte});

  factory Conseil.fromJSON(Map<dynamic, dynamic> json) {
    return Conseil(conseilTexte: json["responseData"]["translatedText"] as String);
  }
}