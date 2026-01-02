import 'dart:convert';
import 'dart:developer' as dev;

class Nt41Publish {
  String name = "";
  int pubid = 0;
  String type = "";
  Map<String, dynamic> properties = {};

  Nt41Publish({
    required this.name,
    required this.pubid,
    required this.type,
    required this.properties,
  });

  Nt41Publish fromJSON(String JSON) {
    Map<String, dynamic> _rawResponse = jsonDecode(JSON);

    return Nt41Publish(
      name: _rawResponse["name"],
      pubid: _rawResponse["pubid"],
      properties: _rawResponse["properties"],
      type: _rawResponse["type"],
    );
  }
}
