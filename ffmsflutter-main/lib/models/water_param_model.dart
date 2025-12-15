class WaterParameter {
  final int pondId;
  final int week;
  final int month;
  final double temperature;
  final double ph;
  final double doLevel;
  final double nitrate;

  WaterParameter({
    required this.pondId,
    required this.week,
    required this.month,
    required this.temperature,
    required this.ph,
    required this.doLevel,
    required this.nitrate,
  });

  // Add this
  factory WaterParameter.fromJson(Map<String, dynamic> json) {
    return WaterParameter(
      pondId: json['pond_id'] ?? 0,
      week: json['week'] ?? 0,
      month: json['month'] ?? 0,
      temperature: (json['temperature'] ?? 0).toDouble(),
      ph: (json['ph'] ?? 0).toDouble(),
      doLevel: (json['do_level'] ?? 0).toDouble(),
      nitrate: (json['nitrate'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'pond_id': pondId,
    'week': week,
    'month': month,
    'temperature': temperature,
    'ph': ph,
    'do_level': doLevel,
    'nitrate': nitrate,
  };
}
