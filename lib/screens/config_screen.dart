import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:demo1/app_colors.dart';

class ConfigApp extends StatefulWidget {
  const ConfigApp({super.key});

  @override
  State<ConfigApp> createState() => _ConfigAppState();
}

class _ConfigAppState extends State<ConfigApp> {
  // Biến trạng thái
  bool _isDarkMode = true;
  bool _notificationsEnabled = true;
  int _selectedLanguage = 0;

  final List<Map<String, dynamic>> languages = [
    {'code': 'vi', 'name': 'Tiếng Việt', 'flag': '🇻🇳'},
    {'code': 'en', 'name': 'English', 'flag': '🇺🇸'},
  ];

  Map<String, Map<String, String>> get texts => {
    'vi': {
      'appearance': 'Giao diện',
      'darkMode': 'Chế độ tối',
      'notifications': 'Thông báo',
      'enableNotifications': 'Bật thông báo',
      'language': 'Ngôn ngữ',
      'privacy': 'Bảo mật',
      'privacyPolicy': 'Chính sách bảo mật',
      'terms': 'Điều khoản sử dụng',
      'version': 'Phiên bản 1.0.0',
      'apply': 'Áp dụng',
      'cancel': 'Hủy',
      'applyChanges': 'Áp dụng thay đổi?',
      'applied': 'Đã áp dụng cài đặt',
      'download': 'Nội dung tải xuống',
      'favoriteContent': 'Nội dung yêu thích',
      'recentWatchHistory': 'Lịch sử xem gần đây',
      'subscribeService': 'Đăng ký dịch vụ',
      'manageLinkedAccount': 'Quản lý tài khoản liên kết',
      'supportCenter': 'Trung tâm hỗ trợ',
      'contactInfo': 'Thông tin liên hệ',
      'accountSecurity': 'Tài khoản và bảo mật',
      'logout': 'Đăng xuất',
    },
    'en': {
      'appearance': 'Appearance',
      'darkMode': 'Dark mode',
      'notifications': 'Notifications',
      'enableNotifications': 'Enable notifications',
      'language': 'Language',
      'privacy': 'Privacy',
      'privacyPolicy': 'Privacy Policy',
      'terms': 'Terms of Service',
      'version': 'Version 1.0.0',
      'apply': 'Apply',
      'cancel': 'Cancel',
      'applyChanges': 'Apply changes?',
      'applied': 'Settings applied',
      'download': 'Download Content',
      'favoriteContent': 'Favorite Content',
      'recentWatchHistory': 'Recent Watch History',
      'subscribeService': 'Subscribe Service',
      'manageLinkedAccount': 'Manage Linked Account',
      'supportCenter': 'Support Center',
      'contactInfo': 'Contact Information',
      'accountSecurity': 'Account and Security',
      'logout': 'Logout',
    },
  };

  String t(String key) {
    return texts[languages[_selectedLanguage]['code']]?[key] ?? key;
  }

  // --- Các hàm hiển thị dialog đã được cập nhật ---
  // Widget mô phỏng một tờ giấy
  Widget _buildPaperDialog({
    required BuildContext context,
    required String title,
    required List<Map<String, String>> terms,
  }) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade400, width: 2),
          borderRadius: BorderRadius.circular(0),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            const Divider(height: 24),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: terms.map((term) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            term['title']!,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            term['content']!,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.5,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const Divider(height: 24),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(t('cancel')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTermsDialog(BuildContext context) {
    // 8 điều khoản song ngữ
    final List<Map<String, String>> terms = _selectedLanguage == 0
        ? [
            {
              'title': '1. Chấp nhận Điều khoản',
              'content': 'Bằng việc sử dụng ứng dụng, bạn đồng ý với tất cả các điều khoản này. Nếu không, xin vui lòng không sử dụng ứng dụng. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '2. Sử dụng Hợp lệ',
              'content': 'Bạn cam kết sử dụng ứng dụng cho các mục đích hợp pháp và không vi phạm pháp luật hiện hành. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '3. Tài khoản Người dùng',
              'content': 'Bạn phải chịu trách nhiệm bảo mật thông tin tài khoản và mọi hoạt động diễn ra dưới tài khoản của bạn. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '4. Sở hữu Trí tuệ',
              'content': 'Tất cả nội dung trong ứng dụng là tài sản của chúng tôi và được bảo vệ bởi luật sở hữu trí tuệ. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '5. Giới hạn Trách nhiệm',
              'content': 'Chúng tôi không chịu trách nhiệm cho bất kỳ tổn thất nào phát sinh từ việc sử dụng ứng dụng, trừ khi có quy định khác. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '6. Thay đổi Điều khoản',
              'content': 'Chúng tôi có quyền thay đổi các điều khoản này bất cứ lúc nào. Việc bạn tiếp tục sử dụng ứng dụng đồng nghĩa với việc bạn chấp nhận các thay đổi đó. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '7. Chấm dứt Dịch vụ',
              'content': 'Chúng tôi có quyền chấm dứt hoặc tạm ngưng quyền truy cập của bạn vào ứng dụng mà không cần báo trước. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '8. Luật Áp dụng',
              'content': 'Các điều khoản này được điều chỉnh bởi pháp luật Việt Nam. Mọi tranh chấp sẽ được giải quyết tại tòa án có thẩm quyền. 22DH113142_TRINHDINHSON'
            },
          ]
        : [
            {
              'title': '1. Acceptance of Terms',
              'content': 'By using the application, you agree to these terms. If you do not agree, please do not use the application. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '2. Lawful Use',
              'content': 'You agree to use the application for lawful purposes and in a manner that does not violate any applicable laws. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '3. User Account',
              'content': 'You are responsible for safeguarding your account information and for any activities that occur under your account. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '4. Intellectual Property',
              'content': 'All content within the application is our property and is protected by intellectual property laws. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '5. Limitation of Liability',
              'content': 'We are not liable for any damages resulting from the use of the application, unless otherwise specified. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '6. Changes to Terms',
              'content': 'We reserve the right to modify these terms at any time. Your continued use of the application signifies your acceptance of these changes. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '7. Termination of Service',
              'content': 'We may terminate or suspend your access to the application without prior notice. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '8. Governing Law',
              'content': 'These terms are governed by the laws of Vietnam. Any disputes will be resolved in a competent court. 22DH113142_TRINHDINHSON'
            },
          ];

    showDialog(
      context: context,
      builder: (context) => _buildPaperDialog(
        context: context,
        title: t('terms'),
        terms: terms,
      ),
    );
  }

  void _showPolicyDialog(BuildContext context) {
    // 8 chính sách bảo mật song ngữ
    final List<Map<String, String>> policies = _selectedLanguage == 0
        ? [
            {
              'title': '1. Thu thập Thông tin',
              'content': 'Chúng tôi thu thập thông tin cá nhân như tên và email của bạn để cung cấp dịch vụ tốt hơn. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '2. Sử dụng Thông tin',
              'content': 'Thông tin của bạn được sử dụng để cá nhân hóa trải nghiệm và gửi các thông báo quan trọng. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '3. Bảo mật Thông tin',
              'content': 'Chúng tôi áp dụng các biện pháp bảo mật hợp lý để bảo vệ thông tin của bạn khỏi truy cập trái phép. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '4. Chia sẻ Thông tin',
              'content': 'Chúng tôi không chia sẻ thông tin cá nhân của bạn với bên thứ ba mà không có sự đồng ý của bạn, trừ các trường hợp theo luật định. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '5. Quyền của bạn',
              'content': 'Bạn có quyền truy cập, chỉnh sửa hoặc xóa thông tin cá nhân của mình bất cứ lúc nào. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '6. Cookie và Công nghệ Theo dõi',
              'content': 'Ứng dụng có thể sử dụng cookie hoặc các công nghệ tương tự để cải thiện trải nghiệm người dùng. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '7. Thay đổi Chính sách',
              'content': 'Chính sách này có thể được cập nhật. Chúng tôi sẽ thông báo cho bạn về bất kỳ thay đổi quan trọng nào. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '8. Liên hệ',
              'content': 'Nếu bạn có bất kỳ câu hỏi nào về chính sách bảo mật, vui lòng liên hệ với chúng tôi qua email. 22DH113142_TRINHDINHSON'
            },
          ]
        : [
            {
              'title': '1. Information Collection',
              'content': 'We collect personal information such as your name and email to provide better services. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '2. Use of Information',
              'content': 'Your information is used to personalize your experience and send important notifications. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '3. Information Security',
              'content': 'We implement reasonable security measures to protect your information from unauthorized access. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '4. Information Sharing',
              'content': 'We do not share your personal information with third parties without your consent, except as required by law. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '5. Your Rights',
              'content': 'You have the right to access, edit, or delete your personal information at any time. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '6. Cookies and Tracking',
              'content': 'The application may use cookies or similar technologies to enhance user experience. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '7. Policy Changes',
              'content': 'This policy may be updated. We will notify you of any significant changes. 22DH113142_TRINHDINHSON'
            },
            {
              'title': '8. Contact Us',
              'content': 'If you have any questions about this privacy policy, please contact us via email. 22DH113142_TRINHDINHSON'
            },
          ];
    showDialog(
      context: context,
      builder: (context) => _buildPaperDialog(
        context: context,
        title: t('privacyPolicy'),
        terms: policies,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _isDarkMode ? AppColors.darkBackground : AppColors.lightBackground;
    final textColor = _isDarkMode ? Colors.white : Colors.black;

    return MaterialApp(
      title: 'Multi-language App',
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('vi', 'VN'),
        Locale('en', 'US'),
      ],
      home: Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text('Moodthod', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          actions: [
            IconButton(
              icon: Icon(
                _isDarkMode ? Icons.wb_sunny : Icons.nightlight_round,
                color: _isDarkMode ? Colors.white : Colors.grey,
              ),
              onPressed: () {
                setState(() {
                  _isDarkMode = !_isDarkMode;
                });
              },
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSectionHeader(t('language')),
            _buildLanguageSelector(),

            _buildSectionHeader(t('notifications')),
            _buildSettingSwitch(
              t('enableNotifications'),
              _notificationsEnabled,
              (value) => setState(() => _notificationsEnabled = value),
              Icons.notifications,
              textColor,
            ),

            _buildSectionHeader('Tính năng'),
            _buildGradientListTile(
              title: t('download'),
              icon: Icons.download,
              colors: AppColors.downloadGradient,
              onTap: () {},
            ),
            _buildGradientListTile(
              title: t('favoriteContent'),
              icon: Icons.star,
              colors: AppColors.favoriteGradient,
              onTap: () {},
            ),
            _buildGradientListTile(
              title: t('recentWatchHistory'),
              icon: Icons.history,
              colors: AppColors.recentGradient,
              onTap: () {},
            ),
            _buildGradientListTile(
              title: t('subscribeService'),
              icon: Icons.subscriptions,
              colors: AppColors.subscribeGradient,
              onTap: () {},
            ),
            _buildGradientListTile(
              title: t('manageLinkedAccount'),
              icon: Icons.link,
              colors: AppColors.manageAccountGradient,
              onTap: () {},
            ),

            _buildSectionHeader(t('privacy')),
            _buildGradientListTile(
              title: t('privacyPolicy'),
              icon: Icons.privacy_tip,
              colors: AppColors.privacyGradient,
              onTap: () => _showPolicyDialog(context),
            ),
            _buildGradientListTile(
              title: t('terms'),
              icon: Icons.description,
              colors: AppColors.termsGradient,
              onTap: () => _showTermsDialog(context),
            ),
            _buildGradientListTile(
              title: t('accountSecurity'),
              icon: Icons.security,
              colors: AppColors.accountSecurityGradient,
              onTap: () {},
            ),
            _buildGradientListTile(
              title: t('logout'),
              icon: Icons.exit_to_app,
              colors: AppColors.logoutGradient,
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  // Các widget phụ trợ
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: _isDarkMode ? Colors.white70 : Colors.blueGrey.shade800,
        ),
      ),
    );
  }

  Widget _buildSettingSwitch(String title, bool value, Function(bool) onChanged, IconData icon, Color textColor) {
    return SwitchListTile(
      title: Text(title, style: TextStyle(color: textColor)),
      value: value,
      onChanged: onChanged,
      secondary: Icon(icon, color: Colors.blue.shade400),
      activeColor: Colors.blue.shade400,
    );
  }

  Widget _buildGradientListTile({
    required String title,
    required IconData icon,
    required List<Color> colors,
    required Function() onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white70),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageSelector() {
    final textColor = _isDarkMode ? Colors.white : Colors.black;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: _isDarkMode ? Colors.grey[850] : Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButton<int>(
        value: _selectedLanguage,
        underline: const SizedBox(),
        isExpanded: true,
        dropdownColor: _isDarkMode ? Colors.grey[850] : Colors.white,
        style: TextStyle(color: textColor, fontSize: 16),
        items: [
          for (int i = 0; i < languages.length; i++)
            DropdownMenuItem(
              value: i,
              child: Text(
                '${languages[i]['flag']} ${languages[i]['name']}',
                style: TextStyle(color: textColor),
              ),
            ),
        ],
        onChanged: (value) {
          if (value != null) {
            setState(() {
              _selectedLanguage = value;
            });
          }
        },
      ),
    );
  }
}

class AppColors {
  static const darkBackground = Color(0xFF121212);
  static const lightBackground = Color(0xFFF0F0F0);
  static const downloadGradient = [Color(0xFF3366FF), Color(0xFF00CCFF)];
  static const favoriteGradient = [Color(0xFFFFB74D), Color(0xFFFF8A65)];
  static const recentGradient = [Color(0xFF8E2DE2), Color(0xFF4A00E0)];
  static const subscribeGradient = [Color(0xFFD43152), Color(0xFFF9665E)];
  static const manageAccountGradient = [Color(0xFF4DB6AC), Color(0xFF80CBC4)];
  static const privacyGradient = [Color(0xFFF57C00), Color(0xFFFFA726)];
  static const termsGradient = [Color(0xFF5E35B1), Color(0xFF7E57C2)];
  static const accountSecurityGradient = [Color(0xFF00796B), Color(0xFF4CAF50)];
  static const logoutGradient = [Color(0xFFD32F2F), Color(0xFFEF5350)];
}