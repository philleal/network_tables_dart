// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

//import 'package:flutter/material.dart';
//import 'package:flutter_test/flutter_test.dart';

//import 'package:scout_4219/main.dart';
import 'dart:math';

import 'package:network_tables/entry.dart';
import 'package:network_tables/network_tables.dart';
import 'package:test/test.dart';
import 'dart:developer' as dev;

void main() {
  //print("does this get called?");

  test('test fromBytesToDouble - valid', () async {
    var network_tables = Network_Tables("127.0.0.1", 1735, onConnected: (nt) {
      print("I am connected");
    }, onEntryUpdated: (Entry entry) {
      //dev.log(
      //    "onEntryUpdated called for entry: ${entry.name} value: ${entry.entryValue}");
    }, onEntryReceived: (Entry entry) {
      //dev.log(
      //"onEntryReceived called for entry: ${entry.name} value: ${entry.entryValue}");

      dev.log("----------->");
    });

    await network_tables.connectBot();

    //network_tables.fromBytesToDouble(b7, b6, b5, b4, b3, b2, b1, b0);
    //network_tables.fromBytesToInt16();

    //expect(string.split(','), equals(['foo', 'bar', 'baz']));
    //expect(string.trim(), equals('foo'));
    //fail("some reason");

    print("got here");
  });

  test('test readLEB - valid', () async {
    List<int> data = [16, 12, 64];
    var lebData = Network_Tables.readLEB(data, 1);

    expect(lebData[0], equals(12));
    expect(lebData[1], equals(1));
  });

  test('test processEntryAssignment - valid', () async {
    List<int> data = [
      16,
      12,
      84,
      101,
      115,
      116,
      32,
      69,
      110,
      116,
      114,
      121,
      32,
      49,
      2,
      1,
      4,
      0,
      69,
      1,
      24,
      116,
      104,
      105,
      115,
      32,
      105,
      115,
      32,
      115,
      111,
      109,
      101,
      32,
      115,
      116,
      114,
      105,
      110,
      103,
      32,
      100,
      97,
      116,
      97,
      0
    ];
    //var lebData = Network_Tables.readLEB(data, 1);
    var network_tables = Network_Tables("127.0.0.1", 1735);

    //await network_tables.processEntryAssignment(data);

    //print(network_tables.entries.length);
    //print(network_tables.entries[0]!.entryValue);
    print(network_tables.entries[260]!.entryValue);

    //expect(lebData[0], equals(12));
    //expect(lebData[1], equals(1));
  });

  test('test EntryAssignment - valid', () async {
    var network_tables = Network_Tables("127.0.0.1", 1735, onConnected: (nt) {
      dev.log("I am connected");

      nt.sendEntryAssignment(
        Entry(
          "Test_Entry_1",
          EntryType.double,
          0001,
          0001,
          0,
          69.0,
        ),
      );
    }, onEntryUpdated: (Entry entry) {
      //dev.log(
      //    "onEntryUpdated called for entry: ${entry.name} value: ${entry.entryValue}");
    }, onEntryReceived: (Entry entry) {
      //dev.log(
      //"onEntryReceived called for entry: ${entry.name} value: ${entry.entryValue}");

      dev.log("----------->");
    });

    await network_tables.connectBot();

    print("got here");
  });

  //
}
