import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/friend_eddy.dart';

class IAService {
  final String endpoint = 'https://v2.johan.chat/conversation/message';
  final String token = 'SEU_TOKEN_AQUI';

  Future<Map<String, dynamic>> sendTaskToAgent(String message, FriendEddy eddy, {int userId = 3, int agentId = 173}) async {
    final contextPrompt = "Você é o ${eddy.name}. Humor do Eddy: ${eddy.mood}. "
        "O usuário dormiu ${eddy.sleepHours}h e está se sentindo ${eddy.userMoodEmoji}. "
        "Stats: Mente ${eddy.intellectLevel}, Físico ${eddy.physicalLevel}, Espírito ${eddy.spiritualLevel}. "
        "O usuário está no nível ${eddy.level} com streak de ${eddy.currentStreak} dias. "
        "Responda de forma curta, motivadora e personalizada ao estado de saúde do usuário.";

    final payload = {
      'message': "$contextPrompt\nUsuário diz: $message",
      'data': {
        'userId': userId,
        'agentId': agentId.toString(),
        'mood': eddy.mood,
        'stats': {
          'intellect': eddy.intellectLevel,
          'physical': eddy.physicalLevel,
          'spiritual': eddy.spiritualLevel
        },
        'health': {
          'sleep': eddy.sleepHours,
          'userMood': eddy.userMoodEmoji
        }
      }
    };

    try {
      final res = await http.post(Uri.parse(endpoint),
          body: jsonEncode(payload),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
            'Accept': '*/*',
          });

      if (res.body.startsWith('{') || res.body.startsWith('[')) {
        return Map<String, dynamic>.from(jsonDecode(res.body));
      } else {
        return {'response': {'message': 'Eddy está confuso agora...', 'confirmTask': false}};
      }
    } catch (e) {
      return {'response': {'message': 'Erro de conexão com o Eddy.', 'confirmTask': false}};
    }
  }
}