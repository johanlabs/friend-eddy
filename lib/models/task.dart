class DailyTask {
  String category;
  String name;
  bool completed = false;
  bool evaluable = true;
  int xpReward = 10;

  DailyTask({required this.category, required this.name, this.evaluable = true});
}