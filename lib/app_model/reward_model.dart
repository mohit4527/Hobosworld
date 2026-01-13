class Reward {
  final String userId;
  final int totalReward;

  Reward({required this.userId, required this.totalReward});

  factory Reward.fromJson(Map<String, dynamic> json) {
    return Reward(
      userId: json['user_id'],
      totalReward: json['total_reward'],
    );
  }
}
