import 'package:flutter/material.dart';
import 'package:demo1/data/firebase_database_helper.dart';
import '../widgets/app_drawer.dart';
import 'package:uuid/uuid.dart';

class AccountManagerScreen extends StatefulWidget {
  const AccountManagerScreen({super.key});

  @override
  State<AccountManagerScreen> createState() => _AccountManagerScreenState();
}

class _AccountManagerScreenState extends State<AccountManagerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _rankController = TextEditingController();
  final _roleController = TextEditingController();

  String? _editingId;
  List<Map<String, dynamic>> _accounts = [];

  final FirebaseDatabaseHelper _dbHelper = FirebaseDatabaseHelper();

  @override
  void initState() {
    super.initState();
    _loadAccounts();
  }

  Future<void> _loadAccounts() async {
    final data = await _dbHelper.getAccounts();
    setState(() {
      _accounts = data;
    });
  }

  void _clearForm() {
    setState(() {
      _editingId = null;
      _emailController.clear();
      _usernameController.clear();
      _rankController.clear();
      _roleController.clear();
    });
  }

  Future<void> _saveAccount() async {
    if (_formKey.currentState!.validate()) {
      final accountData = {
        'email': _emailController.text,
        'username': _usernameController.text,
        'rank': _rankController.text,
        'role': _roleController.text,
        'birthday': '',
      };

      try {
        if (_editingId == null) {
          await _dbHelper.insertAccount(accountData);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã thêm tài khoản thành công!')),
          );
        } else {
          await _dbHelper.updateAccount(_editingId!, accountData);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã cập nhật tài khoản thành công!')),
          );
        }
        await _loadAccounts();
        _clearForm();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e')),
        );
      }
    }
  }

  void _editAccount(Map<String, dynamic> account) {
    if (account['role'] == 'test') {
      setState(() {
        _editingId = account['id'];
        _emailController.text = account['email'] ?? '';
        _usernameController.text = account['username'] ?? '';
        _rankController.text = account['rank'] ?? '';
        _roleController.text = account['role'] ?? '';
      });
    }
  }

  Future<void> _deleteAccount(String accountId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc chắn muốn xóa tài khoản này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _dbHelper.deleteAccount(accountId);
        _loadAccounts();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã xóa tài khoản thành công!')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi khi xóa tài khoản: $e')),
        );
      }
    }
  }

  Future<void> _addTestAccount() async {
    const uuid = Uuid();
    final newId = uuid.v4();
    final accountData = {
      'birthday': '',
      'email': 'testuser$newId@test.com',
      'rank': 'silver',
      'role': 'test',
      'username': 'Test User',
    };
    try {
      await _dbHelper.insertAccount(accountData);
      await _loadAccounts();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã thêm tài khoản test thành công!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi khi thêm tài khoản: $e')),
      );
    }
  }

  Future<void> _deleteTestAccounts() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc chắn muốn xóa tất cả tài khoản có role là "test"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _dbHelper.deleteAccountsByRole('test');
        await _loadAccounts();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã xóa các tài khoản test thành công!')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi khi xóa tài khoản: $e')),
        );
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text('Quản lý Tài khoản'),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
      ),
      drawer: AppDrawer(
        context: context,
        userInfo: null,
        selectedIndex: null,
        showSelected: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(0),
                side: BorderSide(color: Colors.grey.shade300),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _editingId == null ? 'Thêm tài khoản mới' : 'Sửa tài khoản',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _emailController,
                        decoration: InputDecoration(
                          labelText: 'Email',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(0)),
                          prefixIcon: Icon(Icons.email, color: Colors.grey.shade600),
                        ),
                        validator: (value) => value == null || value.isEmpty ? 'Nhập email' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _usernameController,
                        decoration: InputDecoration(
                          labelText: 'Tên người dùng',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(0)),
                          prefixIcon: Icon(Icons.person, color: Colors.grey.shade600),
                        ),
                        validator: (value) => value == null || value.isEmpty ? 'Nhập tên người dùng' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _rankController,
                        decoration: InputDecoration(
                          labelText: 'Hạng (rank)',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(0)),
                          prefixIcon: Icon(Icons.star, color: Colors.grey.shade600),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _roleController,
                        readOnly: _editingId != null,
                        decoration: InputDecoration(
                          labelText: 'Quyền (role)',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(0)),
                          prefixIcon: Icon(Icons.work, color: Colors.grey.shade600),
                        ),
                        validator: (value) => value == null || value.isEmpty ? 'Nhập role' : null,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (_editingId != null)
                            TextButton.icon(
                              onPressed: _clearForm,
                              icon: const Icon(Icons.cancel, color: Colors.grey),
                              label: const Text('Hủy', style: TextStyle(color: Colors.grey)),
                            ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: _saveAccount,
                            icon: Icon(
                              _editingId == null ? Icons.add : Icons.save,
                            ),
                            label: Text(_editingId == null ? 'Thêm' : 'Lưu'),
                            style: ElevatedButton.styleFrom(
                              elevation: 0,
                              backgroundColor: Colors.blue.shade600,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(0),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Thao tác nhanh',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _addTestAccount,
                    icon: const Icon(Icons.person_add),
                    label: const Text('Thêm tài khoản Test'),
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: Colors.blue.shade600,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _deleteTestAccounts,
                    icon: const Icon(Icons.person_remove),
                    label: const Text('Xóa tất cả Test'),
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: Colors.red.shade600,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Icon(Icons.list, color: Colors.blue.shade600),
                const SizedBox(width: 8),
                Text(
                  'Danh sách Tài khoản (${_accounts.length})',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _accounts.isEmpty
                ? const Card(
                    elevation: 0,
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Center(child: Text('Chưa có tài khoản nào.')),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _accounts.length,
                    itemBuilder: (context, index) {
                      final account = _accounts[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(0),
                          side: BorderSide(color: Colors.grey.shade200),
                        ),
                        child: ListTile(
                          leading: Container(
                            width: 50,
                            height: 50,
                            color: account['role'] == 'admin' ? Colors.red.shade100 : Colors.blue.shade100,
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.person,
                              size: 30,
                              color: account['role'] == 'admin' ? Colors.red.shade600 : Colors.blue.shade600,
                            ),
                          ),
                          title: Text(
                            account['username'] ?? '',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Email: ${account['email']}',
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                              Text(
                                'Role: ${account['role']}',
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                              Text(
                                'Rank: ${account['rank']}',
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                          trailing: account['role'] == 'test'
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: Icon(Icons.edit, color: Colors.blue.shade600),
                                      onPressed: () => _editAccount(account),
                                      tooltip: 'Sửa',
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () => _deleteAccount(account['id']),
                                      tooltip: 'Xóa',
                                    ),
                                  ],
                                )
                              : null,
                        ),
                      );
                    },
                  ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}