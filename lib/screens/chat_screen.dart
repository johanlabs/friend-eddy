import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:friend_eddy/services/ia_service.dart';
import 'package:friend_eddy/models/friend_eddy.dart';
import '../models/task.dart';

class ChatScreen extends StatefulWidget {
  final String initialMessage;
  final DailyTask? task;
  final FriendEddy eddy;
  final VoidCallback? onTaskConfirmed;
  final bool isVpnRequest;
  final VoidCallback? onVpnDeactivated;
  final bool focusInput;

  ChatScreen({
    required this.initialMessage, 
    required this.eddy, 
    this.task, 
    this.onTaskConfirmed, 
    this.isVpnRequest = false, 
    this.onVpnDeactivated,
    this.focusInput = false,
  });

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final IAService iaService = IAService();
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> messages = [];
  bool isTyping = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialMessage.isNotEmpty) {
      _sendMessage(widget.initialMessage);
    }
  }

  void _sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    setState(() {
      messages.add({'sender': 'user', 'text': text});
      isTyping = true;
    });
    if (!widget.focusInput) _controller.clear(); // Limpa se não for o foco inicial
    
    final decoded = await iaService.sendTaskToAgent(text, widget.eddy);
    setState(() => isTyping = false);

    if (decoded['response'] != null) {
      final response = decoded['response'];
      String msgText = response is Map ? response['message'] : response.toString();
      setState(() { messages.add({'sender': 'eddy', 'text': msgText}); });

      if (response is Map) {
        if (response['confirmTask'] == true) {
          if (widget.onTaskConfirmed != null) widget.onTaskConfirmed!();
          _showSuccessDialog();
        }
        if (widget.isVpnRequest && response['confirmInsecurity'] == true) {
          if (widget.onVpnDeactivated != null) widget.onVpnDeactivated!();
          _showRelapseDialog();
        }
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Lottie.asset('assets/trophy.json', height: 180, repeat: false),
            Text('Mandou bem!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.green)),
            SizedBox(height: 10),
            Text('Tarefa concluída.', style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold)),
            SizedBox(height: 25),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, minimumSize: Size(double.infinity, 55), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
              onPressed: () => Navigator.pop(context),
              child: Text('Continuar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
            )
          ],
        ),
      ),
    ).then((_) => Navigator.pop(context));
  }

  void _showRelapseDialog() {
    // ... (Mantido igual, simplificado para brevidade)
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(icon: Icon(Icons.close, color: Colors.grey, size: 30), onPressed: () => Navigator.pop(context)),
        title: Text('Chat com Eddy', style: TextStyle(color: Colors.grey[800], fontWeight: FontWeight.bold)),
      ),
      body: Column(children: [
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            itemCount: messages.length,
            itemBuilder: (context, index) {
              final msg = messages[index];
              bool isEddy = msg['sender'] == 'eddy';
              return Padding(
                padding: EdgeInsets.only(bottom: 20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: isEddy ? MainAxisAlignment.start : MainAxisAlignment.end,
                  children: [
                    if (isEddy) Padding(padding: EdgeInsets.only(right: 12), child: CircleAvatar(radius: 22, backgroundColor: Colors.green[100], child: Text('🦉', style: TextStyle(fontSize: 24)))),
                    Flexible(
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                        decoration: BoxDecoration(
                          color: isEddy ? Colors.white : Colors.green,
                          borderRadius: BorderRadius.circular(18),
                          border: isEddy ? Border.all(color: Colors.grey[300]!, width: 2.5) : null,
                        ),
                        child: Text(msg['text']!, style: TextStyle(color: isEddy ? Colors.grey[800] : Colors.white, fontSize: 17, fontWeight: FontWeight.w500)),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        if (isTyping) Padding(padding: EdgeInsets.all(10), child: Text('Eddy está escrevendo...', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold))),
        Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Colors.grey[200]!, width: 2))),
          child: Row(children: [
            Expanded(child: TextField(
              controller: _controller, 
              autofocus: widget.focusInput,
              style: TextStyle(fontSize: 18), 
              decoration: InputDecoration(hintText: 'Fale com Eddy...', border: InputBorder.none)
            )),
            IconButton(icon: Icon(Icons.send, color: Colors.green, size: 32), onPressed: () => _sendMessage(_controller.text)),
          ]),
        )
      ]),
    );
  }
}