import 'dart:convert';
import 'dart:developer' as dev;

class NT41_JSON {
  String method = "";
  dynamic params;

  NT41_JSON({
    required this.method,
    required this.params,
  });

  static NT41_JSON fromJSON(String jsonString) {
    Map<String, dynamic> _rawResponse = jsonDecode(jsonString);
    //dynamic _rawResponse = jsonDecode(jsonString);
    //List<dynamic> _rawResponse = jsonDecode(jsonString);
    //return NT41_JSON(method: _rawResponse[0]["method"], params: "");
    return NT41_JSON(method: _rawResponse["method"], params: "");
  }

  static NT41_JSON fromMap(Map<String, dynamic> data) {
    return NT41_JSON(method: data["method"], params: data["params"]);
  }
}
