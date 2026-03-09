import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';
import '../models/user_model.dart';
import '../models/room_model.dart';
import '../models/message_model.dart';
import 'package:uuid/uuid.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  late final SupabaseClient _client;
  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;
  SupabaseClient get client => _client;

  Future<void> initialize() async {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
    );
    _client = Supabase.instance.client;
  }

  // Аутентификация
  Future<UserModel?> signIn(String email, String password) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      
      if (response.user != null) {
        final userData = await _client
            .from('users')
            .select()
            .eq('id', response.user!.id)
            .single();
        
        _currentUser = UserModel.fromJson(userData);
        return _currentUser;
      }
      return null;
    } catch (e) {
      print('Ошибка входа: $e');
      throw Exception('Ошибка входа: $e');
    }
  }

  Future<UserModel?> signUp(String email, String password, String username) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
      );
      
      if (response.user != null) {
        final newUser = UserModel(
          id: response.user!.id,
          email: email,
          username: username,
          createdAt: DateTime.now(),
        );
        
        await _client.from('users').insert(newUser.toJson());
        _currentUser = newUser;
        return newUser;
      }
      return null;
    } catch (e) {
      throw Exception('Ошибка регистрации: $e');
    }
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
    _currentUser = null;
  }

  // Управление комнатами
  Future<RoomModel> createRoom(String name, {String? password}) async {
    if (_currentUser == null) throw Exception('Пользователь не авторизован');
    
    final jitsiRoomName = 'jitsiconference-${const Uuid().v4()}';
    
    final room = RoomModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      createdBy: _currentUser!.id,
      createdAt: DateTime.now(),
      password: password,
      jitsiRoomName: jitsiRoomName,
    );
    
    await _client.from('rooms').insert(room.toJson());
    return room;
  }

  Future<List<RoomModel>> getActiveRooms() async {
    final response = await _client
        .from('rooms')
        .select()
        .eq('is_active', true)
        .order('created_at', ascending: false);
    
    return (response as List)
        .map((json) => RoomModel.fromJson(json))
        .toList();
  }

  Future<void> joinRoom(String roomId) async {
    if (_currentUser == null) throw Exception('Пользователь не авторизован');
    
    await _client.from('room_participants').insert({
      'room_id': roomId,
      'user_id': _currentUser!.id,
      'joined_at': DateTime.now().toIso8601String(),
    });
  }

  // Чат
  Stream<List<MessageModel>> getMessagesStream(String roomId) {
    return _client
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('room_id', roomId)
        .order('created_at')
        .map((data) => data.map((json) => MessageModel.fromJson(json)).toList());
  }

  Future<void> sendMessage(String roomId, String content) async {
    if (_currentUser == null) throw Exception('Пользователь не авторизован');
    
    final message = MessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      roomId: roomId,
      senderId: _currentUser!.id,
      senderName: _currentUser!.username,
      content: content,
      createdAt: DateTime.now(),
      senderAvatar: _currentUser!.avatarUrl,
    );
    
    await _client.from('messages').insert(message.toJson());
  }
}