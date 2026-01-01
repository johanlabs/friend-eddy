import 'package:flutter/material.dart';
import 'package:friend_eddy/screens/home_screen.dart';
import 'package:friend_eddy/services/notification_service.dart';
import 'package:timezone/data/latest.dart' as tz;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();
  await NotificationService().init();
  runApp(FriendEddyApp());
}

class FriendEddyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Friend Eddy',
      theme: ThemeData(
        primarySwatch: Colors.green,
        fontFamilyFallback: const [
          'Noto Color Emoji',
          'Segoe UI Emoji',
          'Apple Color Emoji',
          'EmojiOne Color',
          'Android Emoji'
        ],
        textTheme: ThemeData.light().textTheme.apply(
              bodyColor: Colors.grey[800],
              displayColor: Colors.grey[800],
            ),
      ),
      home: HomeScreen(),
    );
  }
}
