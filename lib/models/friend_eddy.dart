class FriendEddy {
  String name = 'Eddy';
  String mood = 'neutral';
  int xp = 0;
  int level = 1;
  int currentStreak = 0;
  int totalDaysClean = 0;
  int gems = 100;

  // Atributos começam zerados
  int intellectLevel = 0;
  int physicalLevel = 0;
  int spiritualLevel = 0;

  // Saúde e Bem-estar
  double sleepHours = 8.0;
  String userMoodEmoji = '😊';

  bool isVpnActive = false;
  DateTime? vpnActivationDate;

  int get daysProtected {
    if (!isVpnActive || vpnActivationDate == null) return 0;
    return DateTime.now().difference(vpnActivationDate!).inDays;
  }

  void activateVpn() {
    isVpnActive = true;
    vpnActivationDate = DateTime.now();
    mood = 'secure';
  }

  void deactivateVpn() {
    isVpnActive = false;
    vpnActivationDate = null;
    handleRelapse();
  }

  void recordDayVictory() {
    totalDaysClean++;
    currentStreak++;
    xp += 50;
    _updateLevel();
  }

  void handleRelapse() {
    currentStreak = 0;
    mood = 'worried';
    gems = (gems > 10) ? gems - 10 : 0;
  }

  void gainXP(int amount, {String? category}) {
    xp += amount;
    // Lógica simplificada de evolução de stats
    if (category == 'Mente') intellectLevel += 1;
    if (category == 'Físico') physicalLevel += 1;
    if (category == 'Espírito') spiritualLevel += 1;
    _updateLevel();
  }

  void _updateLevel() {
    level = (xp ~/ 100) + 1;
  }
}