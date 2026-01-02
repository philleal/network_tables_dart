import 'dart:ffi';

import 'package:network_tables/network_tables.dart';

class Entry {
  /*static const int TypeBoolean = 0x00;
  static const int TypeDouble = 0x01;
  static const int TypeString = 0x02;
  static const int TypeRawData = 0x03;
  static const int TypeBooleanArray = 0x10;
  static const int TypeDoubleArray = 0x11;
  static const int TypeStringArray = 0x12;
  static const int TypeRemoteProcedureCallDefinition = 0x20;*/

  String name;
  //int? type;
  EntryType type = EntryType.boolean;
  int id = 0;
  int sequenceNumber = 0;
  int flags = 0;
  dynamic entryValue;

  Entry(
    this.name,
    this.type,
    this.id,
    this.sequenceNumber,
    this.flags,
    this.entryValue,
  );
}
