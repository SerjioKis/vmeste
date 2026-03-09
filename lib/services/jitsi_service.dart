import 'package:jitsi_meet_flutter_sdk/jitsi_meet_flutter_sdk.dart';
// ИСПРАВЛЕНО: добавлен импорт MethodResponse
import 'package:jitsi_meet_flutter_sdk/src/method_response.dart';
import '../config/app_config.dart';
import '../models/room_model.dart';

class JitsiService {
  static final JitsiService _instance = JitsiService._internal();
  factory JitsiService() => _instance;
  JitsiService._internal();

  final JitsiMeet _jitsiMeet = JitsiMeet();
  bool _isInCall = false;

  bool get isInCall => _isInCall;

  Future<void> joinMeeting({
    required RoomModel room,
    required String displayName,
    String? email,
    String? avatarUrl,
    required Function onConferenceTerminated,
    required Function onConferenceJoined,
    required Function onConferenceWillJoin,
  }) async {
    var options = JitsiMeetConferenceOptions(
      serverURL: AppConfig.jitsiServerUrl,
      room: room.jitsiRoomName,
      configOverrides: {
        "startWithAudioMuted": false,
        "startWithVideoMuted": false,
        "subject": room.name,
        if (room.password != null) "password": room.password,
      },
      featureFlags: {
        "welcomepage.enabled": false,
        "prejoinpage.enabled": false,
        "ios.screensharing.enabled": true,
        "android.screensharing.enabled": true,
        "pip.enabled": true,
        "calendar.enabled": false,
        "call-integration.enabled": false,
        "close-captions.enabled": false,
        "chat.enabled": false,
        "invite.enabled": true,
        "live-streaming.enabled": false,
        "meeting-name.enabled": true,
        "raise-hand.enabled": true,
        "recording.enabled": false,
        "tile-view.enabled": true,
        "video-share.enabled": true,
        "lobby-mode.enabled": false,
        "notifications.enabled": true,
      },
      userInfo: JitsiMeetUserInfo(
        displayName: displayName,
        email: email,
        avatar: avatarUrl,
      ),
    );

    var listener = JitsiMeetEventListener(
      conferenceJoined: (url) {
        print("Conference joined: $url");
        _isInCall = true;
        onConferenceJoined();
      },
      conferenceTerminated: (url, error) {
        print("Conference terminated: $url, error: $error");
        _isInCall = false;
        onConferenceTerminated();
      },
      conferenceWillJoin: (url) {
        print("Conference will join: $url");
        onConferenceWillJoin();
      },
      participantJoined: (email, name, role, participantId) {
        print("Participant joined: $name, id: $participantId");
      },
      participantLeft: (participantId) {
        print("Participant left: $participantId");
      },
      audioMutedChanged: (isMuted) {
        print("Audio muted changed: $isMuted");
      },
      videoMutedChanged: (isMuted) {
        print("Video muted changed: $isMuted");
      },
    );

    await _jitsiMeet.join(options, listener);
  }

  Future<void> hangUp() async {
    await _jitsiMeet.hangUp();
    _isInCall = false;
  }

  Future<void> setAudioMuted(bool isMuted) async {
    await _jitsiMeet.setAudioMuted(isMuted);
  }

  Future<void> setVideoMuted(bool isMuted) async {
    await _jitsiMeet.setVideoMuted(isMuted);
  }

  Future<void> sendEndpointTextMessage(String message, {String? to}) async {
    await _jitsiMeet.sendEndpointTextMessage(message: message, to: to);
  }

  Future<void> toggleScreenShare(bool enabled) async {
    await _jitsiMeet.toggleScreenShare(enabled);
  }

  Future<void> openChat([String? to]) async {
    await _jitsiMeet.openChat(to);
  }

  Future<void> closeChat() async {
    await _jitsiMeet.closeChat();
  }

  Future<void> sendChatMessage(String message, {String? to}) async {
    await _jitsiMeet.sendChatMessage(message: message, to: to);
  }

  Future<MethodResponse> retrieveParticipantsInfo() async {
    return await _jitsiMeet.retrieveParticipantsInfo();
  }
}