import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:math';

import 'dart:typed_data';

import 'package:network_tables/IsolateMessage.dart';
import 'package:network_tables/entry.dart';
import 'package:network_tables/leb.dart';
import 'dart:typed_data' as td;
import 'dart:async';
import 'dart:isolate';
import 'dart:developer' as dev;
import 'package:leb128/leb128.dart' as leb;

/*
await Isolate.spawn(
      entryPoint,
      receivePort.sendPort,
      onExit: receivedPortOnExit.sendPort,
    );
*/

enum EntryType {
  boolean,
  double,
  string,
  rawData,
  booleanArray,
  doubleArray,
  stringArray,
  rpc,
}

class Network_Tables {
  Network_Tables(
    this.address,
    port, {
    this.onConnected,
    this.onEntryReceived,
    this.onEntryUpdated,
    this.onError,
    this.onServerHelloFinished,
    this.onDisconnected,
  });

  String address;
  int port = 1735;
  //int port = 5810;

  Function(Network_Tables network_tables)? onConnected;
  Function(Entry entry)? onEntryReceived;
  Function(Entry entry)? onEntryUpdated;
  Function(String errorDescription)? onError;
  Function(Network_Tables network_tables)? onServerHelloFinished;
  Function()? onDisconnected;
  Map<String, Entry> entries = <String, Entry>{};
  Map<int, Entry> entries_id = <int, Entry>{};

  Socket? _socket;
  //late SendPort _sendPort;
  //late ReceivePort _receivePort;
  //late ReceivePort _isolateReceivePort;
  //late SendPort _isolateSendPort;
  //SendPort? _anotherSendPort;
  /*Function onEntryReceived(Entry entry) {
    throw UnimplementedError();
  }*/

  Future<void> connectBot() async {
    //ReceivePort receivePort = ReceivePort();

    /*_receivePort.listen((message) {
      //print("message------------: ${message}");
      entries = message;
    });*/

    //var receivedPortOnExit = ReceivePort();

    /*await Isolate.spawn<SendPort>(
      _connectBot,
      receivePort.sendPort,
      //onExit: receivedPortOnExit.sendPort,
      debugName: "Network Tables Isolate",
    );

    _sendPort = await receivePort.first;

    _receivePort = ReceivePort();

    _sendPort.send(_receivePort.sendPort);

    await for (var message in _receivePort) {
      if (message is IsolateMessage) {
        IsolateMessage m = message;
        //dev.log("-----> received a message ${m.entry}");
        onEntryReceived!(m.entry);
      }
    }*/

    _connectBot();
  }

  //Future<void> _connectBot(SendPort sendPort) async {
  Future<void> _connectBot() async {
    //Socket socket = await Socket.connect("10.42.19.2", 1735);
    Socket? socket;
    try {
      socket = await Socket.connect(address, port);
      _socket = socket;
    } catch (e) {
      print(e.toString());

      if (onError != null) {
        onError!(e.toString());
      }
    }

    if (socket == null) {
      return;
    }

    socket.handleError((dynamic error) {
      return false;
    });

    //_isolateReceivePort = ReceivePort();

    //_isolateSendPort = sendPort;
    //_isolateSendPort.send(_isolateReceivePort.sendPort);

    //listenForMessages();

    /*if (_anotherSendPort == null) {
      await Future.delayed(Duration(milliseconds: 500));
    }*/

    handleConnection(socket);

    //await Future.delayed(Duration(milliseconds: 500));

    var clientname = utf8.encode("client1");

    Uint8List lebInt = Leb128.encodeUnsigned(clientname.length);
    int counter = 0;

    var message = Uint8List(clientname.length + lebInt.length + 3);
    var bytedata = ByteData.view(message.buffer);
    bytedata.setUint8(0, 0x01); // hello
    bytedata.setUint8(1, 0x03); // version 3 of the protocol
    //bytedata.setUint8(1, 0x04); // version 4 of the protocol
    bytedata.setUint8(2, 0x00);

    if (lebInt.length == 1) {
      bytedata.setUint8(3, lebInt[0]);
      counter = 4;
    } else {
      bytedata.setUint8(3, lebInt[1]);
      bytedata.setUint8(4, lebInt[0]);
      counter = 5;
    }

    for (var c in clientname) {
      bytedata.setUint8(counter, c);
      counter++;
    }

    //Uint8List l = Leb128.encodeUnsigned(clientname.length);

    /*for (var c in clientname) {
      var a = Leb128.encodeUnsigned(c);
    }*/

    // this is working
    /*var message = Uint8List(7);
    var bytedata = ByteData.view(message.buffer);
    bytedata.setUint8(0, 0x01);
    bytedata.setUint8(1, 0x03);
    bytedata.setUint8(2, 0x00);

    bytedata.setUint8(3, 0x01);
    bytedata.setUint8(4, 0x00);
    bytedata.setUint8(5, 0x03);
    bytedata.setUint8(6, 0x02);*/

    // unknown 7
    //[1, 0, 3, 7, 99, 108, 105, 101, 110, 116, 49]

    // unknown 108
    //[1, 0, 3, 2, 7, 99, 108, 105, 101, 110, 116, 49]

    // worked?
    //[1, 0, 3, 2]

    socket.add(bytedata.buffer.asInt8List());

    //sendKeepAlive(socket);

    // Call the method to call when we are connected
    if (onConnected != null) {
      onConnected!(this);
    }

    /*while (true) {
      await Future.delayed(const Duration(seconds: 1));
      print("in the while loop");
    }*/

    //return socket;
  }

  /*Future<void> listenForMessages() async {
    await for (var m in _isolateReceivePort) {
      if (m is SendPort) {
        _anotherSendPort = m;
      }
    }
  }*/

  void handleConnection(Socket client) {
    print("handleConnection called");
    client.listen(
      // handle data from the client
      (Uint8List data) async {
        //print("ondata called");

        /*if (data.elementAt(0) != 17 &&
            data.elementAt(0) != 16 &&
            data.elementAt(0) != 0x02 &&
            data.elementAt(0) != 0x03 &&
            data.elementAt(0) != 0x04 &&
            data.elementAt(0) != 0x010 &&
            data.elementAt(0) != 0x011) {
          var asdff = utf8.decode(data.getRange(0, 6).toList());
        }*/

        //sendKeepAlive(client);

        //print("Network_tables::client::listen() - ${data.elementAt(0)}");

        //print("Network_tables::client::listen() - data.length: ${data.length}");

        int counter = 0;

        while (counter < data.length) {
          //while (counter < 3075) {
          counter = await processMessage(data, client, counter);
          //print("Network_tables::client::listen() - counter: ${counter}");
        }

        if (counter != data.length) {
          dev.log(
              "they do not match, ondata counter $counter data.length ${data.length}");
        } /*else {
          dev.log("they do match");
        }*/

        //client.flush();
      },

      // handle errors
      onError: (error) {
        print("Network_tables::handleConnection() - onError: ${error}");
        //client.close();
      },

      // handle the client closing the connection
      onDone: () {
        print('Network_tables::handleConnection() - onDone(): Client left');
        client.close();
        if (onDisconnected != null) {
          onDisconnected!();
        }
      },
    );
  }

  Future<int> processMessage(Uint8List data, Socket socket, int counter) async {
    //print(
    //"Network_Tables::processMessage() - it is: ${data.elementAt(counter)}");

    if (data.elementAt(counter) != 0x10 &&
        data.elementAt(counter) != 0x11 &&
        data.elementAt(counter) != 0x00) {
      print(
          "got one, it is ${data.elementAt(counter).toUnsigned(8)} counter is $counter length is ${data.length}");

      //List<int> asdf = Network_Tables.readLEB(data, counter);

      //dev.log("asdf: ${asdf[0]}, ${asdf[1]}");
    }

    int a = data.elementAt(counter);

    switch (data.elementAt(counter).toUnsigned(8)) {
      case 0x00:
        //dev.log(
        //"Network_Tables::processMessage() - Keep Alive, length of the message is ${data.length}, counter is $counter");
        counter++;
        break;
      case 0x02:
        print("Network_Tables::processMessage() - Protocol Unsupported");
        counter++;
        processProtocolUnsupported(data, socket);
        break;
      case 0x03:
        print("Network_Tables::processMessage() - Server Hello Complete");
        counter++;
        sendClientHelloComplete(socket);
        break;
      case 0x04:
        print("Network_Tables::processMessage() - Server Hello");
        counter = await processServerHello(data, socket);
        break;
      case 0x10:
        print("Network_Tables::processMessage() - Entry Assignment");
        counter++;
        counter = processEntryAssignment(data, counter);
        break;
      case 0x11:
        //print("Network_Tables::processMessage() - Entry Update");
        counter++;
        counter = await processEntryUpdate(data, counter);
        break;
      case 0x12:
        print("Network_Tables::processMessage() - Entry Flags Update");
        counter++;
        break;
      case 0x13:
        print("Network_Tables::processMessage() - Entry Delete");
        counter++;
        break;
      case 0x14:
        print("Network_Tables::processMessage() - Clear All Entries");
        counter++;
        break;
      case 0x20:
        print("Network_Tables::processMessage() - Execute RPC");
        counter++;
        break;
      case 0x21:
        print("Network_Tables::handleConnection() - RPC Response");
        counter++;
        break;
      case 0x69:
        print("Network_Tables::handleConnection() - Not sure what this is");
        counter++;
        break;
      default:
        print(
            "don't know what it is ${data.elementAt(counter)} so skipping it");
        //counter++;
        counter += data.length;
    }

    return counter;
  }

  Future<int> processServerHello(List<int> data, Socket socket) async {
    int counter = 1;
    Uint8List flags = Uint8List.fromList([data[counter]]);
    counter++;

    //final s = Uint8List(1)
    //..[1] = data[counter + 1]
    //..[0] = data[counter];

    //counter += 1;

    //int stringLength = s.buffer.asByteData().getUint8(0);

    List<int> values = Network_Tables.readLEB(data, counter);

    int stringLength = values[0];

    counter += values[1];

    // Get the name of the server
    var name =
        utf8.decode(data.getRange(counter, counter + stringLength).toList());

    counter += stringLength;

    /////////////////////

    // phil
    while (counter < data.length) {
      int temp = data[counter];
      if (data[counter] == 0x03) {
        // it is server hello complete
        dev.log("got the server hello complete");
        counter++;

        sendClientHelloComplete(socket);
      } else if (data[counter] == 0x10) {
        // it is a entry assignment
        counter++;
        counter = processEntryAssignment(data, counter);
      } else if (data[counter] == 0x00) {
        counter++;
      } else if (data[counter] == 0x20) {
        // it is an execute RPC call
        dev.log("processServerHello() - received a remote procedure call");
        counter++;

        dev.log(
            "got here, next values are ${data[counter]} ${data[counter + 1]} ${data[counter + 2]} ${data[counter + 3]}");

        dev.log("");

        /*
        // RPC Definition Entry ID
        counter += 2;

        // Unique ID
        counter += 2;

        // Parameter Value Length
        // philleal
        List<int> vals = Network_Tables.readLEB(data, counter);

        // the returned value
        int numberOfBytes = vals[0];

        // increment by the number of items used
        counter += vals[1];

        //int val = data[counter];

        dev.log(
            "got here, next values are ${data[counter]} ${data[counter + 1]} ${data[counter + 2]} ${data[counter + 3]}");

        dev.log("");
        */
      } else {
        print("don't know skipping, it is $temp");
        counter++;
      }

      //dev.log("counter is $counter data.length is ${data.length}");
    }

    dev.log("calling onServerHelloFinished");
    if (onServerHelloFinished != null) {
      onServerHelloFinished!(this);
    }

    return data.length;
  }

  Future<void> processProtocolUnsupported(List<int> data, Socket socket) async {
    //List<int> info = List<int>.from(data.getRange(2, data.length));
    //var name = utf8.decode(info);

    var list = Uint16List.fromList(data.getRange(1, 2).toList());

    print(
        "Network_Tables::processProtocolUnsupported() - protocol version supported is: ${list[0]}");
  }

  Future<void> sendClientHelloComplete(Socket socket) async {
    var message = Uint8List(1);
    var bytedata = ByteData.view(message.buffer);
    bytedata.setUint8(0, 0x05);

    socket.add(bytedata.buffer.asInt8List());
  }

  Future<int> processEntryUpdate(List<int> data, int counter) async {
    EntryType type = EntryType.boolean;

    dynamic value;

    // Get the entry ID
    final entryIdList = Uint8List(2)
      ..[1] = data[counter + 1]
      ..[0] = data[counter];

    int entryId = entryIdList.buffer.asByteData().getUint16(0);

    counter += 2;

    // Get the entry sequence number
    final entrySequenceNumberList = Uint8List(2)
      ..[1] = data[counter + 1]
      ..[0] = data[counter];

    int entrySequenceNumber =
        entrySequenceNumberList.buffer.asByteData().getUint16(0);

    counter += 2;

    // get the entry type

    int entryType = data[counter];
    counter++;

    switch (entryType) {
      case 0x00:
        //dev.log("processEntryUpdate() - it is a boolean");
        type = EntryType.boolean;
        break;
      case 0x01:
        //dev.log("processEntryUpdate() - it is a double");
        type = EntryType.double;
        break;
      case 0x02:
        dev.log("processEntryUpdate() - it is a string");
        type = EntryType.string;
        break;
      case 0x03:
        //dev.log("processEntryUpdate() - it is a raw data");
        type = EntryType.rawData;
        break;
      case 0x10:
        dev.log("processEntryUpdate() - it is a boolean array");
        type = EntryType.booleanArray;
        break;
      case 0x11:
        //dev.log("processEntryUpdate() - it is a double array");
        type = EntryType.doubleArray;
        break;
      case 0x12:
        dev.log("processEntryUpdate() - it is a string array");
        type = EntryType.stringArray;
        break;
      case 0x20:
        dev.log(
            "processEntryUpdate() - it is a remote procedure call definition");
        type = EntryType.rpc;
        break;
    }

    switch (type) {
      case EntryType.boolean:
        bool entityTypeBoolValue = (data[counter] == 0) ? false : true;
        //dev.log("bool value $entityTypeBoolValue");
        counter++;
        value = entityTypeBoolValue;
        break;
      case EntryType.double:
        //double entityTypeDoubleValue = Network_Tables.readDouble(data, counter);
        //counter += 8;

        //dev.log("double value $entityTypeDoubleValue");

        //value = entityTypeDoubleValue;

        var byteData = ByteData.sublistView(data as Uint8List, counter);
        double d = byteData.getFloat64(0, Endian.big);
        counter += 8;
        value = d;

        break;
      case EntryType.string:
        List<int> values = Network_Tables.readLEB(data, counter);

        int entityTypeStringLength = values[0];

        counter += values[1];

        var entityTypeStringValue = utf8.decode(
            data.getRange(counter, counter + entityTypeStringLength).toList());

        counter += entityTypeStringLength;

        value = entityTypeStringValue;

        break;
      case EntryType.rawData:

        /*List<int> d = Network_Tables.readLEB(data, counter);

        counter += d[1];
        int entityTypeRawDataLength = d[0];*/

        List<int> t = [data[counter], data[counter + 1]];
        int tt = Leb128.decodeUnsigned(Uint8List.fromList(t));

        int entityTypeRawDataLength = tt;

        // Let's skip over the raw data for now
        counter += entityTypeRawDataLength;

        value = "";

        break;
      case EntryType.booleanArray:
        break;
      case EntryType.doubleArray:
        int entityTypeDoubleArrayLength = data[counter].toUnsigned(8);
        counter++;

        List<double> doubleArrayValues = [];

        for (int i = 0; i < entityTypeDoubleArrayLength; i++) {
          var byteData = ByteData.sublistView(data as Uint8List, counter);
          double d = byteData.getFloat64(0, Endian.big);

          doubleArrayValues.add(d);

          //dev.log("value: $val");
          counter += 8;
        }

        value = doubleArrayValues;
        break;
      case EntryType.stringArray:
        int stringArrayLength = data[counter].toUnsigned(8);
        counter++;

        List<String> stringArrayValues = [];

        for (int i = 0; i < stringArrayLength; i++) {
          //int stringLength = Network_Tables.readLEBInt(data, counter);

          //List<int> asdf = Network_Tables.readLEB(data, counter);

          //counter += 1;

          List<int> values = Network_Tables.readLEB(data, counter);

          int stringLength = values[0];

          counter += values[1];

          var stringTemp = utf8
              .decode(data.getRange(counter, counter + stringLength).toList());

          //dev.log("value: $stringTemp");

          stringArrayValues.add(stringTemp);

          counter += stringLength;
        }

        value = stringArrayValues;
        break;
      case EntryType.rpc:
        break;
    }

    // end getting the entry type

    if (entries_id.containsKey(entryId) == true) {
      Entry entry = entries_id[entryId]!;

      entry.entryValue = value;

      entries[entry.name] = entry;
      entries_id[entry.id] = entry;

      //dev.log(
      //"Network_Tables::processEntryUpdate() - name: ${entry.name} value: ${entry.entryValue}");

      // Call the callback
      if (onEntryUpdated != null) {
        onEntryUpdated!(entry);
      }
    } else {
      dev.log("processEntryUpdate() - could not find the key ${entryId}");
    }

    return counter;
  }

  Future<List<dynamic>> processStringArray(List<int> data, int counter) async {
    int arrayElementSize = data[counter];
    counter++;

    for (var i = 0; i < arrayElementSize; i++) {
      var lebData = readLEBDouble(data, counter);
      var datasize = lebData[0];
      counter += lebData[1];

      Uint8List nameList =
          Uint8List.fromList(data.sublist(counter, counter + datasize));
      var name = utf8.decode(nameList);
      print(name);

      counter += name.length;
    }

    /*if (arrayElementSize == 16 && data[counter] == 0) {
      arrayElementSize = 0;
    }*/

    //1, 0, 16, 0, 28
    //1, 3, 0, 13, 77

    //print(
    //"${data[counter - 3]}, ${data[counter - 2]}, ${arrayElementSize}, ${data[counter]}, ${data[counter + 1]}");

    /*int nextValue = data[counter];
    int nextNextValue = data[counter + 1];
    int previousPreviousValue = data[counter - 3];
    int previousValue = data[counter - 2];
    counter++;*/

    return [arrayElementSize, counter];
  }

  Future<void> processEntryFlagsUpdate(List<int> data) async {
    int counter = 0;

    // Read the id
    int b0 = data[counter];
    int b1 = data[++counter];
    int id = fromBytesToInt16(b1, b0);
    counter++;

    // Read the flags
    int flags = data.elementAt(counter);
    counter++;

    entries[id]!.flags = flags;
  }

  int fromBytesToInt16(int b1, int b0) {
    final int8List = td.Int8List(2)
      ..[1] = b1
      ..[0] = b0;
    return int8List.buffer.asByteData().getInt16(0);
  }

  double fromBytesToDouble(
      int b7, int b6, int b5, int b4, int b3, int b2, int b1, int b0) {
    final int8List = td.Int8List(8)
      ..[7] = b7
      ..[6] = b6
      ..[5] = b5
      ..[4] = b4
      ..[3] = b3
      ..[2] = b2
      ..[1] = b1
      ..[0] = b0;
    return int8List.buffer.asByteData().getFloat64(0);
  }

  static List<int> readLEBDouble(List<int> data, int offset) {
    int datasize = 0;
    int counter = 0;
    bool keepGoing = true;

    //while (keepGoing) {
    /*if ((data[offset + counter] & 0x80) == 0) {
        List<int> temp = [data[offset + counter]];
        datasize = Leb128.decodeUnsigned(Uint8List.fromList(temp));
        counter++;
        return [datasize, counter];
      } else {
        keepGoing = false;
      }*/

    // read the first value

    List<int> temp = [data[offset + (counter + 1)], data[offset + counter]];
    datasize = Leb128.decodeUnsigned(Uint8List.fromList(temp));
    counter += 2;
    return [datasize, counter];
    //}

    //return [0, 0];
  }

  static int readLEBInt(List<int> data, int offset) {
    final entityTypeStringList = Uint8List(2)
      ..[1] = data[offset + 1]
      ..[0] = data[offset];

    return Leb128.decodeUnsigned(Uint8List.fromList(entityTypeStringList));
  }

  // in the return, the first number is the actual value,
  // second is the number of items used
  static List<int> readLEB(List<int> data, int offset) {
    int datasize = 0;
    int counter = 0;
    bool keepGoing = true;

    while (keepGoing) {
      if ((data[offset + counter] & 0x80) == 0) {
        List<int> temp = [data[offset + counter]];
        datasize = Leb128.decodeUnsigned(Uint8List.fromList(temp));
        counter++;
        return [datasize, counter];
      } else {
        keepGoing = false;
      }

      // read the first value

      /*List<int> temp = [data[offset + (counter + 1)], data[offset + counter]];
    datasize = Leb128.decodeUnsigned(Uint8List.fromList(temp));
    counter += 2;
    return [datasize, counter];*/
    }

    // return at least a minimum of 1 byte used
    return [0, 1];
  }

  Future<void> sendKeepAlive(Socket socket) async {
    var message = Uint8List(1);
    var bytedata = ByteData.view(message.buffer);
    bytedata.setUint8(0, 0x00);

    socket.add(bytedata.buffer.asInt8List());
  }

  /*static double readDouble(List<int> data, int offset) {
    final entityTypeDoubleList = Uint8List(8)
      ..[7] = data[offset + 7]
      ..[6] = data[offset + 6]
      ..[5] = data[offset + 5]
      ..[4] = data[offset + 4]
      ..[3] = data[offset + 3]
      ..[2] = data[offset + 2]
      ..[1] = data[offset + 1]
      ..[0] = data[offset];

    final byteData = ByteData.sublistView(entityTypeDoubleList);
    return byteData.getFloat32(0);
  }*/

  int processEntryAssignment(List<int> data, int counter) {
    EntryType type = EntryType.boolean;

    dynamic value;

    //final a = Uint8List(1)..[0] = data[counter];

    // Get the entry name
    List<int> values = Network_Tables.readLEB(data, counter);
    int stringLength = values[0];
    counter += values[1];

    //int stringLength = Leb128.decodeUnsigned(Uint8List.fromList(a));
    //counter++;

    var assignmentName1 =
        utf8.decode(data.getRange(counter, counter + stringLength).toList());

    //dev.log("Name: $assignmentName1");

    counter += stringLength;

    // end getting the name

    // get the entry type

    int entryType = data[counter];
    counter++;

    switch (entryType) {
      case 0x00:
        //dev.log("processEntryAssignment() - it is a boolean");
        type = EntryType.boolean;
        break;
      case 0x01:
        //dev.log("processEntryAssignment() - it is a double");
        type = EntryType.double;
        break;
      case 0x02:
        //dev.log("processEntryAssignment() - it is a string");
        type = EntryType.string;
        break;
      case 0x03:
        //dev.log("processEntryAssignment() - it is a raw data");
        type = EntryType.rawData;
        break;
      case 0x10:
        //dev.log("processEntryAssignment() - it is a boolean array");
        type = EntryType.booleanArray;
        break;
      case 0x11:
        //dev.log("processEntryAssignment() - it is a double array");
        type = EntryType.doubleArray;
        break;
      case 0x12:
        //dev.log("processEntryAssignment() - it is a string array");
        type = EntryType.stringArray;
        break;
      case 0x20:
        //dev.log(
        //"processEntryAssignment() - it is a remote procedure call definition");
        type = EntryType.rpc;
        break;
      default:
        dev.log("Network_Tables don't know what the entry type is: $entryType");
    }

    // end getting the entry type

    // Get the entry ID
    final entryIdList = Uint8List(2)
      ..[1] = data[counter + 1]
      ..[0] = data[counter];

    int entityId = entryIdList.buffer.asByteData().getUint16(0);

    counter += 2;

    // end getting the entry id

    // Get the entry sequence number
    final entrySequenceNumberList = Uint8List(2)
      ..[1] = data[counter + 1]
      ..[0] = data[counter];

    int entitySequenceNumber =
        entrySequenceNumberList.buffer.asByteData().getUint16(0);

    counter += 2;

    // end getting the sequence number

    // Get the entry flags
    final entryFlagsList = Uint8List(1)..[0] = data[counter];

    int entityFlags = entryFlagsList.buffer.asByteData().getUint8(0);

    counter += 1;

    // end getting the entry flags

    switch (type) {
      case EntryType.boolean:
        bool entityTypeBoolValue = (data[counter] == 0) ? false : true;
        //dev.log("bool value $entityTypeBoolValue");
        counter++;
        value = entityTypeBoolValue;
        break;
      case EntryType.double:
        var byteData = ByteData.sublistView(data as Uint8List, counter);
        double d = byteData.getFloat64(0, Endian.big);
        counter += 8;
        value = d;

        break;
      case EntryType.string:
        List<int> values = Network_Tables.readLEB(data, counter);

        int entityTypeStringLength = values[0];

        counter += values[1];

        var entityTypeStringValue = utf8.decode(
            data.getRange(counter, counter + entityTypeStringLength).toList());

        counter += entityTypeStringLength;

        value = entityTypeStringValue;

        break;
      case EntryType.rawData:
        List<int> t = [data[counter], data[counter + 1]];
        int tt = Leb128.decodeUnsigned(Uint8List.fromList(t));

        //List<int> d = Network_Tables.readLEB(data, counter);
        //counter += d[1];
        //int entityTypeRawDataLength = d[0];
        //value = "";

        int entityTypeRawDataLength = tt;

        //dev.log(
        //"after: ${data[counter + 1]} ${data[counter + 2]} ${data[counter + 3]}");

        // Let's skip over the raw data for now
        counter += entityTypeRawDataLength;

        break;
      case EntryType.booleanArray:
        break;
      case EntryType.doubleArray:
        int entityTypeDoubleArrayLength = data[counter].toUnsigned(8);
        counter++;

        List<double> doubleArrayValues = [];

        for (int i = 0; i < entityTypeDoubleArrayLength; i++) {
          var byteData = ByteData.sublistView(data as Uint8List, counter);
          double d = byteData.getFloat64(0, Endian.big);
          doubleArrayValues.add(d);
          counter += 8;
        }

        value = doubleArrayValues;
        break;
      case EntryType.stringArray:
        int stringArrayLength = data[counter].toUnsigned(8);
        counter++;

        List<String> stringArrayValues = [];

        for (int i = 0; i < stringArrayLength; i++) {
          //int stringLength = Network_Tables.readLEBInt(data, counter);

          //List<int> asdf = Network_Tables.readLEB(data, counter);

          //counter += 1;

          List<int> values = Network_Tables.readLEB(data, counter);

          int stringLength = values[0];

          counter += values[1];

          var stringTemp = utf8
              .decode(data.getRange(counter, counter + stringLength).toList());

          dev.log("value: $stringTemp");

          stringArrayValues.add(stringTemp);

          counter += stringLength;
        }

        value = stringArrayValues;
        break;
      case EntryType.rpc:
        break;
    }

    Entry entry = Entry(
      assignmentName1,
      type,
      entityId,
      entitySequenceNumber,
      entityFlags,
      value,
    );

    // Put it in the maps
    entries[assignmentName1] = entry;
    entries_id[entityId] = entry;

    if (onEntryReceived != null) {
      onEntryReceived!(entry);
    }

    return counter;
  }

  int processExecuteRPC(List<int> data, int counter) {
    return 0;
  }

  Future<void> sendEntryAssignment(Entry entry) async {
    if (_socket == null) {
      dev.log("network_tables::sendEntryAssignment() socket is null");
      return;
    }

    _sendEntryAssignment(_socket!, entry);
  }

  void _sendEntryAssignment(Socket socket, Entry entry) {
    Uint8List valueBytes = Uint8List(0);
    ByteData vBytes = ByteData(0);

    int counter = 0;

    int length = 0;

    var entryType = 0x00;
    // Account for the entry assignment byte
    length++;

    Uint8List entry_name_bytes = Leb128.encodeUnsigned(entry.name.length);

    length += entry_name_bytes.length;

    length += entry.name.length;

    length += 1; // Entry Type

    switch (entry.type) {
      case EntryType.boolean:
        entryType = 0x00;
        length++;
        break;
      case EntryType.double:
        entryType = 0x01;
        length += 8;
        break;
      case EntryType.string:
        entryType = 0x02;

        length +=
            Leb128.encodeUnsigned(entry.entryValue.toString().length).length;

        valueBytes = utf8.encode(entry.entryValue.toString());
        length += valueBytes.length;
        break;
      case EntryType.rawData:
        entryType = 0x03;
        break;
      case EntryType.booleanArray:
        entryType = 0x10;
        break;
      case EntryType.doubleArray:
        entryType = 0x11;
        break;
      case EntryType.stringArray:
        entryType = 0x12;
        break;
      case EntryType.rpc:
        entryType = 0x20;
        break;
    }

    length += 2; // Entry ID

    length += 2; // Entry Sequence Number

    length += 1; // Entry Flags

    var message = Uint8List(length);
    var bytedata = ByteData.view(message.buffer);

    ByteData bData = ByteData(length);

    // Mark that it is an entry assignment
    bytedata.setUint8(0, 0x10);
    counter++;

    // Add the LEB Length bytes
    for (var element in entry_name_bytes) {
      bytedata.setUint8(counter, element);
      counter++;
    }

    Uint8List nameBytes = utf8.encode(entry.name);

    for (var element in nameBytes) {
      bytedata.setUint8(counter, element);
      counter++;
    }

    // Entry Type
    bytedata.setInt8(counter, entryType);
    counter++;

    // EntryID
    bytedata.setUint8(counter, 0xFF);
    counter++;

    bytedata.setUint8(counter, 0xFF);
    counter++;

    // Sequence Number
    bytedata.setInt16(counter, entry.sequenceNumber, Endian.big);
    counter += 2;

    // Entry flags
    bytedata.setUint8(counter, entry.flags);
    counter++;

    // Value
    switch (entry.type) {
      case EntryType.boolean:
        bytedata.setInt8(counter, entry.entryValue);
        break;
      case EntryType.double:
        bytedata.setFloat64(counter, entry.entryValue, Endian.big);
        counter += 8;
        break;
      case EntryType.string:
        // Add in the leb data
        for (var element
            in Leb128.encodeUnsigned(entry.entryValue.toString().length)) {
          bytedata.setInt8(counter, element);
          counter++;
        }

        // Add the bytes for the string
        for (var element in utf8.encode(entry.entryValue.toString())) {
          bytedata.setUint8(counter, element);
          counter++;
        }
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

    // send the data
    socket.add(bytedata.buffer.asInt8List());

    dev.log("_sendEntryAssignment finished");
  }

  Uint8List int16bytes(int value) =>
      Uint8List(2)..buffer.asInt16List()[0] = value;

  Future<void> sendEntryUpdate(Entry entry) async {
    if (_socket == null) {
      dev.log("network_tables::sendEntryUpdate() socket is null");
      return;
    }

    _sendEntryUpdate(_socket!, entry);
  }

  void _sendEntryUpdate(Socket socket, Entry entry) {
    Uint8List valueBytes = Uint8List(0);
    ByteData vBytes = ByteData(0);

    int counter = 0;

    int length = 0;

    var entryType = 0x00;
    // Account for the entry assignment byte
    length++;

    // Entry ID
    length += 2;

    // Entry Sequence Number
    length += 2;

    // Entry Type
    length += 1;

    // Entry Value
    switch (entry.type) {
      case EntryType.boolean:
        entryType = 0x00;
        length++;
        break;
      case EntryType.double:
        entryType = 0x01;
        length += 8;
        break;
      case EntryType.string:
        entryType = 0x02;

        length +=
            Leb128.encodeUnsigned(entry.entryValue.toString().length).length;

        valueBytes = utf8.encode(entry.entryValue.toString());
        length += valueBytes.length;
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

    // begin putting in values

    var message = Uint8List(length);
    var bytedata = ByteData.view(message.buffer);

    // Mark that it is an entry assignment
    bytedata.setUint8(0, 0x11);
    counter++;

    // EntryID
    bytedata.setInt16(counter, entry.id);
    counter += 2;

    // Sequence Number
    // First let's increment the sequence number
    entry.sequenceNumber++;
    bytedata.setInt16(counter, entry.sequenceNumber, Endian.big);
    counter += 2;

    // Entry Type
    bytedata.setInt8(counter, entryType);
    counter++;

    // Entry Value
    switch (entry.type) {
      case EntryType.boolean:
        bytedata.setInt8(counter, entry.entryValue);
        counter++;
        break;
      case EntryType.double:
        bytedata.setFloat64(counter, entry.entryValue, Endian.big);
        counter += 8;
        break;
      case EntryType.string:
        // Add in the leb data
        for (var element
            in Leb128.encodeUnsigned(entry.entryValue.toString().length)) {
          bytedata.setInt8(counter, element);
          counter++;
        }

        // Add the bytes for the string
        for (var element in utf8.encode(entry.entryValue.toString())) {
          bytedata.setUint8(counter, element);
          counter++;
        }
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

    // send the data
    socket.add(bytedata.buffer.asInt8List());

    dev.log("_sendEntryAssignment finished");
  }
}
