// lib/core/constants.dart
import 'package:flutter/material.dart';
import 'enums.dart';

// ─────────────────────────────────────────────────────────────────────────────
// PERFIS DE REDES SOCIAIS
// Para adicionar mais perfis, copie um bloco SocialProfile e altere os valores.
// O id deve ser único. Cada plataforma tem seus próprios campos obrigatórios.
// ─────────────────────────────────────────────────────────────────────────────
class SocialProfile {
  final String id;
  final SocialPlatform platform;
  final String displayName;
  // YouTube
  final String? channelId;
  final String? liveUrl;
  // Facebook
  final String? facebookPageId;
  // Instagram
  final String? instagramUsername;
  // URL genérica (usada para todas as plataformas)
  final String? profileUrl;

  const SocialProfile({
    required this.id,
    required this.platform,
    required this.displayName,
    this.channelId,
    this.liveUrl,
    this.facebookPageId,
    this.instagramUsername,
    this.profileUrl,
  });
}

class AppConstants {
  AppConstants._();

  // ── App ───────────────────────────────────────────────────────────────────
  static const String appName = 'Church App';
  static const String appVersion = '1.0.0';
  static const String packageName = 'com.church.app';

  // ── Chave Pix para doações ────────────────────────────────────────────────
  // Altere para a chave Pix real da sua igreja
  static const String pixKey = 'suaigreja@example.com.br';
  static const String pixReceiverName = 'Igreja Exemplo';
  static const String pixCity = 'Sua Cidade';
  static const String pixDescription = 'Doação para a Igreja';

  // ── API da Bíblia ─────────────────────────────────────────────────────────
  static const String bibleApiBaseUrl = 'https://bible-api.com';

  // ── Mapa ──────────────────────────────────────────────────────────────────
  static const double defaultMapLat = -23.5505;
  static const double defaultMapLng = -46.6333;
  static const double defaultMapZoom = 13.0;
  static const String osmTileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String nominatimSearchUrl =
      'https://nominatim.openstreetmap.org/search';

  // ── Segurança ─────────────────────────────────────────────────────────────
  static const int pbkdf2Iterations = 10000;
  static const int saltLength = 32;
  static const int sessionTokenLength = 64;
  static const int sessionDurationDays = 30;

  // ── Redes Sociais ─────────────────────────────────────────────────────────
  // Edite esta lista para adicionar ou remover perfis.
  // Siga o padrão dos exemplos abaixo.
  static const List<SocialProfile> socialProfiles = [
    // ── YOUTUBE ──
    SocialProfile(
      id: 'youtube_main',
      platform: SocialPlatform.youtube,
      displayName: 'Canal Oficial',
      channelId: 'UCxxxxxxxxxxxxxxxxxx', // Substitua pelo ID do canal
      liveUrl:
          'https://www.youtube.com/embed/live_stream?channel=UCxxxxxxxxxxxxxxxxxx',
      profileUrl: 'https://www.youtube.com/@SuaIgreja',
    ),
    // ── FACEBOOK ──
    SocialProfile(
      id: 'facebook_main',
      platform: SocialPlatform.facebook,
      displayName: 'Página Facebook',
      facebookPageId: 'suaigreja', // Substitua pelo nome/ID da página
      profileUrl: 'https://www.facebook.com/suaigreja',
    ),
    // ── INSTAGRAM ──
    SocialProfile(
      id: 'instagram_main',
      platform: SocialPlatform.instagram,
      displayName: 'Instagram Oficial',
      instagramUsername: 'suaigreja', // Substitua pelo @username
      profileUrl: 'https://www.instagram.com/suaigreja',
    ),
    // ── COMO ADICIONAR MAIS PERFIS ────────────────────────────────────────
    // Copie um dos blocos acima, mude o "id" para algo único e preencha
    // os campos correspondentes à plataforma desejada. Exemplo:
    //
    // SocialProfile(
    //   id: 'youtube_jovens',
    //   platform: SocialPlatform.youtube,
    //   displayName: 'Canal Ministério Jovens',
    //   channelId: 'UCyyyyyyyyyyyyyyyy',
    //   liveUrl: 'https://www.youtube.com/embed/live_stream?channel=UCyyyyyyyyyyyyyyyy',
    //   profileUrl: 'https://www.youtube.com/@SuaIgrejaJovens',
    // ),
  ];

  // ── Cultos padrão (usados ao criar o banco pela 1ª vez) ──────────────────
  static const List<Map<String, String>> defaultWorshipSchedules = [
    {'dayIndex': '0', 'time': '09:00', 'name': 'Culto Dominical Manhã'},
    {'dayIndex': '0', 'time': '19:00', 'name': 'Culto Dominical Noite'},
    {'dayIndex': '3', 'time': '19:30', 'name': 'Culto de Oração'},
  ];

  // ── Cores base ────────────────────────────────────────────────────────────
  static const Color primaryColor = Color(0xFF1A237E); // Azul escuro
  static const Color secondaryColor = Color(0xFFF5C518); // Dourado
  static const Color errorColor = Color(0xFFD32F2F);
  static const Color successColor = Color(0xFF388E3C);

  // ── Livros da Bíblia ──────────────────────────────────────────────────────
  static const List<BibleBook> bibleBooks = [
    // Antigo Testamento
    BibleBook(name: 'Gênesis', apiSlug: 'genesis', chapters: 50, testament: 'AT'),
    BibleBook(name: 'Êxodo', apiSlug: 'exodus', chapters: 40, testament: 'AT'),
    BibleBook(name: 'Levítico', apiSlug: 'leviticus', chapters: 27, testament: 'AT'),
    BibleBook(name: 'Números', apiSlug: 'numbers', chapters: 36, testament: 'AT'),
    BibleBook(name: 'Deuteronômio', apiSlug: 'deuteronomy', chapters: 34, testament: 'AT'),
    BibleBook(name: 'Josué', apiSlug: 'joshua', chapters: 24, testament: 'AT'),
    BibleBook(name: 'Juízes', apiSlug: 'judges', chapters: 21, testament: 'AT'),
    BibleBook(name: 'Rute', apiSlug: 'ruth', chapters: 4, testament: 'AT'),
    BibleBook(name: '1 Samuel', apiSlug: '1+samuel', chapters: 31, testament: 'AT'),
    BibleBook(name: '2 Samuel', apiSlug: '2+samuel', chapters: 24, testament: 'AT'),
    BibleBook(name: '1 Reis', apiSlug: '1+kings', chapters: 22, testament: 'AT'),
    BibleBook(name: '2 Reis', apiSlug: '2+kings', chapters: 25, testament: 'AT'),
    BibleBook(name: '1 Crônicas', apiSlug: '1+chronicles', chapters: 29, testament: 'AT'),
    BibleBook(name: '2 Crônicas', apiSlug: '2+chronicles', chapters: 36, testament: 'AT'),
    BibleBook(name: 'Esdras', apiSlug: 'ezra', chapters: 10, testament: 'AT'),
    BibleBook(name: 'Neemias', apiSlug: 'nehemiah', chapters: 13, testament: 'AT'),
    BibleBook(name: 'Ester', apiSlug: 'esther', chapters: 10, testament: 'AT'),
    BibleBook(name: 'Jó', apiSlug: 'job', chapters: 42, testament: 'AT'),
    BibleBook(name: 'Salmos', apiSlug: 'psalms', chapters: 150, testament: 'AT'),
    BibleBook(name: 'Provérbios', apiSlug: 'proverbs', chapters: 31, testament: 'AT'),
    BibleBook(name: 'Eclesiastes', apiSlug: 'ecclesiastes', chapters: 12, testament: 'AT'),
    BibleBook(name: 'Cânticos', apiSlug: 'song+of+solomon', chapters: 8, testament: 'AT'),
    BibleBook(name: 'Isaías', apiSlug: 'isaiah', chapters: 66, testament: 'AT'),
    BibleBook(name: 'Jeremias', apiSlug: 'jeremiah', chapters: 52, testament: 'AT'),
    BibleBook(name: 'Lamentações', apiSlug: 'lamentations', chapters: 5, testament: 'AT'),
    BibleBook(name: 'Ezequiel', apiSlug: 'ezekiel', chapters: 48, testament: 'AT'),
    BibleBook(name: 'Daniel', apiSlug: 'daniel', chapters: 12, testament: 'AT'),
    BibleBook(name: 'Oséias', apiSlug: 'hosea', chapters: 14, testament: 'AT'),
    BibleBook(name: 'Joel', apiSlug: 'joel', chapters: 3, testament: 'AT'),
    BibleBook(name: 'Amós', apiSlug: 'amos', chapters: 9, testament: 'AT'),
    BibleBook(name: 'Obadias', apiSlug: 'obadiah', chapters: 1, testament: 'AT'),
    BibleBook(name: 'Jonas', apiSlug: 'jonah', chapters: 4, testament: 'AT'),
    BibleBook(name: 'Miquéias', apiSlug: 'micah', chapters: 7, testament: 'AT'),
    BibleBook(name: 'Naum', apiSlug: 'nahum', chapters: 3, testament: 'AT'),
    BibleBook(name: 'Habacuque', apiSlug: 'habakkuk', chapters: 3, testament: 'AT'),
    BibleBook(name: 'Sofonias', apiSlug: 'zephaniah', chapters: 3, testament: 'AT'),
    BibleBook(name: 'Ageu', apiSlug: 'haggai', chapters: 2, testament: 'AT'),
    BibleBook(name: 'Zacarias', apiSlug: 'zechariah', chapters: 14, testament: 'AT'),
    BibleBook(name: 'Malaquias', apiSlug: 'malachi', chapters: 4, testament: 'AT'),
    // Novo Testamento
    BibleBook(name: 'Mateus', apiSlug: 'matthew', chapters: 28, testament: 'NT'),
    BibleBook(name: 'Marcos', apiSlug: 'mark', chapters: 16, testament: 'NT'),
    BibleBook(name: 'Lucas', apiSlug: 'luke', chapters: 24, testament: 'NT'),
    BibleBook(name: 'João', apiSlug: 'john', chapters: 21, testament: 'NT'),
    BibleBook(name: 'Atos', apiSlug: 'acts', chapters: 28, testament: 'NT'),
    BibleBook(name: 'Romanos', apiSlug: 'romans', chapters: 16, testament: 'NT'),
    BibleBook(name: '1 Coríntios', apiSlug: '1+corinthians', chapters: 16, testament: 'NT'),
    BibleBook(name: '2 Coríntios', apiSlug: '2+corinthians', chapters: 13, testament: 'NT'),
    BibleBook(name: 'Gálatas', apiSlug: 'galatians', chapters: 6, testament: 'NT'),
    BibleBook(name: 'Efésios', apiSlug: 'ephesians', chapters: 6, testament: 'NT'),
    BibleBook(name: 'Filipenses', apiSlug: 'philippians', chapters: 4, testament: 'NT'),
    BibleBook(name: 'Colossenses', apiSlug: 'colossians', chapters: 4, testament: 'NT'),
    BibleBook(name: '1 Tessalonicenses', apiSlug: '1+thessalonians', chapters: 5, testament: 'NT'),
    BibleBook(name: '2 Tessalonicenses', apiSlug: '2+thessalonians', chapters: 3, testament: 'NT'),
    BibleBook(name: '1 Timóteo', apiSlug: '1+timothy', chapters: 6, testament: 'NT'),
    BibleBook(name: '2 Timóteo', apiSlug: '2+timothy', chapters: 4, testament: 'NT'),
    BibleBook(name: 'Tito', apiSlug: 'titus', chapters: 3, testament: 'NT'),
    BibleBook(name: 'Filemom', apiSlug: 'philemon', chapters: 1, testament: 'NT'),
    BibleBook(name: 'Hebreus', apiSlug: 'hebrews', chapters: 13, testament: 'NT'),
    BibleBook(name: 'Tiago', apiSlug: 'james', chapters: 5, testament: 'NT'),
    BibleBook(name: '1 Pedro', apiSlug: '1+peter', chapters: 5, testament: 'NT'),
    BibleBook(name: '2 Pedro', apiSlug: '2+peter', chapters: 3, testament: 'NT'),
    BibleBook(name: '1 João', apiSlug: '1+john', chapters: 5, testament: 'NT'),
    BibleBook(name: '2 João', apiSlug: '2+john', chapters: 1, testament: 'NT'),
    BibleBook(name: '3 João', apiSlug: '3+john', chapters: 1, testament: 'NT'),
    BibleBook(name: 'Judas', apiSlug: 'jude', chapters: 1, testament: 'NT'),
    BibleBook(name: 'Apocalipse', apiSlug: 'revelation', chapters: 22, testament: 'NT'),
  ];
}

class BibleBook {
  final String name;
  final String apiSlug;
  final int chapters;
  final String testament;

  const BibleBook({
    required this.name,
    required this.apiSlug,
    required this.chapters,
    required this.testament,
  });
}
