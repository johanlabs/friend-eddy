import 'package:flutter/material.dart';
import 'package:friend_eddy/models/friend_eddy.dart';
import 'package:friend_eddy/models/task.dart';
import 'package:friend_eddy/models/note.dart';
import 'package:friend_eddy/screens/chat_screen.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static FriendEddy friendEddy = FriendEddy();
  int _selectedIndex = 0;
  
  // Lista de notas (Mock inicial para teste)
  List<JournalNote> notes = [];
  
  static List<DailyTask> tasks = [
    DailyTask(category: 'Mente', name: 'Estudar lógica 15 min'),
    DailyTask(category: 'Físico', name: 'Caminhar 15 min'),
    DailyTask(category: 'Espírito', name: 'Meditar 15 min'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showDailyCheckIn());
  }

  void _showDailyCheckIn() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _DailyCheckInModal(eddy: friendEddy, onSave: () => setState(() {})),
    );
  }

  bool get allTasksCompleted => tasks.every((t) => t.completed);
  double get xpProgress => (friendEddy.xp % 100) / 100;

  void _onTaskDone(DailyTask task) {
    setState(() {
      task.completed = true;
      friendEddy.gainXP(20, category: task.category);
      if (allTasksCompleted) friendEddy.currentStreak++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _buildPage(),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: Colors.grey[200]!, width: 2))),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          selectedItemColor: Colors.green,
          unselectedItemColor: Colors.grey[400],
          showSelectedLabels: false, showUnselectedLabels: false,
          type: BottomNavigationBarType.fixed, elevation: 0,
          items: [
            BottomNavigationBarItem(icon: Icon(Icons.home_filled, size: 30), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.bar_chart_rounded, size: 30), label: 'Stats'),
            BottomNavigationBarItem(icon: Icon(Icons.edit_note_rounded, size: 30), label: 'Notas'),
            BottomNavigationBarItem(icon: Icon(Icons.shield_rounded, size: 30), label: 'VPN'),
          ],
        ),
      ),
    );
  }

  Widget _buildPage() {
    if (_selectedIndex == 1) return _buildStatsPage();
    if (_selectedIndex == 2) return _buildNotesPage();
    if (_selectedIndex == 3) return _buildVPNPage();
    return _buildHomePage();
  }

  Widget _buildHomePage() {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: 70),
          _buildEddyAvatarWithProgress(),
          SizedBox(height: 20),
          _buildStreakInfo(),
          SizedBox(height: 30),
          ...tasks.map((t) => _buildDuoTask(t)).toList(),
          SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildEddyAvatarWithProgress() {
    return GestureDetector(
      // Foco no input ao clicar no avatar
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(initialMessage: '', eddy: friendEddy, focusInput: true))),
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(width: 170, height: 170, child: CircularProgressIndicator(value: 1.0, strokeWidth: 8, valueColor: AlwaysStoppedAnimation(Colors.grey[100]))),
            SizedBox(
              width: 170, height: 170,
              child: CircularProgressIndicator(
                value: xpProgress, strokeWidth: 8,
                backgroundColor: Colors.transparent, valueColor: AlwaysStoppedAnimation(Colors.green), strokeCap: StrokeCap.round,
              ),
            ),
            Container(width: 140, height: 140, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.green[50]), child: Center(child: Text('🦉', style: TextStyle(fontSize: 80)))),
            Positioned(bottom: 0, child: Container(padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4), decoration: BoxDecoration(color: Colors.brown[800], borderRadius: BorderRadius.circular(20)), child: Text('LVL ${friendEddy.level}', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12))))
          ],
        ),
      ),
    );
  }

  Widget _buildStreakInfo() {
    bool hasStreak = friendEddy.currentStreak > 0;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('${friendEddy.currentStreak}', style: TextStyle(fontSize: 64, fontWeight: FontWeight.w900, color: hasStreak ? Colors.orange : Colors.grey[300])),
            if (hasStreak) Padding(padding: EdgeInsets.only(left: 10), child: Icon(Icons.local_fire_department, color: Colors.orange, size: 48)),
          ],
        ),
        Text(hasStreak ? 'DIAS DE FOCO' : 'COMECE SUA JORNADA', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey[400], letterSpacing: 1.2)),
      ],
    );
  }

  // --- LÓGICA DE NOTAS CORRIGIDA ---

  Widget _buildNotesPage() {
    // 1. Agrupar notas
    Map<String, List<JournalNote>> groupedNotes = {};
    for (var note in notes) {
      String key;
      final now = DateTime.now();
      final diff = DateTime(now.year, now.month, now.day).difference(DateTime(note.createdAt.year, note.createdAt.month, note.createdAt.day)).inDays;
      
      if (diff == 0) key = 'Hoje';
      else if (diff == 1) key = 'Ontem';
      else key = 'Antigos';

      if (!groupedNotes.containsKey(key)) groupedNotes[key] = [];
      groupedNotes[key]!.add(note);
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 60),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Diário', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.grey[800])),
            IconButton(icon: Icon(Icons.add_circle, color: Colors.green, size: 40), onPressed: () => _showNoteModal())
          ]),
          SizedBox(height: 10),
          Expanded(
            child: notes.isEmpty 
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.edit_note, size: 80, color: Colors.grey[300]), Text('Seu diário está vazio.', style: TextStyle(color: Colors.grey))]))
              : ListView(
                  children: groupedNotes.entries.map((entry) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 15),
                          child: Text(entry.key.toUpperCase(), style: TextStyle(color: Colors.grey[500], fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1.0)),
                        ),
                        ...entry.value.map((note) => _buildNoteItem(note)).toList(),
                      ],
                    );
                  }).toList(),
                ),
          )
        ],
      ),
    );
  }

  Widget _buildNoteItem(JournalNote note) {
    return Dismissible(
      key: Key(note.id), // Key única
      direction: DismissDirection.endToStart,
      background: Container(
        margin: EdgeInsets.only(bottom: 15),
        decoration: BoxDecoration(color: Colors.red[100], borderRadius: BorderRadius.circular(15)),
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20),
        child: Icon(Icons.delete, color: Colors.red),
      ),
      onDismissed: (direction) {
        setState(() {
          notes.removeWhere((n) => n.id == note.id);
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Nota apagada"), duration: Duration(seconds: 1)));
      },
      child: GestureDetector(
        onTap: () => _showNoteModal(note: note), // Abre para editar
        child: Container(
          margin: EdgeInsets.only(bottom: 15),
          padding: EdgeInsets.all(16), 
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15), 
            border: Border.all(color: Colors.grey[200]!),
            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))]
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Text(note.emoji, style: TextStyle(fontSize: 24)),
                SizedBox(width: 10),
                Text(DateFormat('HH:mm').format(note.createdAt), style: TextStyle(color: Colors.grey[400], fontSize: 12, fontWeight: FontWeight.bold)),
                Spacer(),
                Icon(Icons.edit, size: 16, color: Colors.grey[300])
              ]),
              SizedBox(height: 8),
              Text(note.text, style: TextStyle(fontSize: 16, color: Colors.grey[800], height: 1.4)),
            ],
          ),
        ),
      ),
    );
  }

  // Modal Unificado: Criar e Editar com Seletor de Emoji
  void _showNoteModal({JournalNote? note}) {
    TextEditingController _textController = TextEditingController(text: note?.text ?? '');
    String _selectedEmoji = note?.emoji ?? friendEddy.userMoodEmoji; // Usa o do Eddy se for nova
    final List<String> _emojis = ['😔', '😐', '😊', '🤩', '🔥', '🧠', '💪'];

    showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder( // StatefulBuilder para atualizar o modal localmente
        builder: (context, setModalState) {
          return Container(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(note == null ? 'Nova Nota' : 'Editar Nota', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                IconButton(icon: Icon(Icons.close, color: Colors.grey), onPressed: () => Navigator.pop(context))
              ]),
              SizedBox(height: 15),
              // Seletor de Emoji Horizontal
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _emojis.map((e) => GestureDetector(
                    onTap: () => setModalState(() => _selectedEmoji = e),
                    child: Container(
                      margin: EdgeInsets.only(right: 12),
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _selectedEmoji == e ? Colors.green[50] : Colors.grey[100],
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _selectedEmoji == e ? Colors.green : Colors.transparent)
                      ),
                      child: Text(e, style: TextStyle(fontSize: 24)),
                    ),
                  )).toList(),
                ),
              ),
              SizedBox(height: 15),
              TextField(
                controller: _textController, autofocus: true, maxLines: 5,
                decoration: InputDecoration(hintText: 'Como está sua jornada?', filled: true, fillColor: Colors.grey[50], border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none)),
              ),
              SizedBox(height: 20),
              Row(
                children: [
                  if (note != null) ...[
                    IconButton(
                      icon: Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () {
                         setState(() => notes.removeWhere((n) => n.id == note.id));
                         Navigator.pop(context);
                      },
                    ),
                    SizedBox(width: 10),
                  ],
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green, minimumSize: Size(0, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      onPressed: () {
                        if (_textController.text.isNotEmpty) {
                          setState(() {
                            if (note == null) {
                              // Criar nova
                              notes.insert(0, JournalNote(id: DateTime.now().toString(), text: _textController.text, createdAt: DateTime.now(), emoji: _selectedEmoji));
                            } else {
                              // Editar existente (achando pelo ID e substituindo)
                              int index = notes.indexWhere((n) => n.id == note.id);
                              if (index != -1) {
                                notes[index] = JournalNote(id: note.id, text: _textController.text, createdAt: note.createdAt, emoji: _selectedEmoji);
                              }
                            }
                          });
                          Navigator.pop(context);
                        }
                      },
                      child: Text('SALVAR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900))
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
            ]),
          );
        }
      )
    );
  }

  // --- OUTROS WIDGETS ---

  Widget _buildStatsPage() {
    return Padding(
      padding: EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(height: 60),
        Text('Seus Atributos', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.grey[800])),
        Text('Complete tarefas para evoluir.', style: TextStyle(fontSize: 16, color: Colors.grey[500])),
        SizedBox(height: 40),
        _buildStatRow('Mente', friendEddy.intellectLevel, Colors.blue),
        _buildStatRow('Físico', friendEddy.physicalLevel, Colors.red),
        _buildStatRow('Espírito', friendEddy.spiritualLevel, Colors.purple),
      ]),
    );
  }

  Widget _buildStatRow(String label, int level, Color color) {
    double progress = (level % 10) / 10.0; 
    if (level > 0 && progress == 0) progress = 1.0; 

    return Padding(
      padding: EdgeInsets.only(bottom: 25), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          Text('Nível $level', style: TextStyle(fontWeight: FontWeight.w900, color: color)),
        ]),
        SizedBox(height: 10), 
        ClipRRect(
          borderRadius: BorderRadius.circular(10), 
          child: LinearProgressIndicator(value: progress, minHeight: 12, backgroundColor: color.withOpacity(0.1), color: color)
        ),
      ]),
    );
  }

  Widget _buildVPNPage() {
    bool active = friendEddy.isVpnActive;
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(active ? Icons.shield : Icons.shield_outlined, size: 100, color: active ? Colors.blue : Colors.grey),
          SizedBox(height: 20), Text('${friendEddy.daysProtected}', style: TextStyle(fontSize: 64, fontWeight: FontWeight.w900, color: Colors.blue[900])), Text('DIAS PROTEGIDO', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue[400])),
          SizedBox(height: 40), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: active ? Colors.red[100] : Colors.blue, minimumSize: Size(250, 60), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))), onPressed: () {
            if (!active) setState(() => friendEddy.activateVpn());
            else Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(initialMessage: 'Quero desativar o bloqueador.', eddy: friendEddy, isVpnRequest: true, onVpnDeactivated: () => setState(() => friendEddy.deactivateVpn()))));
          }, child: Text(active ? 'DESATIVAR' : 'ATIVAR BLOQUEADOR', style: TextStyle(color: active ? Colors.red : Colors.white, fontWeight: FontWeight.w900))),
        ]));
  }

  Widget _buildDuoTask(DailyTask task) {
    return Container(margin: EdgeInsets.symmetric(horizontal: 20, vertical: 8), padding: EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.grey[200]!, width: 2)),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(task.category.toUpperCase(), style: TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.w900)),
          Text(task.name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.grey[800])),
        ])),
        task.completed ? Icon(Icons.check_circle, color: Colors.green, size: 36) : _duoButton(task),
      ]));
  }

  Widget _duoButton(DailyTask task) {
    return ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 4, shadowColor: Colors.green[800]),
      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(initialMessage: 'Completei ${task.name}!', eddy: friendEddy, onTaskConfirmed: () => _onTaskDone(task)))),
      child: Text('COMEÇAR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)));
  }
}

class _DailyCheckInModal extends StatefulWidget {
  final FriendEddy eddy; final VoidCallback onSave;
  _DailyCheckInModal({required this.eddy, required this.onSave});
  @override
  __DailyCheckInModalState createState() => __DailyCheckInModalState();
}

class __DailyCheckInModalState extends State<_DailyCheckInModal> {
  double _sleep = 8.0; String _mood = '😊';
  @override
  Widget build(BuildContext context) {
    return Container(padding: EdgeInsets.all(24), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
        SizedBox(height: 20), Text('Como você está hoje?', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.grey[800])),
        SizedBox(height: 20), Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: ['😔', '😐', '😊', '🤩', '🔥'].map((m) => GestureDetector(onTap: () => setState(() => _mood = m), child: AnimatedContainer(duration: Duration(milliseconds: 200), padding: EdgeInsets.all(12), decoration: BoxDecoration(color: _mood == m ? Colors.green[50] : Colors.transparent, shape: BoxShape.circle, border: Border.all(color: _mood == m ? Colors.green : Colors.transparent, width: 2)), child: Text(m, style: TextStyle(fontSize: 30))))).toList()),
        SizedBox(height: 30), Slider(value: _sleep, min: 0, max: 12, divisions: 12, label: '${_sleep.toInt()}h', activeColor: Colors.green, onChanged: (v) => setState(() => _sleep = v)),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green, minimumSize: Size(double.infinity, 55), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))), onPressed: () { widget.eddy.userMoodEmoji = _mood; widget.eddy.sleepHours = _sleep; widget.onSave(); Navigator.pop(context); }, child: Text('SALVAR E CONTINUAR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900))),
        SizedBox(height: 20),
      ]),
    );
  }
}