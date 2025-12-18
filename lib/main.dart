import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const KidQuizApp());
}

const profileColors = <Color>[
  Color(0xFF6F5BFF),
  Color(0xFFFF6F91),
  Color(0xFFFFB64D),
  Color(0xFF2EC4B6),
  Color(0xFF48B0F7),
];

const profileAvatars = <String>[
  'assets/images/avatar1.png',
  'assets/images/avatar2.png',
  'assets/images/avatar3.png',
  'assets/images/avatar4.png',
  'assets/images/avatar5.png',
];

const appBackgroundGradient = LinearGradient(
  colors: [Color(0xFF6BC4FF), Color(0xFFD7EFFF)],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);

class KidQuizApp extends StatelessWidget {
  const KidQuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cerdas Cermat Kids',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF6F5BFF),
        brightness: Brightness.light,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: Colors.transparent,
        cardTheme: CardThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          color: Colors.white.withValues(alpha: 0.9),
        ),
      ),
      home: const WelcomePage(categories: demoCategories),
    );
  }
}

class PlayerProfile {
  const PlayerProfile({
    required this.name,
    required this.color,
    required this.avatarAsset,
  });

  final String name;
  final Color color;
  final String avatarAsset;
}

class GameStats {
  const GameStats({
    required this.gamesPlayed,
    required this.bestScore,
    required this.totalAnswered,
  });

  final int gamesPlayed;
  final int bestScore;
  final int totalAnswered;

  GameStats copyWith({int? gamesPlayed, int? bestScore, int? totalAnswered}) {
    return GameStats(
      gamesPlayed: gamesPlayed ?? this.gamesPlayed,
      bestScore: bestScore ?? this.bestScore,
      totalAnswered: totalAnswered ?? this.totalAnswered,
    );
  }

  static const initial = GameStats(
    gamesPlayed: 0,
    bestScore: 0,
    totalAnswered: 0,
  );
}

class QuizCategory {
  const QuizCategory({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.gradient,
    required this.questions,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final List<Color> gradient;
  final List<QuizQuestion> questions;
}

class QuizQuestion {
  const QuizQuestion({
    required this.text,
    required this.options,
    required this.answerIndex,
    this.imageAsset,
    this.imageUrl,
  });

  final String text;
  final List<String> options;
  final int answerIndex;
  final String? imageAsset;
  final String? imageUrl;
}

class LeaderboardEntry {
  const LeaderboardEntry({required this.name, required this.score});

  final String name;
  final int score;
}

class QuizResult {
  const QuizResult({
    required this.score,
    required this.totalQuestions,
    required this.categoryId,
  });

  final int score;
  final int totalQuestions;
  final String categoryId;
}

class ProfileStorage {
  static const _keyName = 'profile_name';
  static const _keyColor = 'profile_color';
  static const _keyAvatar = 'profile_avatar';
  static const _keyGames = 'stats_games';
  static const _keyBest = 'stats_best';
  static const _keyAnswered = 'stats_answered';

  static Future<void> saveProfile(PlayerProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    prefs
      ..setString(_keyName, profile.name)
      ..setInt(_keyColor, profileColors.indexOf(profile.color))
      ..setInt(_keyAvatar, profileAvatars.indexOf(profile.avatarAsset));
  }

  static Future<PlayerProfile?> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_keyName);
    final colorIndex = prefs.getInt(_keyColor);
    final avatarIndex = prefs.getInt(_keyAvatar);
    if (name == null || colorIndex == null || avatarIndex == null) return null;
    if (colorIndex < 0 || colorIndex >= profileColors.length) return null;
    if (avatarIndex < 0 || avatarIndex >= profileAvatars.length) return null;
    return PlayerProfile(
      name: name,
      color: profileColors[colorIndex],
      avatarAsset: profileAvatars[avatarIndex],
    );
  }

  static Future<void> saveStats(GameStats stats) async {
    final prefs = await SharedPreferences.getInstance();
    prefs
      ..setInt(_keyGames, stats.gamesPlayed)
      ..setInt(_keyBest, stats.bestScore)
      ..setInt(_keyAnswered, stats.totalAnswered);
  }

  static Future<GameStats> loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    return GameStats(
      gamesPlayed: prefs.getInt(_keyGames) ?? 0,
      bestScore: prefs.getInt(_keyBest) ?? 0,
      totalAnswered: prefs.getInt(_keyAnswered) ?? 0,
    );
  }
}

const demoCategories = <QuizCategory>[
  QuizCategory(
    id: 'hewan',
    title: 'Hewan Ceria',
    description: 'Tebak hewan lewat foto dan petunjuk mudah.',
    icon: Icons.pets,
    gradient: [Color(0xFFFFB07C), Color(0xFFFF6F91)],
    questions: [
      QuizQuestion(
        text: 'Hewan apakah yang dikenal sebagai raja hutan?',
        imageAsset: 'assets/images/placeholder.png',
        options: ['Singa', 'Gajah', 'Harimau', 'Serigala'],
        answerIndex: 0,
      ),
      QuizQuestion(
        text: 'Hewan apa yang bisa hidup di darat dan air?',
        imageAsset: 'assets/images/placeholder.png',
        options: ['Ikan', 'Amfibi (Katak)', 'Burung', 'Kucing'],
        answerIndex: 1,
      ),
      QuizQuestion(
        text: 'Hewan manakah yang memiliki belalai panjang?',
        imageAsset: 'assets/images/placeholder.png',
        options: ['Badak', 'Jerapah', 'Gajah', 'Kuda'],
        answerIndex: 2,
      ),
    ],
  ),
  QuizCategory(
    id: 'angkasa',
    title: 'Angkasa Seru',
    description: 'Belajar benda langit dengan gambar keren.',
    icon: Icons.rocket_launch,
    gradient: [Color(0xFF81FBB8), Color(0xFF28C76F)],
    questions: [
      QuizQuestion(
        text: 'Planet apa yang disebut planet merah?',
        imageAsset: 'assets/images/placeholder.png',
        options: ['Mars', 'Jupiter', 'Saturnus', 'Bumi'],
        answerIndex: 0,
      ),
      QuizQuestion(
        text: 'Benda apa yang mengorbit bumi dan terlihat saat malam hari?',
        imageAsset: 'assets/images/placeholder.png',
        options: ['Matahari', 'Bulan', 'Bintang', 'Komet'],
        answerIndex: 1,
      ),
      QuizQuestion(
        text: 'Apa nama kendaraan untuk ke luar angkasa?',
        imageAsset: 'assets/images/placeholder.png',
        options: ['Pesawat', 'Roket', 'Kereta', 'Kapal'],
        answerIndex: 1,
      ),
    ],
  ),
  QuizCategory(
    id: 'alam',
    title: 'Alam Nusantara',
    description: 'Kenali hasil alam, buah, dan pemandangan Indonesia.',
    icon: Icons.park,
    gradient: [Color(0xFF74EBD5), Color(0xFF9FACE6)],
    questions: [
      QuizQuestion(
        text: 'Buah tropis manakah yang berduri dan harum?',
        imageAsset: 'assets/images/placeholder.png',
        options: ['Jeruk', 'Durian', 'Apel', 'Pisang'],
        answerIndex: 1,
      ),
      QuizQuestion(
        text: 'Gunung tertinggi di Pulau Jawa adalah...',
        imageAsset: 'assets/images/placeholder.png',
        options: ['Merapi', 'Bromo', 'Semeru', 'Slamet'],
        answerIndex: 3,
      ),
      QuizQuestion(
        text: 'Apa warna khas laut biru yang indah?',
        options: ['Hijau tua', 'Biru toska', 'Ungu', 'Merah'],
        answerIndex: 1,
      ),
    ],
  ),
];

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key, required this.categories});

  final List<QuizCategory> categories;

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage>
    with SingleTickerProviderStateMixin {
  PlayerProfile? _savedProfile;
  bool _loadingProfile = true;
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadSavedProfile();
  }

  Future<void> _loadSavedProfile() async {
    final profile = await ProfileStorage.loadProfile();
    if (!mounted) return;
    setState(() {
      _savedProfile = profile;
      _loadingProfile = false;
    });
  }

  Future<void> _begin() async {
    final profile = await Navigator.push<PlayerProfile>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AvatarPage(themeColor: Theme.of(context).colorScheme.primary),
      ),
    );

    if (!mounted || profile == null) return;

    await ProfileStorage.saveProfile(profile);
    if (!mounted) return;
    await Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            HomePage(profile: profile, categories: widget.categories),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox.expand(
        child: Stack(
          children: [
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: appBackgroundGradient),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                        minWidth: constraints.maxWidth,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const SizedBox(height: 24),
                              _AnimatedFriend(controller: _controller),
                              const SizedBox(height: 1),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFFEB3B5A),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 40,
                                    vertical: 14,
                                  ),
                                  textStyle: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 18,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  elevation: 4,
                                  shadowColor: Colors.black26,
                                ),
                                onPressed: _begin,
                                child: const Text('MULAI'),
                              ),
                              if (_savedProfile != null) ...[
                                const SizedBox(height: 8),
                                OutlinedButton.icon(
                                  onPressed: _loadingProfile
                                      ? null
                                      : () async {
                                          final profile = _savedProfile!;
                                          await Navigator.pushReplacement(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => HomePage(
                                                profile: profile,
                                                categories: widget.categories,
                                              ),
                                            ),
                                          );
                                        },
                                  icon: const Icon(Icons.play_circle_outline),
                                  label: Text(
                                    'Lanjut sebagai ${_savedProfile?.name ?? ''}',
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFFEB3B5A),
                                    side: const BorderSide(
                                      color: Color(0xFFEB3B5A),
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AvatarPage extends StatefulWidget {
  const AvatarPage({super.key, required this.themeColor});

  final Color themeColor;

  @override
  State<AvatarPage> createState() => _AvatarPageState();
}

class _AvatarPageState extends State<AvatarPage> {
  final TextEditingController _nameController = TextEditingController(
    text: 'Sahabat Kecil',
  );

  int _selectedColor = 0;
  int _selectedAvatar = 0;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _complete() {
    final name = _nameController.text.trim().isEmpty
        ? 'Pemain Cilik'
        : _nameController.text.trim();
    Navigator.pop(
      context,
      PlayerProfile(
        name: name,
        color: profileColors[_selectedColor],
        avatarAsset: profileAvatars[_selectedAvatar],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Avatar'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: appBackgroundGradient),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 12),
              AnimatedContainer(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutBack,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      profileColors[_selectedColor].withValues(alpha: 0.8),
                      widget.themeColor.withValues(alpha: 0.9),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: profileColors[_selectedColor].withValues(
                        alpha: 0.26,
                      ),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 56,
                      backgroundColor: Colors.white,
                      backgroundImage: AssetImage(
                        profileAvatars[_selectedAvatar],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Pilih warna dan avatar favoritmu',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Nama panggilan',
                  hintText: 'Misal: Bintang, Lala, Dino',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  prefixIcon: const Icon(Icons.edit),
                ),
              ),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Pilih warna', style: theme.textTheme.titleMedium),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                children: List.generate(profileColors.length, (i) {
                  final color = profileColors[i];
                  final isSelected = _selectedColor == i;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColor = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: isSelected ? 56 : 50,
                      height: isSelected ? 56 : 50,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: color.withValues(alpha: 0.4),
                            blurRadius: 10,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: isSelected
                          ? const Icon(Icons.check, color: Colors.white)
                          : null,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Pilih avatar', style: theme.textTheme.titleMedium),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: List.generate(profileAvatars.length, (i) {
                  final asset = profileAvatars[i];
                  final isSelected = _selectedAvatar == i;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedAvatar = i),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? widget.themeColor
                              : Colors.white70,
                          width: isSelected ? 4 : 2,
                        ),
                      ),
                      padding: const EdgeInsets.all(4),
                      child: CircleAvatar(
                        radius: isSelected ? 34 : 32,
                        backgroundImage: AssetImage(asset),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 26),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _complete,
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Simpan Avatar dan Mulai'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    textStyle: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.profile, required this.categories});

  final PlayerProfile profile;
  final List<QuizCategory> categories;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  GameStats _stats = GameStats.initial;

  final List<LeaderboardEntry> leaderboard = const [
    LeaderboardEntry(name: 'Bintang', score: 260),
    LeaderboardEntry(name: 'Lala', score: 230),
    LeaderboardEntry(name: 'Dino', score: 200),
    LeaderboardEntry(name: 'Rara', score: 180),
  ];

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final saved = await ProfileStorage.loadStats();
    if (!mounted) return;
    setState(() {
      _stats = saved;
    });
  }

  Future<void> _openQuiz(QuizCategory category) async {
    final result = await Navigator.push<QuizResult>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            QuizPlayPage(category: category, player: widget.profile),
      ),
    );

    if (result == null || !mounted) return;

    final updated = _stats.copyWith(
      gamesPlayed: _stats.gamesPlayed + 1,
      bestScore: max(_stats.bestScore, result.score),
      totalAnswered: _stats.totalAnswered + category.questions.length,
    );

    setState(() {
      _stats = updated;
    });

    await ProfileStorage.saveStats(updated);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Skor kamu: ${result.score}. Yuk ke kategori lain!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _openCategoriesPage() async {
    final selected = await Navigator.push<QuizCategory>(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryListPage(categories: widget.categories),
      ),
    );
    if (selected != null) {
      await _openQuiz(selected);
    }
  }

  Future<void> _openLeaderboardPage() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            LeaderboardPage(leaderboard: leaderboard, profile: widget.profile),
      ),
    );
  }

  Future<void> _openStatsPage() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            StatsPage(stats: _stats, categoryCount: widget.categories.length),
      ),
    );
  }

  Future<void> _openAwardsPage() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => AwardsPage(stats: _stats)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final greetingStyle = Theme.of(context).textTheme.bodyLarge?.copyWith(
      color: Colors.grey.shade800,
      fontWeight: FontWeight.w600,
    );
    final nameStyle = Theme.of(
      context,
    ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFFFF6DA),
                image: DecorationImage(
                  image: const AssetImage('assets/images/backroundsekolah.png'),
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(
                    Colors.white.withValues(alpha: 0.75),
                    BlendMode.srcATop,
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final minHeight = constraints.maxHeight.isFinite
                      ? constraints.maxHeight
                      : size.height;
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 20,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: minHeight),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Selamat datang,',
                                      style: greetingStyle,
                                    ),
                                    Text(widget.profile.name, style: nameStyle),
                                  ],
                                ),
                              ),
                              Hero(
                                tag: 'avatar',
                                child: CircleAvatar(
                                  radius: 32,
                                  backgroundColor: widget.profile.color
                                      .withValues(alpha: 0.8),
                                  backgroundImage: AssetImage(
                                    widget.profile.avatarAsset,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 32),
                          Text(
                            'CERDAS CERMAT',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(
                                  color: const Color(0xFFFF8F00),
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.2,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Menambah wawasan dan pengetahuan',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(color: Colors.grey.shade700),
                          ),
                          const SizedBox(height: 28),
                          _HomeMenuButton(
                            label: 'Kategori',
                            colors: const [
                              Color(0xFF9FD9FF),
                              Color(0xFF7CC5F2),
                            ],
                            onTap: _openCategoriesPage,
                          ),
                          const SizedBox(height: 14),
                          _HomeMenuButton(
                            label: 'Peringkat',
                            colors: const [
                              Color(0xFFD8F0C2),
                              Color(0xFFA6D28F),
                            ],
                            onTap: _openLeaderboardPage,
                          ),
                          const SizedBox(height: 14),
                          _HomeMenuButton(
                            label: 'Statistik',
                            colors: const [
                              Color(0xFFFFE7B5),
                              Color(0xFFFBC971),
                            ],
                            onTap: _openStatsPage,
                          ),
                          const SizedBox(height: 14),
                          _HomeMenuButton(
                            label: 'Penghargaan',
                            colors: const [
                              Color(0xFFFFC1C8),
                              Color(0xFFF48BA0),
                            ],
                            onTap: _openAwardsPage,
                          ),
                          const SizedBox(height: 36),
                          Row(
                            children: [
                              _QuickActionButton(
                                icon: Icons.settings,
                                label: 'Pengaturan',
                                onTap: () => _showSnack(
                                  'Pengaturan akan hadir di versi berikutnya.',
                                ),
                              ),
                              _QuickActionButton(
                                icon: Icons.star_rate_rounded,
                                label: 'Rate',
                                onTap: () => _showSnack(
                                  'Terima kasih sudah memberi nilai terbaik!',
                                ),
                              ),
                              _QuickActionButton(
                                icon: Icons.share_rounded,
                                label: 'Share',
                                onTap: () => _showSnack(
                                  'Bagikan aplikasi ini ke temanmu ya!',
                                ),
                              ),
                              _QuickActionButton(
                                icon: Icons.grid_view_rounded,
                                label: 'More App',
                                onTap: () => _showSnack(
                                  'Koleksi aplikasi lainnya segera hadir.',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CategoryListPage extends StatelessWidget {
  const CategoryListPage({super.key, required this.categories});

  final List<QuizCategory> categories;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Pilih Kategori'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _DoodleBackground(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          itemCount: categories.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final category = categories[index];
            return Material(
              color: Colors.white.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(18),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => Navigator.pop(context, category),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: category.gradient.first.withValues(
                          alpha: 0.2,
                        ),
                        child: Icon(
                          category.icon,
                          color: category.gradient.first,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              category.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              category.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${category.questions.length} soal',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({
    super.key,
    required this.leaderboard,
    required this.profile,
  });

  final List<LeaderboardEntry> leaderboard;
  final PlayerProfile profile;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Peringkat Teman'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _DoodleBackground(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          itemCount: leaderboard.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final entry = leaderboard[index];
            final highlight = entry.name == profile.name;
            return Container(
              decoration: BoxDecoration(
                color: highlight
                    ? profile.color.withValues(alpha: 0.15)
                    : Colors.white.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(18),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: highlight
                      ? profile.color
                      : Colors.grey.shade200,
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                title: Text(entry.name),
                trailing: Text(
                  '${entry.score} pts',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class StatsPage extends StatelessWidget {
  const StatsPage({
    super.key,
    required this.stats,
    required this.categoryCount,
  });

  final GameStats stats;
  final int categoryCount;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Statistik'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _DoodleBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _StatChip(
                icon: Icons.auto_graph,
                label: 'Main',
                value: '${stats.gamesPlayed} kali',
                color: Colors.indigo,
              ),
              _StatChip(
                icon: Icons.emoji_events,
                label: 'Skor Tertinggi',
                value: '${stats.bestScore} pts',
                color: Colors.orange,
              ),
              _StatChip(
                icon: Icons.fact_check,
                label: 'Soal Terjawab',
                value: '${stats.totalAnswered}',
                color: Colors.teal,
              ),
              _StatChip(
                icon: Icons.category,
                label: 'Kategori',
                value: '$categoryCount',
                color: Colors.pinkAccent,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AwardsPage extends StatelessWidget {
  const AwardsPage({super.key, required this.stats});

  final GameStats stats;

  @override
  Widget build(BuildContext context) {
    final achievements = [
      {
        'title': 'Penjelajah Hebat',
        'desc': 'Selesaikan 1 kategori',
        'unlocked': stats.gamesPlayed >= 1,
      },
      {
        'title': 'Si Rajin',
        'desc': 'Jawab 10 soal',
        'unlocked': stats.totalAnswered >= 10,
      },
      {
        'title': 'Bintang Skor',
        'desc': 'Capai skor 200',
        'unlocked': stats.bestScore >= 200,
      },
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Penghargaan'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _DoodleBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: achievements.map((award) {
            final unlocked = award['unlocked'] as bool;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: unlocked
                    ? const Color(0xFFFFF0F3)
                    : Colors.white.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(
                    unlocked ? Icons.check_circle : Icons.lock_outline,
                    color: unlocked ? Colors.pinkAccent : Colors.grey.shade400,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          award['title'] as String,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          award['desc'] as String,
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _DoodleBackground extends StatelessWidget {
  const _DoodleBackground({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6DA),
        image: DecorationImage(
          image: const AssetImage('assets/images/backroundsekolah.png'),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            Colors.white.withValues(alpha: 0.75),
            BlendMode.srcATop,
          ),
        ),
      ),
      child: child,
    );
  }
}

class _HomeMenuButton extends StatelessWidget {
  const _HomeMenuButton({
    required this.label,
    required this.colors,
    required this.onTap,
  });

  final String label;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: colors.last.withValues(alpha: 0.35),
              blurRadius: 14,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Center(
            child: Text(
              label.toUpperCase(),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 6),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A000000),
                blurRadius: 10,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: const Color(0xFF4BAA8F), size: 26),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );
  }
}

class QuizPlayPage extends StatefulWidget {
  const QuizPlayPage({super.key, required this.category, required this.player});

  final QuizCategory category;
  final PlayerProfile player;

  @override
  State<QuizPlayPage> createState() => _QuizPlayPageState();
}

class _QuizPlayPageState extends State<QuizPlayPage> {
  int currentIndex = 0;
  int score = 0;
  int secondsLeft = 18;
  int? selectedIndex;
  Timer? timer;
  bool locked = false;

  QuizQuestion get question => widget.category.questions[currentIndex];

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    timer?.cancel();
    secondsLeft = 18;
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        secondsLeft--;
        if (secondsLeft <= 0) {
          _lockAnswer(null);
        }
      });
    });
  }

  void _lockAnswer(int? index) {
    if (locked) return;
    locked = true;
    timer?.cancel();
    setState(() {
      selectedIndex = index;
      if (index != null && index == question.answerIndex) {
        score += 10 + max(secondsLeft, 0);
      }
    });
    Future.delayed(const Duration(milliseconds: 900), _nextQuestion);
  }

  Future<void> _nextQuestion() async {
    if (!mounted) return;
    if (currentIndex + 1 >= widget.category.questions.length) {
      return _finishQuiz();
    }
    setState(() {
      currentIndex += 1;
      selectedIndex = null;
      locked = false;
    });
    _startTimer();
  }

  Future<void> _finishQuiz() async {
    final result = QuizResult(
      score: score,
      totalQuestions: widget.category.questions.length,
      categoryId: widget.category.id,
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: 20 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(height: 16),
              Icon(Icons.emoji_events, color: widget.player.color, size: 52),
              const SizedBox(height: 10),
              Text(
                'Keren, ${widget.player.name}!',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                'Skor kamu $score poin dari ${widget.category.questions.length} soal.',
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.home),
                label: const Text('Kembali ke beranda'),
              ),
            ],
          ),
        );
      },
    );

    if (mounted) {
      Navigator.pop(context, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = (currentIndex + 1) / widget.category.questions.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.title),
        backgroundColor: widget.category.gradient.first.withValues(alpha: 0.06),
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: appBackgroundGradient),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        'Soal ${currentIndex + 1}/${widget.category.questions.length}',
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          const Icon(Icons.timer, size: 16),
                          const SizedBox(width: 4),
                          Text('$secondsLeft dtk'),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 10,
                      color: widget.category.gradient.last,
                      backgroundColor: Colors.grey.shade200,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (question.imageAsset != null)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.asset(
                                  question.imageAsset!,
                                  height: 190,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              )
                            else if (question.imageUrl != null)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.network(
                                  question.imageUrl!,
                                  height: 190,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    height: 190,
                                    color: Colors.grey.shade200,
                                    alignment: Alignment.center,
                                    child: const Text(
                                      'Gambar tidak dapat dimuat',
                                    ),
                                  ),
                                ),
                              ),
                            const SizedBox(height: 12),
                            Text(
                              question.text,
                              style: theme.textTheme.titleLarge,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    ...List.generate(question.options.length, (i) {
                      final option = question.options[i];
                      final isSelected = selectedIndex == i;
                      final isCorrect = question.answerIndex == i;
                      Color borderColor = Colors.grey.shade300;
                      Color fill = Colors.white;
                      IconData leadingIcon = Icons.circle_outlined;

                      if (locked && isCorrect) {
                        borderColor = Colors.green;
                        fill = Colors.green.withValues(alpha: 0.12);
                        leadingIcon = Icons.check_circle;
                      } else if (locked && isSelected && !isCorrect) {
                        borderColor = Colors.redAccent;
                        fill = Colors.redAccent.withValues(alpha: 0.12);
                        leadingIcon = Icons.cancel;
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          onTap: () => _lockAnswer(i),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(color: borderColor, width: 2),
                          ),
                          tileColor: fill,
                          leading: Icon(leadingIcon, color: borderColor),
                          title: Text(option),
                          trailing: locked && isCorrect
                              ? const Icon(Icons.star, color: Colors.amber)
                              : null,
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedFriend extends StatelessWidget {
  const _AnimatedFriend({required this.controller});

  final Animation<double> controller;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final maxWidth = size.width * 0.8;
    final imageWidth = maxWidth.clamp(240.0, 360.0);
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final bounce = sin(controller.value * pi * 2) * 12;
        return Transform.translate(offset: Offset(0, bounce), child: child);
      },
      child: Container(
        width: imageWidth,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: Image.asset(
            'assets/images/disegnselamatdatang.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
