import 'package:network_tables/entry.dart';

enum IsolateMessageType {
  create,
  update,
  delete,
}

class IsolateMessage {
  IsolateMessageType _type = IsolateMessageType.create;
  IsolateMessageType get type => _type;

  late Entry _entry;
  Entry get entry => _entry;

  IsolateMessage(IsolateMessageType type, Entry entry) {
    _type = type;
    _entry = entry;
  }
}
