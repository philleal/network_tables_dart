import 'package:network_tables/entry.dart';
import 'package:network_tables/network_tables.dart';
import 'dart:developer' as dev;

Map<String, Entry> entries = {};

void entryReceived(Entry entry) {
  dev.log(
      "onEntryReceived called for entry: ${entry.name} value: ${entry.entryValue}");

  entries[entry.name] = entry;

  /*if (!_entries.containsKey(entry.name)) {
    _entries[entry.name] = entry.entryValue;
  }*/
}

void entryUpdated(Entry entry) {
  //dev.log(
  //"onEntryUpdated called for entry: ${entry.name} value: ${entry.entryValue}");

  switch (entry.type) {
    case EntryType.boolean:
      dev.log("entryUpdated: ${entry.name} is now : ${entry.entryValue}");
      break;
    case EntryType.double:
      // TODO: Handle this case.
      break;
    case EntryType.string:
      // TODO: Handle this case.
      break;
    case EntryType.rawData:
      // TODO: Handle this case.
      break;
    case EntryType.booleanArray:
      // TODO: Handle this case.
      break;
    case EntryType.doubleArray:
      // TODO: Handle this case.
      break;
    case EntryType.stringArray:
      // TODO: Handle this case.
      break;
    case EntryType.rpc:
      // TODO: Handle this case.
      break;
  }
}

void updateSomething(Network_Tables networkTables) async {
  await Future.delayed(Duration(seconds: 7));

  //dev.log("first is: ${entries.values.first.name}");
  Entry entry = entries['/test/testname1']!;
  //dev.log("we got: ${entry.name} with an ID of ${entry.sequenceNumber}");

  entry.entryValue = "this is a new test";

  networkTables.sendEntryUpdate(entry);
}

void insertSomething(Network_Tables networkTables) async {
  await Future.delayed(Duration(seconds: 7));

  networkTables.sendEntryAssignment(
    Entry(
      "/test/doubleTest",
      EntryType.double,
      0,
      0,
      0,
      69.0,
    ),
  );

  networkTables.sendEntryAssignment(
    Entry(
      "/test/stringTest",
      EntryType.string,
      0,
      0,
      0,
      "This is a test",
    ),
  );

  networkTables.sendEntryAssignment(
    Entry(
      "/test/booleanTest_true",
      EntryType.boolean,
      0,
      0,
      0,
      1,
    ),
  );

  networkTables.sendEntryAssignment(
    Entry(
      "/test/booleanTest_false",
      EntryType.boolean,
      0,
      0,
      0,
      0,
    ),
  );
}

void main() {
  Network_Tables _networkTables =
      Network_Tables("127.0.0.1", 1735, onConnected: (nt) {
    dev.log("I am connected");
  }, onEntryUpdated: (Entry entry) {
    entryUpdated(entry);
  }, onEntryReceived: (Entry entry) async {
    entryReceived(entry);
  }, onServerHelloFinished: ((network_tables) {}));

  _networkTables.connectBot();

  //updateSomething(_networkTables);
  insertSomething(_networkTables);
}
