class ResidentProfile {
  const ResidentProfile({
    this.name = 'Budi Santoso',
    this.phone = '',
    this.address = '',
  });

  final String name;
  final String phone;
  final String address;

  ResidentProfile copyWith({String? name, String? phone, String? address}) {
    return ResidentProfile(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
    );
  }

  factory ResidentProfile.fromJson(Map<String, dynamic> json) {
    return ResidentProfile(
      name: _requiredString(json, 'name'),
      phone: _requiredString(json, 'phone'),
      address: _requiredString(json, 'address'),
    );
  }

  Map<String, Object?> toJson() => {
    'name': name,
    'phone': phone,
    'address': address,
  };
}

class NotificationPreferences {
  const NotificationPreferences({
    this.orderUpdates = true,
    this.messages = true,
    this.taskReminders = true,
    this.communityUpdates = true,
  });

  final bool orderUpdates;
  final bool messages;
  final bool taskReminders;
  final bool communityUpdates;

  NotificationPreferences copyWith({
    bool? orderUpdates,
    bool? messages,
    bool? taskReminders,
    bool? communityUpdates,
  }) {
    return NotificationPreferences(
      orderUpdates: orderUpdates ?? this.orderUpdates,
      messages: messages ?? this.messages,
      taskReminders: taskReminders ?? this.taskReminders,
      communityUpdates: communityUpdates ?? this.communityUpdates,
    );
  }

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    return NotificationPreferences(
      orderUpdates: _optionalBool(json, 'orderUpdates') ?? true,
      messages: _optionalBool(json, 'messages') ?? true,
      taskReminders: _optionalBool(json, 'taskReminders') ?? true,
      communityUpdates: _optionalBool(json, 'communityUpdates') ?? true,
    );
  }

  Map<String, Object?> toJson() => {
    'orderUpdates': orderUpdates,
    'messages': messages,
    'taskReminders': taskReminders,
    'communityUpdates': communityUpdates,
  };
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) return value;
  throw FormatException('$key must be a string.');
}

bool? _optionalBool(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is bool) return value;
  throw FormatException('$key must be a boolean.');
}
