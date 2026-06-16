// lib/core/enums.dart
// Enums centralizados da aplicação

enum UserRole {
  member,
  leader,
  admin;

  String get label {
    switch (this) {
      case UserRole.member:
        return 'Membro';
      case UserRole.leader:
        return 'Líder';
      case UserRole.admin:
        return 'Administrador';
    }
  }

  bool get canManageContent => this == UserRole.leader || this == UserRole.admin;
  bool get canManageMembers => this == UserRole.admin;
  bool get canManageWorshipSchedule => this == UserRole.admin;

  static UserRole fromString(String value) {
    switch (value.toLowerCase()) {
      case 'leader':
        return UserRole.leader;
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.member;
    }
  }
}

enum PostType {
  announcement,
  worship,
  devotional,
  general;

  String get label {
    switch (this) {
      case PostType.announcement:
        return 'Aviso';
      case PostType.worship:
        return 'Louvor';
      case PostType.devotional:
        return 'Devocional';
      case PostType.general:
        return 'Geral';
    }
  }

  static PostType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'announcement':
        return PostType.announcement;
      case 'worship':
        return PostType.worship;
      case 'devotional':
        return PostType.devotional;
      default:
        return PostType.general;
    }
  }
}

enum DayOfWeek {
  sunday,
  monday,
  tuesday,
  wednesday,
  thursday,
  friday,
  saturday;

  String get label {
    const labels = [
      'Domingo',
      'Segunda-feira',
      'Terça-feira',
      'Quarta-feira',
      'Quinta-feira',
      'Sexta-feira',
      'Sábado',
    ];
    return labels[index];
  }

  String get shortLabel {
    const labels = ['Dom', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb'];
    return labels[index];
  }

  static DayOfWeek fromIndex(int index) => DayOfWeek.values[index % 7];
  static DayOfWeek fromDateTime(DateTime dt) => DayOfWeek.fromIndex(dt.weekday % 7);
}

enum SocialPlatform {
  youtube,
  facebook,
  instagram;

  String get label {
    switch (this) {
      case SocialPlatform.youtube:
        return 'YouTube';
      case SocialPlatform.facebook:
        return 'Facebook';
      case SocialPlatform.instagram:
        return 'Instagram';
    }
  }
}

enum BibleTranslation {
  almeida,
  nvi;

  String get apiValue {
    switch (this) {
      case BibleTranslation.almeida:
        return 'almeida';
      case BibleTranslation.nvi:
        return 'nvi';
    }
  }

  String get label {
    switch (this) {
      case BibleTranslation.almeida:
        return 'Almeida Revista e Corrigida';
      case BibleTranslation.nvi:
        return 'Nova Versão Internacional';
    }
  }
}

enum AppThemeMode { light, dark, system }
