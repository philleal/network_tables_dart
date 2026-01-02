import 'dart:isolate';
import 'dart:developer' as dev;
import 'package:messagepack/messagepack.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class Nt41Timeisolate {
  SendPort sendPort;
  final ReceivePort receivePort = ReceivePort();
  WebSocketChannel? wscJSON;
  String robotIP = "";
  int robotPort = 0;

  final PROTOCOL_V4_1 = 'v4.1.networktables.first.wpi.edu';
  final PROTOCOL_V4_0 = 'networktables.first.wpi.edu';
  final RTT_PROTOCOL = 'rtt.networktables.first.wpi.edu';

  Nt41Timeisolate({
    required this.sendPort,
  }) {
    dev.log("Nt41TimerIsolate() called");
    sendPort.send(receivePort.sendPort);
  }

  void startTimer() async {
    while (true) {
      await Future.delayed(Duration(seconds: 5));
      //sendTime();

      if (robotIP.isNotEmpty && robotPort != 0) {
        dev.log("they are both filled");

        if (wscJSON == null) {
          final wsUrl = Uri.parse('ws://$robotIP:$robotPort/nt/client');
          wscJSON = WebSocketChannel.connect(
            wsUrl,
            protocols: [PROTOCOL_V4_1, PROTOCOL_V4_0],
          );

          await wscJSON!.ready;
        }
      }

      dev.log("sending the timer");

      Packer packer = Packer();
      packer.packListLength(4);
      packer.packInt(-1);
      packer.packInt(DateTime.now().microsecond);
      packer.packInt(4);
      packer.packString("{}");
      //wscJSON.sink.add(packer.takeBytes());
    }
  }

  void listenForMessages() async {
    dev.log("Nt41TimeIsolate::listenForMessage() called");

    await for (var message in receivePort) {
      if (message is SendPort) {
        sendPort = message;
      } else if (message is String) {
        robotIP = message;
      } else if (message is int) {
        robotPort = message;
      }
    }
  }
}
