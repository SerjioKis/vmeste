import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/room_model.dart';
import '../services/supabase_service.dart';
import '../services/jitsi_service.dart';
import '../utils/theme.dart';
import '../widgets/chat_panel.dart';

class CallScreen extends StatefulWidget {
  final RoomModel room;

  const CallScreen({Key? key, required this.room}) : super(key: key);

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  final _supabase = SupabaseService();
  final _jitsi = JitsiService();
  bool _isInCall = false;
  bool _isChatVisible = true;
  bool _isAudioMuted = false;
  bool _isVideoMuted = false;

  @override
  void initState() {
    super.initState();
    // Принудительно включаем полноэкранный режим
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _joinMeeting();
  }

  Future<void> _joinMeeting() async {
    try {
      await _jitsi.joinMeeting(
        room: widget.room,
        displayName: _supabase.currentUser?.username ?? 'Участник',
        email: _supabase.currentUser?.email,
        avatarUrl: _supabase.currentUser?.avatarUrl,
        onConferenceJoined: () {
          setState(() => _isInCall = true);
        },
        onConferenceTerminated: (url, error) {
          _leaveCall();
        },
        onConferenceWillJoin: () {
          print('Подготовка к подключению...');
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка подключения: $e')),
      );
      Navigator.pop(context);
    }
  }

  Future<void> _leaveCall() async {
    await _jitsi.hangUp();
    // Восстанавливаем системный UI
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _toggleAudio() async {
    setState(() => _isAudioMuted = !_isAudioMuted);
    await _jitsi.setAudioMuted(_isAudioMuted);
  }

  Future<void> _toggleVideo() async {
    setState(() => _isVideoMuted = !_isVideoMuted);
    await _jitsi.setVideoMuted(_isVideoMuted);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      body: Row(
        children: [
          // Основная область с Jitsi (занимает всё пространство или часть с чатом)
          Expanded(
            child: Column(
              children: [
                // Верхняя панель с информацией
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.surfaceDark,
                        AppTheme.cardDark,
                      ],
                    ),
                    border: Border(
                      bottom: BorderSide(
                        color: AppTheme.primaryPurple.withOpacity(0.2),
                      ),
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => setState(() => _isChatVisible = !_isChatVisible),
                          icon: Icon(
                            _isChatVisible ? Icons.chat_bubble : Icons.chat_bubble_outline,
                            color: AppTheme.primaryGreen,
                          ),
                          tooltip: 'Чат',
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.room.name,
                                style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                'Jitsi Meet',
                                style: TextStyle(
                                  color: AppTheme.primaryGreen.withOpacity(0.8),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Кнопки управления Jitsi
                        _buildControlButton(
                          icon: _isAudioMuted ? Icons.mic_off : Icons.mic,
                          onPressed: _toggleAudio,
                          isActive: !_isAudioMuted,
                          color: AppTheme.primaryGreen,
                        ),
                        const SizedBox(width: 8),
                        _buildControlButton(
                          icon: _isVideoMuted ? Icons.videocam_off : Icons.videocam,
                          onPressed: _toggleVideo,
                          isActive: !_isVideoMuted,
                          color: AppTheme.primaryPurple,
                        ),
                        const SizedBox(width: 8),
                        _buildControlButton(
                          icon: Icons.call_end,
                          onPressed: _leaveCall,
                          isActive: false,
                          color: Colors.red,
                        ),
                      ],
                    ),
                  ),
                ),
                
                // Информация о подключении (пока Jitsi не загрузился)
                if (!_isInCall)
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.backgroundDark,
                            AppTheme.darkPurple.withOpacity(0.3),
                          ],
                        ),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                gradient: AppTheme.primaryGradient,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primaryGreen.withOpacity(0.4),
                                    blurRadius: 30,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: const CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation(Colors.white),
                                strokeWidth: 3,
                              ),
                            ),
                            const SizedBox(height: 24),
                            const Text(
                              'Подключение к Jitsi Meet...',
                              style: TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Комната: ${widget.room.jitsiRoomName}',
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                
                // Примечание: Jitsi SDK открывает нативное окно поверх Flutter
                // Здесь можно добавить дополнительный UI, который будет виден поверх или рядом
              ],
            ),
          ),
          
          // Боковая панель чата (только если видимо)
          if (_isChatVisible)
            ChatPanel(
              messagesStream: _supabase.getMessagesStream(widget.room.id),
              onSendMessage: (content) => _supabase.sendMessage(widget.room.id, content),
              currentUserId: _supabase.currentUser!.id,
            ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onPressed,
    required bool isActive,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive ? color.withOpacity(0.2) : Colors.red.withOpacity(0.2),
        border: Border.all(
          color: isActive ? color : Colors.red,
          width: 2,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: Container(
            padding: const EdgeInsets.all(10),
            child: Icon(
              icon,
              color: isActive ? color : Colors.red,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    // Восстанавливаем системный UI
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }
}