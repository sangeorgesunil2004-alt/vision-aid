import 'dart:async';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

const String _agoraAppId = "53630601ea3649c09a6e44f2006f1006";
const String _agoraToken = "007eJxTYFB+/Vtve3rZqld2LW1snEKvDNT9Z9k9OPAyhDeB593yh9sUGEyNzYwNzAwMUxONzUwskw0sE81STUzSjAwMzNIMgUT7xeTMhkBGhvdz3jMwQiGIz8KQmJScwsAAADgPH4Y=";
const String _agoraChannel = "abcd";

void main() => runApp(const MaterialApp(home: Vedocall()));

class Vedocall extends StatefulWidget {
  const Vedocall({Key? key}) : super(key: key);

  @override
  State<Vedocall> createState() => _VedocallState();
}

class _VedocallState extends State<Vedocall> {
  int? _remoteUid;
  bool _localUserJoined = false;
  late RtcEngine _engine;

  @override
  void initState() {
    super.initState();
    initAgora();
  }

  Future<void> initAgora() async {
    // retrieve permissions
    await [Permission.microphone, Permission.camera].request();

    //create the engine
    _engine = createAgoraRtcEngine();
    await _engine.initialize(const RtcEngineContext(
      appId: _agoraAppId,
      channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
    ));

    _engine.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
          debugPrint("local user ${connection.localUid} joined");
          setState(() {
            _localUserJoined = true;
          });
        },
        onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
          debugPrint("remote user $remoteUid joined");
          setState(() {
            _remoteUid = remoteUid;
          });
        },
        onUserOffline: (RtcConnection connection, int remoteUid,
            UserOfflineReasonType reason) {
          debugPrint("remote user $remoteUid left channel");
          setState(() {
            _remoteUid = null;
          });
        },
        onTokenPrivilegeWillExpire: (RtcConnection connection, String token) {
          debugPrint(
              '[onTokenPrivilegeWillExpire] connection: ${connection.toJson()}, token: $token');
        },
      ),
    );

    await _engine.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
    await _engine.enableVideo();
    await _engine.startPreview();

    await _engine.joinChannel(
      token: _agoraToken,
      channelId: _agoraChannel,
      uid: 0,
      options: const ChannelMediaOptions(),
    );
  }

  @override
  void dispose() {
    super.dispose();

    _dispose();
  }

  Future<void> _dispose() async {
    await _engine.leaveChannel();
    await _engine.release();
  }

  // Create UI with local view and remote view
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agora Video Call'),
      ),
      body: Stack(
        children: [
          Center(
            child: _remoteVideo(),
          ),
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 100,
              height: 150,
              child: Center(
                child: _localUserJoined
                    ? AgoraVideoView(
                  controller: VideoViewController(
                    rtcEngine: _engine,
                    canvas: const VideoCanvas(uid: 0),
                  ),
                )
                    : const CircularProgressIndicator(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Display remote user's video
  Widget _remoteVideo() {
    if (_remoteUid != null) {
      return AgoraVideoView(
        controller: VideoViewController.remote(
          rtcEngine: _engine,
          canvas: VideoCanvas(uid: _remoteUid),
          connection: const RtcConnection(channelId: _agoraChannel),
        ),
      );
    } else {
      return const Text(
        'Please wait for remote user to join',
        textAlign: TextAlign.center,
      );
    }
  }
}



// import 'package:flutter/material.dart';
// import 'package:agora_rtc_engine/agora_rtc_engine.dart';
//
// const APP_ID = "0aa4761e4d4446769a39ec294790420d";
//
// void main() {
//   runApp(Vedocall());
// }
//
// class Vedocall extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       home: VideoCallScreen(),
//     );
//   }
// }
//
// class VideoCallScreen extends StatefulWidget {
//   @override
//   _VideoCallScreenState createState() => _VideoCallScreenState();
// }
//
// class _VideoCallScreenState extends State<VideoCallScreen> {
//   final _channelController = TextEditingController();
//
//   @override
//   void initState() {
//     super.initState();
//     // Initialize Agora SDK
//     AgoraRtcEngine.create(APP_ID);
//     AgoraRtcEngine.enableVideo();
//   }
//
//   @override
//   void dispose() {
//     // Leave the channel and dispose of the Agora SDK when not in use
//     AgoraRtcEngine.leaveChannel();
//     AgoraRtcEngine.destroy();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Agora Video Call'),
//       ),
//       body: Center(
//         child: Column(
//           children: <Widget>[
//             TextField(
//               controller: _channelController,
//               decoration: InputDecoration(labelText: 'abcd'),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 _joinChannel();
//               },
//               child: Text('Join Channel'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   void _joinChannel() {
//     AgoraRtcEngine.joinChannel(null, _channelController.text, null, 0);
//   }
// }