import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

// Import các file widget và màn hình còn thiếu
import '../widgets/app_drawer.dart';
import '../providers/movie_provider.dart';
import '../providers/series_provider.dart';
import '../widgets/category_slider.dart';
import '../widgets/carousel_flip_widget.dart';
import 'search_screen.dart';
import 'genres_screen.dart';
import 'login_screen.dart';
import 'info_screen.dart';
import 'config_screen.dart';
import 'register_screen.dart';

class HomeScreen extends StatefulWidget {
  final User? user;

  const HomeScreen({super.key, this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  Map<String, dynamic>? _userInfo;

  // Thêm các biến trạng thái cho chức năng tùy chỉnh giao diện
  bool _showBackgroundOptions = false;
  String? _backgroundImagePath = 'assets/images/background.png';
  Color? _backgroundColor = Colors.black;

  @override
  void initState() {
    super.initState();
    _loadUserDataIfAvailable();
    
    // Tải dữ liệu phim và phim bộ khi khởi động màn hình
    Future.microtask(() {
      final movieProvider = context.read<MovieProvider>();
      final seriesProvider = context.read<SeriesProvider>();

      movieProvider.loadNowPlaying();
      seriesProvider.loadPopularSeries();

      // Tải phim theo các thể loại
      movieProvider.loadMoviesByGenre(28); // Hành động
      movieProvider.loadMoviesByGenre(12); // Phiêu lưu
      movieProvider.loadMoviesByGenre(35); // Hài
      movieProvider.loadMoviesByGenre(27); // Kinh dị
      movieProvider.loadMoviesByGenre(10749); // Tình cảm

      // Tải phim bộ theo các thể loại
      seriesProvider.loadSeriesByGenre(10759); // Hành động & Phiêu lưu
      seriesProvider.loadSeriesByGenre(35); // Hài
      seriesProvider.loadSeriesByGenre(10765); // Khoa học viễn tưởng
      seriesProvider.loadSeriesByGenre(18); // Tâm lý
      seriesProvider.loadSeriesByGenre(16); // Hoạt hình
    });
  }

  // Tải dữ liệu người dùng từ SharedPreferences nếu có
  Future<void> _loadUserDataIfAvailable() async {
    final prefs = await SharedPreferences.getInstance();
    final hasData = prefs.containsKey('name');

    if (hasData) {
      setState(() {
        _userInfo = {
          'name': prefs.getString('name') ?? 'User ',
          'email': prefs.getString('email') ?? '',
          'phone': prefs.getString('phone') ?? '',
          'birthDate': prefs.getString('birthDate') ?? '',
          'imageUrl': prefs.getString('imageUrl') ?? '',
        };
      });
    }
  }
  Widget _buildInfoScreen() {
  if (_userInfo == null) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Vui lòng đăng nhập để xem thông tin\n Hoặc đăng ký tài khoản',
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                    );
                  },
                  child: const Text("Đăng nhập"),
                ),
                const SizedBox(width: 16),
                OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Register(
                          onRegisterComplete: (userInfo) {
                            setState(() {
                              _userInfo = userInfo;
                            });
                          },
                        ),
                      ),
                    );
                  },
                  child: const Text("Đăng ký"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  return Info(
    imageUrl: _userInfo!['imageUrl'],
    name: _userInfo!['name'],
    email: _userInfo!['email'],
    phone: _userInfo!['phone'],
    birthDate: _userInfo!['birthDate'],
  );
}
  // Đăng xuất và điều hướng về màn hình đăng nhập
  Future<void> _signOut(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    await GoogleSignIn().signOut();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  // Xóa tài khoản người dùng đã lưu
  Future<void> _deleteAccount() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    setState(() {
      _userInfo = null;
    });
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (Route route) => false,
      );
    }
  }

  // Hiển thị hộp thoại chọn thể loại
  void _showGenreSelectionDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Chọn thể loại'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('Phim lẻ'),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const GenresScreen(initialTabIndex: 0),
                    ),
                  );
                },
              ),
              ListTile(
                title: const Text('Phim bộ'),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const GenresScreen(initialTabIndex: 1),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Widget hiển thị tab "Tất cả"
  Widget _buildAllContentTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 8),
          const SizedBox(height: 400, child: DynamicBackgroundCarousel()),
          const SizedBox(height: 16),
          Consumer<SeriesProvider>(
            builder: (context, provider, _) {
              return CategorySlider(
                  title: 'Phim Bộ Phổ Biến', items: provider.popularSeries, isMovie: false);
            },
          ),
          Consumer<MovieProvider>(
            builder: (context, provider, _) {
              return CategorySlider(
                  title: 'Phim Đang Chiếu', items: provider.nowPlaying, isMovie: true);
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // Widget hiển thị tab "Phim bộ"
  Widget _buildSeriesTab() {
    return SingleChildScrollView(
      child: Consumer<SeriesProvider>(
        builder: (context, provider, _) {
          return Column(
            children: [
              const SizedBox(height: 16),
              CategorySlider(
                  title: 'Phổ Biến', items: provider.popularSeries, isMovie: false),
              CategorySlider(
                  title: 'Hành Động & Phiêu Lưu', items: provider.actionAdventureSeries, isMovie: false),
              CategorySlider(
                  title: 'Hài', items: provider.comedySeries, isMovie: false),
              CategorySlider(
                  title: 'Khoa Học Viễn Tưởng & Giả Tưởng', items: provider.scifiFantasySeries, isMovie: false),
              CategorySlider(
                  title: 'Tâm Lý', items: provider.dramaSeries, isMovie: false),
              CategorySlider(
                  title: 'Hoạt Hình', items: provider.animationSeries, isMovie: false),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }

  // Widget hiển thị tab "Phim lẻ"
  Widget _buildMoviesTab() {
    return SingleChildScrollView(
      child: Consumer<MovieProvider>(
        builder: (context, provider, _) {
          return Column(
            children: [
              const SizedBox(height: 16),
              CategorySlider(
                  title: 'Phim Đang Chiếu', items: provider.nowPlaying, isMovie: true),
              CategorySlider(
                  title: 'Phim Hành Động', items: provider.actionMovies, isMovie: true),
              CategorySlider(
                  title: 'Phim Phiêu Lưu', items: provider.adventureMovies, isMovie: true),
              CategorySlider(
                  title: 'Phim Hài', items: provider.comedyMovies, isMovie: true),
              CategorySlider(
                  title: 'Phim Kinh Dị', items: provider.horrorMovies, isMovie: true),
              CategorySlider(
                  title: 'Phim Tình Cảm', items: provider.romanceMovies, isMovie: true),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }

  // Widget hiển thị màn hình Home chính với TabBar
  Widget _buildHomeScreen() {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Container(
            color: Colors.transparent,
            padding: const EdgeInsets.only(top: 8),
            child: const TabBar(
              indicatorColor: Colors.purpleAccent,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white54,
              labelStyle: TextStyle(fontWeight: FontWeight.bold),
              tabs: [
                Tab(text: 'Tất cả'),
                Tab(text: 'Phim bộ'),
                Tab(text: 'Phim lẻ'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildAllContentTab(),
                _buildSeriesTab(),
                _buildMoviesTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Hàm chọn background ảnh
  void _onImageSelected(String path) {
    setState(() {
      _backgroundImagePath = path;
      _backgroundColor = null;
      _showBackgroundOptions = false;
    });
  }

  // Hàm chọn background màu
  void _onColorSelected(Color color) {
    setState(() {
      _backgroundColor = color;
      _backgroundImagePath = null;
      _showBackgroundOptions = false;
    });
  }

  // Widget tạo nút chọn màu
  Widget _buildColorButton({required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              spreadRadius: 2,
              blurRadius: 5,
            ),
          ],
        ),
      ),
    );
  }

  // Widget tạo nút chọn ảnh
  Widget _buildCircleButton({String? imagePath, Color? color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          image: imagePath != null
              ? DecorationImage(
                  image: AssetImage(imagePath),
                  fit: BoxFit.cover,
                )
              : null,
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              spreadRadius: 2,
              blurRadius: 5,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      _buildHomeScreen(),
      _buildInfoScreen(),
      ConfigApp(),
    ];

    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Colors.purple, Colors.pink, Colors.blue],
          ).createShader(bounds),
          child: const Text(
            'Moodthod',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 20,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.category, color: Colors.blue),
            onPressed: _showGenreSelectionDialog,
          ),
          IconButton(
            icon: const Icon(Icons.search, color: Colors.blue),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SearchScreen()),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: CircleAvatar(
              backgroundColor: Colors.grey.shade300,
              backgroundImage: _userInfo != null && (_userInfo!['imageUrl'] as String).isNotEmpty
                  ? NetworkImage(_userInfo!['imageUrl'])
                  : const AssetImage('assets/images/avatar.jpg') as ImageProvider,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.blue),
            onPressed: () => _signOut(context),
          ),
        ],
      ),
      drawer: AppDrawer(
        context: context,
        userInfo: _userInfo,
        selectedIndex: _selectedIndex,
        showSelected: true,
        onSelect: (index) {
          setState(() {
            _selectedIndex = index;
          });
          Navigator.pop(context);
        },
        onSignOut: _signOut, // Thêm hàm sign out vào Drawer
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: _backgroundImagePath != null
                ? Image.asset(
                    _backgroundImagePath!,
                    fit: BoxFit.cover,
                  )
                : Container(color: _backgroundColor),
          ),
          screens[_selectedIndex],
          Positioned(
            right: 16,
            top: MediaQuery.of(context).size.height / 2 - 24,
            child: Column(
              children: [
                if (_showBackgroundOptions)
                  Column(
                    children: [
                      _buildCircleButton(
                        imagePath: 'assets/images/background.png',
                        onTap: () => _onImageSelected('assets/images/background.png'),
                      ),
                      const SizedBox(height: 8),
                      _buildCircleButton(
                        imagePath: 'assets/images/background2.png',
                        onTap: () => _onImageSelected('assets/images/background2.jpg'),
                      ),
                      const SizedBox(height: 8),
                      _buildCircleButton(
                        imagePath: 'assets/images/background3.png',
                        onTap: () => _onImageSelected('assets/images/background3.jpg'),
                      ),
                      const SizedBox(height: 16),
                      _buildColorButton(
                        color: Colors.black,
                        onTap: () => _onColorSelected(Colors.black),
                      ),
                      const SizedBox(height: 8),
                      _buildColorButton(
                        color: Colors.blueGrey,
                        onTap: () => _onColorSelected(Colors.blueGrey),
                      ),
                      const SizedBox(height: 8),
                      _buildColorButton(
                        color: Colors.deepPurple,
                        onTap: () => _onColorSelected(Colors.deepPurple),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                FloatingActionButton(
                  onPressed: () {
                    setState(() {
                      _showBackgroundOptions = !_showBackgroundOptions;
                    });
                  },
                  mini: true,
                  backgroundColor: Colors.white,
                  child: Icon(
                    _showBackgroundOptions ? Icons.close : Icons.brush,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.black,
        selectedItemColor: Colors.pinkAccent,
        unselectedItemColor: Colors.white54,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home, size: 28), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.person, size: 28), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.auto_fix_high, size: 28), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.list, size: 28), label: ''),
        ],
      ),
    );
  }
}