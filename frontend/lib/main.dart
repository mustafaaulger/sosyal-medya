import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

//flutter build web
//py -m http.server 8080 --directory build/web
void main() {
  runApp(const SocialMediaApp());
}

const String kBaseUrl = 'http://127.0.0.1:8000';

class SocialMediaApp extends StatelessWidget {
  const SocialMediaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sosyal Medya Uygulaması',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isRegisterMode = false;
  bool isLoading = false;
  String? errorText;

  final TextEditingController usernameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  void _fillDemoUser(String email, String password) {
    setState(() {
      isRegisterMode = false;
      errorText = null;
    });
    emailController.text = email;
    passwordController.text = password;
  }

  Future<void> _submit() async {
    final username = usernameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty || (isRegisterMode && username.isEmpty)) {
      setState(() => errorText = 'Lütfen gerekli tüm alanları doldurun.');
      return;
    }

    setState(() {
      isLoading = true;
      errorText = null;
    });

    try {
      final endpoint = isRegisterMode ? '/register' : '/login';
      final payload = isRegisterMode
          ? {'username': username, 'email': email, 'password': password}
          : {'email': email, 'password': password};

      final response = await http.post(
        Uri.parse('$kBaseUrl$endpoint'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      final data = jsonDecode(response.body);
      final expectedStatus = isRegisterMode ? 201 : 200;

      if (response.statusCode == expectedStatus && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => MainShellScreen(currentUser: data as Map<String, dynamic>),
          ),
        );
      } else {
        setState(() {
          errorText = data['detail']?.toString() ?? 'İşlem başarısız.';
        });
      }
    } catch (e) {
      setState(() => errorText = 'API bağlantı hatası: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isRegisterMode ? 'Yeni Hesap Oluştur' : 'Giriş Yap'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  isRegisterMode ? Icons.person_add_alt_1 : Icons.lock_open_rounded,
                  size: 52,
                  color: const Color.fromARGB(255, 0, 0, 0),
                ),
                const SizedBox(height: 12),
                Text(
                  isRegisterMode ? 'Kayıt Ol' : 'Hesabına Giriş Yap',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                if (isRegisterMode) ...[
                  TextField(
                    controller: usernameController,
                    decoration: const InputDecoration(
                      labelText: 'Kullanıcı Adı',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'E-posta Adresi',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Şifre',
                    prefixIcon: Icon(Icons.lock_outline),
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _submit(),
                ),
                if (errorText != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    errorText!,
                    style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w500),
                  ),
                ],
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          isRegisterMode ? 'Kayıt Ol' : 'Giriş Yap',
                          style: const TextStyle(color: Colors.white),
                        ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () {
                    setState(() {
                      isRegisterMode = !isRegisterMode;
                      errorText = null;
                    });
                  },
                  child: Text(
                    isRegisterMode
                        ? 'Zaten hesabın var mı? Giriş yap'
                        : 'Hesabın yok mu? Kayıt ol',
                    style: const TextStyle(color: Colors.black),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  color: Colors.lightGreen,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Hızlı Test Hesapları:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          children: [
                            ActionChip(
                              label: const Text('ahmet_yilmaz'),
                              onPressed: () =>
                                  _fillDemoUser('ahmet@gmail.com', 'hash_12345_ahmet'),
                            ),
                            ActionChip(
                              label: const Text('zeynep_kaya111'),
                              onPressed: () =>
                                  _fillDemoUser('zeynep@gmail.com', '67890_zeynep'),
                            ),
                            ActionChip(
                              label: const Text('mert_demir333'),
                              onPressed: () =>
                                  _fillDemoUser('mert@gmail.com', 'hash_11223_mert'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 2. GİRİŞ SONRASI ANA EKRAN (AKIŞ, PAYLAŞ, TAKİP, PROFİL)
// ==========================================
class MainShellScreen extends StatefulWidget {
  final Map<String, dynamic> currentUser;

  const MainShellScreen({super.key, required this.currentUser});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int currentTab = 0;
  bool onlyFollowingFeed = true;

  List<dynamic> posts = [];
  Map<String, dynamic>? profileData;
  final Set<int> likedPostIds = {};
  int? animatingPostId;

  bool isLoadingPosts = false;
  bool isLoadingProfile = false;

  final TextEditingController postContentController = TextEditingController();
  final TextEditingController postImageController = TextEditingController();
  final TextEditingController followIdController = TextEditingController();

  int get userId => widget.currentUser['user_id'] as int;
  String get username => widget.currentUser['username']?.toString() ?? '';

  @override
  void initState() {
    super.initState();
    fetchFeed();
    fetchProfile();
  }

  void _notify(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
      ),
    );
  }

  void _triggerHeartPop(int postId) {
    setState(() => animatingPostId = postId);
    Future.delayed(const Duration(milliseconds: 220), () {
      if (mounted && animatingPostId == postId) {
        setState(() => animatingPostId = null);
      }
    });
  }

  Future<void> fetchFeed() async {
    setState(() => isLoadingPosts = true);
    try {
      final url = onlyFollowingFeed
          ? '$kBaseUrl/feed/$userId'
          : '$kBaseUrl/posts';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as List<dynamic>;
        setState(() {
          posts = decoded;
          for (final item in decoded) {
            if (item is Map<String, dynamic> && item['is_liked'] == true) {
              final pid = item['post_id'];
              if (pid is int) likedPostIds.add(pid);
            }
          }
        });
      } else {
        _notify('Akış yüklenemedi (${response.statusCode})', isError: true);
      }
    } catch (e) {
      _notify('Bağlantı hatası: $e', isError: true);
    } finally {
      if (mounted) setState(() => isLoadingPosts = false);
    }
  }

  Future<void> fetchProfile() async {
    setState(() => isLoadingProfile = true);
    try {
      final response = await http.get(Uri.parse('$kBaseUrl/profile/$userId'));
      if (response.statusCode == 200) {
        setState(() {
          profileData = jsonDecode(response.body) as Map<String, dynamic>;
        });
      }
    } catch (e) {
      _notify('Profil bilgisi alınamadı: $e', isError: true);
    } finally {
      if (mounted) setState(() => isLoadingProfile = false);
    }
  }

  Future<void> sharePost() async {
    final content = postContentController.text.trim();
    final imageUrl = postImageController.text.trim();

    if (content.isEmpty) {
      _notify('Gönderi metni boş olamaz.', isError: true);
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('$kBaseUrl/posts'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': userId,
          'content': content,
          'image_url': imageUrl.isEmpty ? null : imageUrl,
        }),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 201) {
        postContentController.clear();
        postImageController.clear();
        _notify('Gönderi paylaşıldı!');
        await fetchFeed();
        await fetchProfile();
        setState(() => currentTab = 0);
      } else {
        _notify(data['detail']?.toString() ?? 'Gönderi paylaşılamadı.', isError: true);
      }
    } catch (e) {
      _notify('İstek hatası: $e', isError: true);
    }
  }

  Future<void> deletePost(int postId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Gönderiyi Sil'),
        content: const Text('Bu gönderiyi kalıcı olarak silmek istediğine emin misin?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sil', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final response = await http.delete(
        Uri.parse('$kBaseUrl/posts/$postId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'user_id': userId}),
      );

      Map<String, dynamic>? data;
      if (response.body.isNotEmpty) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          data = decoded;
        }
      }

      if (response.statusCode == 200 || response.statusCode == 204) {
        likedPostIds.remove(postId);
        _notify('Gönderi silindi.');
        await fetchFeed();
        await fetchProfile();
      } else {
        _notify(data?['detail']?.toString() ?? 'Gönderi silinemedi.', isError: true);
      }
    } catch (e) {
      _notify('Silme isteği hatası: $e', isError: true);
    }
  }

  Future<void> toggleLikePost(int postId) async {
    final bool alreadyLiked = likedPostIds.contains(postId);
    _triggerHeartPop(postId);

    try {
      if (alreadyLiked) {
        final response = await http.delete(
          Uri.parse('$kBaseUrl/likes?user_id=$userId&post_id=$postId'),
        );

        Map<String, dynamic>? data;
        if (response.body.isNotEmpty) {
          final decoded = jsonDecode(response.body);
          if (decoded is Map<String, dynamic>) data = decoded;
        }

        if (response.statusCode == 200 || response.statusCode == 204) {
          setState(() => likedPostIds.remove(postId));
          _notify('Beğeni geri çekildi.');
        } else {
          _notify(data?['detail']?.toString() ?? 'Beğeni geri çekilemedi.', isError: true);
        }
      } else {
        final response = await http.post(
          Uri.parse('$kBaseUrl/likes'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'user_id': userId, 'post_id': postId}),
        );

        final data = jsonDecode(response.body);
        if (response.statusCode == 201) {
          setState(() => likedPostIds.add(postId));
          _notify('Gönderi beğenildi!');
        } else {
          _notify(data['detail']?.toString() ?? 'Beğeni engellendi.', isError: true);
        }
      }
    } catch (e) {
      _notify('İstek hatası: $e', isError: true);
    }
  }

  Future<void> followTargetUser() async {
    final targetId = int.tryParse(followIdController.text.trim());
    if (targetId == null) {
      _notify('Geçerli bir kullanıcı ID girin.', isError: true);
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('$kBaseUrl/follows'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'follower_id': userId, 'following_id': targetId}),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 201) {
        followIdController.clear();
        _notify('Takip işlemi başarılı!');
        await fetchFeed();
        await fetchProfile();
      } else {
        _notify(data['detail']?.toString() ?? 'Takip işlemi başarısız.', isError: true);
      }
    } catch (e) {
      _notify('İstek hatası: $e', isError: true);
    }
  }

  void _logout() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  void dispose() {
    postContentController.dispose();
    postImageController.dispose();
    followIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      _buildFeedTab(),
      _buildCreatePostTab(),
      _buildFollowTab(),
      _buildProfileTab(),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white12,
        title: Text('@$username'),
        actions: [
          IconButton(
            color: Colors.black,
            tooltip: 'Çıkış Yap',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: tabs[currentTab],
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: Colors.deepOrangeAccent.shade200,
        selectedIndex: currentTab,
        onDestinationSelected: (index) {
          setState(() => currentTab = index);
          if (index == 0) fetchFeed();
          if (index == 3) fetchProfile();
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined, color: Colors.black),
            label: 'Akış',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_box_outlined, color: Colors.black),
            label: 'Paylaş',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_add_alt, color: Colors.black),
            label: 'Takip',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline, color: Colors.black),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildFeedTab() {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          SegmentedButton<bool>(
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
                if (states.contains(WidgetState.selected)) {
                  return const Color.fromARGB(255, 0, 57, 243);
                }
                return Colors.white;
              }),
              foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
                if (states.contains(WidgetState.selected)) {
                  return const Color.fromARGB(255, 255, 255, 255);
                }
                return Colors.black87;
              }),
            ),
            segments: const [
              ButtonSegment<bool>(value: true, label: Text('Takip Ettiklerim')),
              ButtonSegment<bool>(value: false, label: Text('Tüm Gönderiler')),
            ],
            selected: {onlyFollowingFeed},
            onSelectionChanged: (selection) {
              setState(() => onlyFollowingFeed = selection.first);
              fetchFeed();
            },
          ),
          const SizedBox(height: 12),
          Expanded(
            child: isLoadingPosts
                ? const Center(child: CircularProgressIndicator())
                : posts.isEmpty
                    ? const Center(child: Text('Gösterilecek gönderi bulunamadı.'))
                    : RefreshIndicator(
                        onRefresh: fetchFeed,
                        child: ListView.builder(
                          itemCount: posts.length,
                          itemBuilder: (context, index) {
                            final p = posts[index];
                            final int postId = p['post_id'];
                            final int? postOwnerId = p['user_id'] is int
                                ? p['user_id'] as int
                                : int.tryParse(p['user_id']?.toString() ?? '');
                            final author = p['author_username'] ?? p['username'] ?? 'kullanici';
                            final bool isOwner =
                                postOwnerId == userId || author.toString() == username;
                            final String imageUrl = (p['image_url'] ?? '').toString().trim();
                            final bool isLiked = likedPostIds.contains(postId);
                            final bool isPopping = animatingPostId == postId;

                            return Card(
                              color: Colors.white,
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                title: Text(
                                  '@$author  (#$postId)',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text(p['content'] ?? ''),
                                    if (imageUrl.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.network(
                                          imageUrl,
                                          height: 180,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) {
                                            return Text(
                                              'Görsel yüklenemedi: $imageUrl',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.red,
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 4),
                                    Text(
                                      p['created_date'] ?? '',
                                      style: const TextStyle(fontSize: 12, color: Colors.black),
                                    ),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: isLiked ? 'Beğeniyi Geri Çek' : 'Beğen',
                                      onPressed: () => toggleLikePost(postId),
                                      icon: AnimatedScale(
                                        scale: isPopping ? 1.28 : 1.0,
                                        duration: const Duration(milliseconds: 180),
                                        curve: Curves.easeOutBack,
                                        child: AnimatedSwitcher(
                                          duration: const Duration(milliseconds: 180),
                                          transitionBuilder: (child, anim) =>
                                              ScaleTransition(scale: anim, child: child),
                                          child: Icon(
                                            isLiked ? Icons.favorite : Icons.favorite_border,
                                            key: ValueKey<bool>(isLiked),
                                            color: isLiked ? Colors.red : Colors.black87,
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (isOwner)
                                      IconButton(
                                        tooltip: 'Gönderiyi Sil',
                                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                                        onPressed: () => deletePost(postId),
                                      ),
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

  Widget _buildCreatePostTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Yeni Gönderi Oluştur',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: postContentController,
            maxLines: 4,
            decoration: const InputDecoration(
              filled: true,
              fillColor: Colors.white,
              labelText: 'Gönderi Metni',
              hintText: 'Bugün neler paylaşmak istersin?',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: postImageController,
            decoration: const InputDecoration(
              filled: true,
              fillColor: Colors.white,
              labelText: 'Görsel URL',
              hintText: 'https://...',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: sharePost,
            icon: const Icon(Icons.send, color: Colors.blue),
            label: const Text(
              'Gönderiyi Paylaş',
              style: TextStyle(color: Colors.black),
            ),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              backgroundColor: Colors.blue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFollowTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Kullanıcı Takip Et',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'Takip etmek istediğin kullanıcının ID numarasını gir.',
            style: TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: followIdController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    labelText: 'Hedef user_id',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: followTargetUser,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                ),
                child: const Text(
                  'Takip Et',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileTab() {
    if (isLoadingProfile && profileData == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final data = profileData ?? widget.currentUser;
    final myPosts = (data['posts'] as List<dynamic>?) ?? [];

    return RefreshIndicator(
      onRefresh: fetchProfile,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.deepPurple.shade300,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '@${data['username']}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text('E-posta: ${data['email']}'),
                  Text('Kullanıcı ID: ${data['user_id']}'),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _statBox('Gönderi', '${data['post_count'] ?? myPosts.length}'),
                      _statBox('Takipçi', '${data['follower_count'] ?? 0}'),
                      _statBox('Takip', '${data['following_count'] ?? 0}'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Paylaştığım Gönderiler',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (myPosts.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: Text('Henüz gönderi paylaşmadın.')),
            )
          else
            ...myPosts.map((mp) {
              final int? mpId = mp['post_id'] is int
                  ? mp['post_id'] as int
                  : int.tryParse(mp['post_id']?.toString() ?? '');
              final String mpImageUrl = (mp['image_url'] ?? '').toString().trim();

              return Card(
                color: Colors.blueGrey.shade200,
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(mp['content'] ?? ''),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (mpImageUrl.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            mpImageUrl,
                            height: 160,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Text(
                                'Görsel yüklenemedi: $mpImageUrl',
                                style: const TextStyle(fontSize: 12, color: Colors.red),
                              );
                            },
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        mp['created_date'] ?? '',
                        style: const TextStyle(fontSize: 12, color: Colors.black),
                      ),
                    ],
                  ),
                  trailing: mpId != null
                      ? IconButton(
                          tooltip: 'Gönderiyi Sil',
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () => deletePost(mpId),
                        )
                      : null,
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _statBox(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.black)),
      ],
    );
  }
}