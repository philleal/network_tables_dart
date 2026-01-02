import 'package:network_tables/constants.dart';
import 'package:network_tables/nt41TimeIsolate.dart';
import 'package:network_tables/nt41_announce_params.dart';
import 'package:network_tables/nt41_json.dart';
import 'package:network_tables/subscription.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as status;
import 'package:messagepack/messagepack.dart';
import 'dart:developer' as dev;
import 'dart:convert';
import 'dart:isolate';

import 'dart:typed_data';

//late WebSocketChannel wscJSON;

class Network_Tables41 {
  String address = "";
  int port = 0;
  int _autosId = 0;
  int batteryVoltageId = 0;
  int alliancePathId = 0;
  int fmsAttachedId = 0;
  int dsAttachedId = 0;
  String clientId = "";
  int _serverTime = 0;
  List<String> subscriptions = [];
  Map<String, String> publications = {};
  Map<String, int> publicationsMap = {};
  //Map<String, int> subscriptionsMap = {};
  Map<String, Subscription> subscriptionsMapNew = {};

  //late ReceivePort _downloadIsolateReceivePort;
  //late SendPort _downloadIsolateSendPort;

  final PROTOCOL_V4_1 = 'v4.1.networktables.first.wpi.edu';
  final PROTOCOL_V4_0 = 'networktables.first.wpi.edu';
  final RTT_PROTOCOL = 'rtt.networktables.first.wpi.edu';

  Function()? onConnected;
  Function()? onDisconnected;
  Function(String, dynamic)? onValueReceived;
  Function(String errorDescription)? onError;

  late WebSocketChannel wscJSON;
  //late WebSocketChannel wscNTT;

  Network_Tables41(
    this.address,
    this.port,
    this.clientId,
    this.subscriptions,
    this.publications, {
    this.onConnected,
    this.onError,
    this.onDisconnected,
    this.onValueReceived,
  }) {
    // Setup the map to be used to subscribe
    for (String subscription in subscriptions) {
      //subscriptionsMap[subscription] = 0;
      subscriptionsMapNew[subscription] =
          Subscription(0, "", SubscriptionType.unknown);
    }
  }

// Connect to the Network Tables server
  void connect() async {
    try {
      final wsUrl = Uri.parse('ws://$address:$port/nt/$clientId');
      wscJSON = WebSocketChannel.connect(
        wsUrl,
        protocols: [PROTOCOL_V4_1, PROTOCOL_V4_0],
      );

      await wscJSON.ready;

      // Subscribe to all of the requested subscriptions
      int i = 0;
      //for (MapEntry<String, int> subscription in subscriptionsMap.entries) {
      for (MapEntry<String, Subscription> subscription
          in subscriptionsMapNew.entries) {
        String json = """
          [{
            "method":"subscribe",
            "params":
            {
              "topics":["${subscription.key}"],
              "subuid":$i,
              "options":{"all":true}
            }
          }]
          """;

        dev.log("sending: ${json}");

        i++;

        wscJSON.sink.add(json);
      }

      // Go through and setup the publications
      i = 0;
      for (MapEntry<String, String> publication in publications.entries) {
        String json = """
          [{
            "method":"publish",
            "params":
            {
              "name":"${publication.key}",
              "pubuid":$i,
              "type":"${publication.value}",
              "properties":{}
            }
          }]
          """;

        publicationsMap[publication.key] = i;

        i++;

        wscJSON.sink.add(json);
      }

      // Listen for text(JSON) messages
      wscJSON.stream.listen((message) {
        //dev.log("nt4.1 onData called, it is: $message");

        if (message is String) {
          // The message is a string so use JSON
          dev.log("nt4.1 onData called, it is: $message");
          List<dynamic> messages = jsonDecode(message);
          NT41_JSON nt = NT41_JSON.fromMap(messages[0]);

          switch (nt.method) {
            case "announce":
              // Convert from JSON to params
              var nt41announceParams = Nt41AnnounceParams.fromMap(nt.params);

              // Set the value in the map
              //subscriptionsMap[nt41announceParams.name] = nt41announceParams.id;

              subscriptionsMapNew[nt41announceParams.name] = Subscription(
                nt41announceParams.id,
                nt41announceParams.name,
                parseType(nt41announceParams.type),
              );
              break;
          }
        } else {
          // the message is binary so use unpacker
          var u = Unpacker.fromList(message);
          List<Object?> list = u.unpackList();
          //dev.log("nt4.1 ntt onData called, unpacker it is: $list");

          // Is it a time sync?
          if (list[0] == -1) {
            // sync time
            _serverTime = list[1] as int;
          } else {
            ////////////////
            for (MapEntry<String, Subscription> subscription
                in subscriptionsMapNew.entries) {
              if (subscription.value.id == list[0]) {
                // Is it a binary/raw datatype?
                if (list[2] == 5) {
                  // Is it a pose2d?
                  if (subscription.value.type == SubscriptionType.pose2d) {
                    //dev.log("got ${subscription.key}");
                    /*if (subscription.key ==
                      "/AdvantageKit/RealOutputs/PhotonVisionEstimator/Robot") {
                    dev.log("we got it");
                  }*/

                    if (onValueReceived != null) {
                      onValueReceived!(
                        subscription.key,
                        parsePose2d(list[3] as List<int>),
                      );
                    }
                  }
                } else {
                  if (onValueReceived != null) {
                    //dev.log("list[0] is ${list[0]} value: ${subscription.value}");
                    onValueReceived!(
                      subscription.key,
                      list[3],
                    );
                  }
                }
              }
            }
            ////////////////

            // It is not a time sync so lets process it
            // Go through each of the subscriptions to find out which one this is
            /*for (MapEntry<String, int> subscription in subscriptionsMap.entries) {
            if (subscription.value == list[0]) {
              if (list[2] == 5) {
                // Get X
                List<int> temp = (list[3] as List<int>).take(8).toList();
                Uint8List byteList = Uint8List.fromList(temp);
                ByteData byteData = ByteData.view(byteList.buffer);
                double x = byteData.getFloat64(0, Endian.little);

                // Now get Y
                temp = (list[3] as List<int>).toList().sublist(8, 16);
                byteList = Uint8List.fromList(temp);
                byteData = ByteData.view(byteList.buffer);
                double y = byteData.getFloat64(0, Endian.little);

                // Now get Rotation
                temp = (list[3] as List<int>).toList().sublist(16, 24);
                byteList = Uint8List.fromList(temp);
                byteData = ByteData.view(byteList.buffer);
                double rotation = byteData.getFloat64(0, Endian.little);

                if (onValueReceived != null) {
                  //dev.log("list[0] is ${list[0]} value: ${subscription.value}");
                  onValueReceived!(
                    subscription.key,
                    [x, y, rotation],
                  );
                }
              } else {
                if (onValueReceived != null) {
                  //dev.log("list[0] is ${list[0]} value: ${subscription.value}");
                  onValueReceived!(
                    subscription.key,
                    list[3],
                  );
                }
              }
            }
          }*/
          }
        }
      }, onError: (error) {
        if (onError != null) {
          onError!(error);
        }
      }, onDone: () {
        if (onDisconnected != null) {
          onDisconnected!();
        }
      }, cancelOnError: true);

      /////////////

      /*wscNTT = WebSocketChannel.connect(
      wsUrl,
      protocols: [RTT_PROTOCOL],
    );

    await wscNTT.ready;

    wscNTT.stream.listen((message) {
      dev.log("we got one ${message}");
    });*/

      /////////////

      // Mark that we are connected
      if (onConnected != false) {
        onConnected!();
      }

      /*ReceivePort receivePort = ReceivePort();

    // Start the new isolate for the time
    Isolate timeIsolate = await Isolate.spawn<SendPort>(
      createIsolate,
      receivePort.sendPort,
      debugName: "Timer Isolate",
    );

    _downloadIsolateSendPort = await receivePort.first;
    _downloadIsolateReceivePort = ReceivePort();
    _downloadIsolateSendPort.send(
      _downloadIsolateReceivePort.sendPort,
    );

    _downloadIsolateSendPort.send(this.address);
    _downloadIsolateSendPort.send(this.port);*/

      startClockTimer();
    } catch (e) {
      // Make sure both are not null
      if (onError != null && e != null) {
        // client wants to handle error so send it
        onError!(e!.toString());
      } else if (onError == null && e != null) {
        // onError was not defined, but log it out anyway
        dev.log(e!.toString());
      }
    }
  }

  void startClockTimer() async {
    while (true) {
      await Future.delayed(Duration(seconds: 2));
      sendTime();
    }
  }

  void sendTime() {
    //dev.log("sendTime() called");

    ///////////
    Packer packer = Packer();
    packer.packListLength(4);
    packer.packInt(-1);
    packer.packInt(DateTime.now().microsecond);
    packer.packInt(4);
    packer.packString("{}");

    wscJSON.sink.add(packer.takeBytes());
    ///////////
  }

  void setProperty(String property, dynamic value) async {
    await wscJSON.ready;

    Packer packer = Packer();
    packer.packListLength(4);
    packer.packInt(publicationsMap[property]);
    packer.packInt(this._serverTime);

    if (value is String) {
      packer.packInt(4);
      packer.packString(value!);
    } else if (value is double) {
      packer.packInt(1);
      packer.packDouble(value!);
    } else if (value is int) {
      packer.packInt(2);
      packer.packInt(value!);
    } else if (value is bool) {
      packer.packInt(0);
      packer.packBool(value!);
    }

    wscJSON.sink.add(packer.takeBytes());
  }

  SubscriptionType parseType(String typeString) {
    switch (typeString) {
      case "int":
        return SubscriptionType.int;
      case "struct:Pose2d":
        return SubscriptionType.pose2d;
      case "struct:Pose3d":
        return SubscriptionType.pose3d;
      case "string[]":
        return SubscriptionType.stringArray;
      case "boolean":
        return SubscriptionType.boolean;
      case "double":
        return SubscriptionType.double;
    }

    return SubscriptionType.unknown;
  }

  List<double> parsePose2d(List<int> data) {
    // Get X
    List<int> temp = data.take(8).toList();
    Uint8List byteList = Uint8List.fromList(temp);
    ByteData byteData = ByteData.view(byteList.buffer);
    double x = byteData.getFloat64(0, Endian.little);

    // Now get Y
    temp = data.sublist(8, 16);
    byteList = Uint8List.fromList(temp);
    byteData = ByteData.view(byteList.buffer);
    double y = byteData.getFloat64(0, Endian.little);

    // Now get Rotation
    temp = data.sublist(16, 24);
    byteList = Uint8List.fromList(temp);
    byteData = ByteData.view(byteList.buffer);
    double rotation = byteData.getFloat64(0, Endian.little);

    return [x, y, rotation];
  }
}

/*void createIsolate(SendPort sendPort) async {
  /*while (true) {
    await Future.delayed(Duration(seconds: 5));
    //sendTime();
  }*/

  Nt41Timeisolate nt41timeisolate = Nt41Timeisolate(
    sendPort: sendPort,
  );

  nt41timeisolate.listenForMessages();
  nt41timeisolate.startTimer();
}*/
