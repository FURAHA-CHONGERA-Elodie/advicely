import 'dart:convert';

import 'package:advicely/data/model.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

Future<Conseil> genererConseil() async {
  final client = http.Client();

  try {
    // 1️⃣ API Ninjas
    final ninjasUri = Uri.parse(dotenv.env['API_URL'] ?? "") ;
    final ninjasResponse = await client.get(
      ninjasUri,
      headers: {"X-Api-key": dotenv.env['API_KEY'] ?? "",}// Mettez votre clé API ici
    );

    if (ninjasResponse.statusCode != 200) {
      throw Exception("Erreur API Ninjas: ${ninjasResponse.statusCode}");
    }

    final ninjasJson = jsonDecode(utf8.decode(ninjasResponse.bodyBytes));
    String texteAnglais = ninjasJson["advice"];

    // 🔹 Nettoyage pour éviter les caractères problématiques
    texteAnglais = Uri.encodeComponent(texteAnglais);

    // 2️⃣ Traduction MyMemory sécurisée
    final traductionUri = Uri.parse(
        "https://api.mymemory.translated.net/get?q=$texteAnglais&langpair=en|fr");

    final traductionResponse = await client.get(traductionUri);

    if (traductionResponse.statusCode != 200) {
      throw Exception("Erreur traduction: ${traductionResponse.statusCode}");
    }

    final traductionJson =
        jsonDecode(utf8.decode(traductionResponse.bodyBytes));

    String texteFrancais =
        traductionJson["responseData"]["translatedText"];

    return Conseil(conseilTexte: texteFrancais);
  } catch (e) {
    print("Erreur GenererConseil: $e");
    throw Exception("Une erreur s'est produite lors du chargement");
  }
}