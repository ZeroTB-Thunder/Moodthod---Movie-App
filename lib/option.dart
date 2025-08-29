import 'package:demo1/screens/home_screen.dart';
import 'package:demo1/download.dart'; // Import the download page
import 'package:flutter/material.dart';
import 'user.dart'; // Import the user.dart file for AccountInfoPage
import 'screens/search_screen.dart';
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Moodthod',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const OptionScreen(),
    );
  }
}

class OptionScreen extends StatelessWidget {
  const OptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black87,
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Moodthod',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.info, size: 32, color: Colors.blueGrey),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AccountInfoPage()),
                );
              },
            ),
          ],
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection(
              '',
              [
                _OptionItem(
                  'Nội dung tải xuống', 
                  icon: Icons.download,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const DownloadPage()),
                    );
                  },
                ),
                _OptionItem('Nội dung yêu thích', icon: Icons.favorite),
                _OptionItem('Lịch sử gần đây', icon: Icons.history),
              ],
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  const Color.fromARGB(255, 151, 213, 245),
                  Colors.blueAccent.shade400,
                ],
              ),
              textColor: Colors.black,
            ),
            const Divider(height: 40, thickness: 1),
            _buildSection(
              '',
              [
                _OptionItem('Đăng ký dịch vụ', icon: Icons.subscriptions),
                _OptionItem('Quản lý tài khoản liên kết', icon: Icons.account_circle),
              ],
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Colors.pinkAccent.shade100,
                  Colors.pinkAccent.shade400,
                ],
              ),
              textColor: Colors.black,
            ),
            const Divider(height: 40, thickness: 1),
            _buildSection(
              '',
              [
                _OptionItem('Trung tâm hỗ trợ', icon: Icons.help_center),
                _OptionItem('Thông tin liên hệ', icon: Icons.contact_mail),
                _OptionItem('Điều khoản sử dụng', icon: Icons.description),
                _OptionItem('Thông tin liên hệ', icon: Icons.contact_page),
              ],
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Colors.purpleAccent.shade100,
                  Colors.purpleAccent.shade400,
                ],
              ),
              textColor: Colors.black,
            ),
            const Divider(height: 40, thickness: 1),
            _buildSection(
              '',
              [_OptionItem('Đăng xuất', icon: Icons.logout)],
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Colors.red.shade400,
                  Colors.red.shade800,
                ],
              ),
              textColor: Colors.white,
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(context),
    );
  }

  Widget _buildSection(
    String title,
    List<_OptionItem> items, {
    required LinearGradient gradient,
    required Color textColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ),
        ...items.map((item) => _buildOptionItem(
              item,
              gradient: gradient,
              textColor: textColor,
            )).toList(),
      ],
    );
  }

  Widget _buildOptionItem(
    _OptionItem item, {
    required LinearGradient gradient,
    required Color textColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ListTile(
          leading: Icon(item.icon, size: 28, color: textColor),
          title: Text(
            item.text,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          trailing: Icon(
            Icons.arrow_forward_ios,
            size: 22,
            color: textColor,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          onTap: item.onTap,
        ),
      ),
    );
  }

  Widget _buildBottomNavBar(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.blueGrey[800],
      selectedFontSize: 16,
      unselectedFontSize: 14,
      iconSize: 32,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home, size: 32),
          label: 'Trang chủ',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.search, size: 32),
          label: 'Tìm kiếm',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.more_horiz, size: 32),
          label: 'Mở rộng',
        ),
      ],
      currentIndex: 2,
      selectedItemColor: Colors.blue[200],
      unselectedItemColor: Colors.grey[400],
      onTap: (index) {
        if (index == 0) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        }
         if (index == 1) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const SearchScreen()),
          );
        }
      },
    );
  }
}

class _OptionItem {
  final String text;
  final IconData icon;
  final VoidCallback? onTap;
  
  const _OptionItem(this.text, {required this.icon, this.onTap});
}