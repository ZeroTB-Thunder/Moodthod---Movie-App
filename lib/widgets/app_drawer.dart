import 'package:flutter/material.dart';
import '../screens/login_screen.dart';
import '../screens/info_screen.dart';
import '../screens/config_screen.dart';
import '../screens/account_manager_screen.dart';
import '../screens/category_manager_screen.dart';
import '../screens/firebase_movie_form_screen.dart';

import 'package:shared_preferences/shared_preferences.dart';

class AppDrawer extends StatefulWidget {
  final Function(BuildContext)? onSignOut;
  final Map<String, dynamic>? userInfo;
  final int? selectedIndex;
  final Function(int)? onSelect;
  final BuildContext context;
  final bool showSelected;

  const AppDrawer({
    super.key,
    required this.context,
    this.userInfo,
    this.selectedIndex,
    this.onSelect,
    this.showSelected = false,
    this.onSignOut,
  });

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  Future<void> _deleteAccount(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (Route route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final userInfo = widget.userInfo;
    final selectedIndex = widget.selectedIndex;
    final onSelect = widget.onSelect;
    final showSelected = widget.showSelected;
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Colors.blue),
            currentAccountPicture: CircleAvatar(
              backgroundImage: userInfo != null
                  ? NetworkImage(userInfo!["imageUrl"])
                  : const AssetImage('assets/images/avatar.jpg')
                      as ImageProvider,
            ),
            accountName: Text(
              userInfo?['name'] ?? 'Chưa đăng nhập',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            accountEmail: Text(userInfo?['email'] ?? ''),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Home'),
            selected: showSelected && selectedIndex == 0,
            onTap: () {
              Navigator.pop(context);
              if (onSelect != null) {
                onSelect(0);
              } else {
                Navigator.pushNamed(context, '/home');
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Info'),
            selected: showSelected && selectedIndex == 2,
            onTap: () {
              Navigator.pop(context);
              if (onSelect != null) {
                onSelect(2);
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => userInfo != null
                        ? Info(
                            name: userInfo!["name"],
                            imageUrl: userInfo!["imageUrl"],
                            email: userInfo!["email"],
                            phone: userInfo!["phone"],
                            birthDate: userInfo!["birthDate"],
                          )
                        : const LoginScreen(),
                  ),
                );
              }
            },
          ),
            ListTile(
            leading: const Icon(Icons.auto_fix_high),
            title: const Text('Config'),
            selected: showSelected && selectedIndex == 3,
            onTap: () {
              Navigator.pop(context);
              if (onSelect != null) {
                onSelect(3);
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ConfigApp()),
                );
              }
            },
          ),
          
         const Divider(),

          ListTile(

            leading: const Icon(Icons.folder_open, color: Colors.orange),

            title: const Text('Quản lý danh mục'),

            onTap: () {

              Navigator.pop(context);

              Navigator.push(

                context,

                MaterialPageRoute(

                  builder: (context) => const CategoryManagerScreen(),

                ),

              );

            },

          ),

            const Divider(),

          ListTile(

            leading: const Icon(Icons.movie, color: Colors.blue),

            title: const Text('Quản lý phim'),

            onTap: () {

              Navigator.pop(context);

              Navigator.push(

                context,

                MaterialPageRoute(

                  builder: (context) => const FirebaseMovieFormScreen(),

                ),

              );

            },

          ),

          

            const Divider(),

          ListTile(

            leading: const Icon(Icons.person, color: Colors.teal),

            title: const Text('Quản lý Tài Khoản'),

            onTap: () {

              Navigator.pop(context);

              Navigator.push(

                context,

                MaterialPageRoute(

                  builder: (context) => const AccountManagerScreen(),

                ),

              );

            },

          ),
          
            const Divider(),
          ListTile(
            leading: const Icon(Icons.category, color: Colors.orange),
            title: const Text('Quản lý Tài Khoản'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AccountManagerScreen(),
                ),
              );
            },
          ),

          const Divider(),
          if (userInfo != null)
            ListTile(
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: const Text(
                'Hủy tài khoản',
                style: TextStyle(color: Colors.red),
              ),
              onTap: () => _deleteAccount(context),
            ),
          ListTile(
            leading: const Icon(Icons.exit_to_app),
            title: const Text('Thoát'),
            onTap: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('currentUser');
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (Route route) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}