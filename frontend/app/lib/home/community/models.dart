class CommunitySummary {
  final int id;
  final String name;
  final String? description;
  final DateTime? createdAt;

  CommunitySummary({
    required this.id,
    required this.name,
    this.description,
    this.createdAt,
  });

  factory CommunitySummary.fromJson(Map<String, dynamic> json) {
    return CommunitySummary(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }
}

class CommunityMember {
  final int id;
  final String email;
  final String? displayName;
  final DateTime? joinedAt;

  CommunityMember({
    required this.id,
    required this.email,
    this.displayName,
    this.joinedAt,
  });

  factory CommunityMember.fromJson(Map<String, dynamic> json) {
    return CommunityMember(
      id: json['id'] as int,
      email: json['email'] as String,
      displayName: json['display_name'] as String?,
      joinedAt:
          json['joined_at'] != null ? DateTime.tryParse(json['joined_at']) : null,
    );
  }
}

class CommunityMessage {
  final int id;
  final String content;
  final String? userEmail;
  final String? userDisplayName;
  final DateTime? createdAt;

  CommunityMessage({
    required this.id,
    required this.content,
    this.userEmail,
    this.userDisplayName,
    this.createdAt,
  });

  factory CommunityMessage.fromJson(Map<String, dynamic> json) {
    return CommunityMessage(
      id: json['id'] as int,
      content: json['content'] as String,
      userEmail: json['user_email'] as String?,
      userDisplayName: json['user_display_name'] as String?,
      createdAt:
          json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
    );
  }
}


