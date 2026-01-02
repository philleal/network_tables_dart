import 'dart:convert';
import 'dart:developer' as dev;

class Nt41AnnounceParams {
  int id = 0;
  String name = "";
  Map<String, dynamic> properties = {};
  String type = "";

  Nt41AnnounceParams({
    required this.id,
    required this.name,
    required this.properties,
    required this.type,
  });

  static Nt41AnnounceParams fromJSON(String jsonString) {
    Map<String, dynamic> _rawResponse = jsonDecode(jsonString);

    return Nt41AnnounceParams(
      id: _rawResponse["id"],
      name: _rawResponse["name"],
      properties: _rawResponse["properties"],
      type: _rawResponse["type"],
    );
  }

  static Nt41AnnounceParams fromMap(Map<String, dynamic> map) {
    return Nt41AnnounceParams(
      id: map["id"],
      name: map["name"],
      properties: map["properties"],
      type: map["type"],
    );
  }
}
