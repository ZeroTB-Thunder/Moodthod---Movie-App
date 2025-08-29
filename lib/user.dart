import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import 'user_database_helper.dart';

class AccountInfoPage extends StatefulWidget {
  const AccountInfoPage({super.key});

  @override
  State<AccountInfoPage> createState() => _AccountInfoPageState();
}

class _AccountInfoPageState extends State<AccountInfoPage> {
  final _formKey = GlobalKey<FormState>();
  final AccountDBHelper _dbHelper = AccountDBHelper.instance;
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  // Controllers
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _dobController;
  late TextEditingController _phoneController;
  late TextEditingController _passwordController;
  late TextEditingController _confirmPasswordController;

  bool _isProcessingImage = false;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _loadAccountData();
  }

  void _initializeControllers() {
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _dobController = TextEditingController();
    _phoneController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
  }

  Future<void> _loadAccountData() async {
    try {
      final accountData = await _dbHelper.getAccountInfo();
      
      if (accountData.isNotEmpty) {
        setState(() {
          _nameController.text = accountData[AccountDBHelper.columnName] ?? '';
          _emailController.text = accountData[AccountDBHelper.columnEmail] ?? '';
          _dobController.text = accountData[AccountDBHelper.columnDob] ?? '';
          _phoneController.text = accountData[AccountDBHelper.columnPhone] ?? '';
          
          final imagePath = accountData[AccountDBHelper.columnProfileImagePath];
          if (imagePath != null && File(imagePath).existsSync()) {
            _profileImage = File(imagePath);
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading account data: $e');
      _showSnackBar('Lỗi khi tải dữ liệu tài khoản');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _pickImage() async {
    if (_isProcessingImage) return;
    
    setState(() => _isProcessingImage = true);
    
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1800,
        maxHeight: 1800,
      );

      if (pickedFile != null) {
        await _cropImage(pickedFile.path);
      }
    } catch (e) {
      _showSnackBar('Lỗi khi chọn ảnh: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _isProcessingImage = false);
      }
    }
  }

  Future<void> _cropImage(String filePath) async {
    try {
      final croppedFile = await ImageCropper().cropImage(
        sourcePath: filePath,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        compressQuality: 80,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Cắt ảnh',
            toolbarColor: Colors.deepOrange,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: true,
          ),
          IOSUiSettings(
            title: 'Cắt ảnh',
            aspectRatioLockEnabled: true,
            aspectRatioPickerButtonHidden: true,
          ),
        ],
      );

      if (croppedFile != null) {
        await _saveProfileImage(File(croppedFile.path));
      }
    } catch (e) {
      _showSnackBar('Lỗi khi cắt ảnh: ${e.toString()}');
    }
  }

  Future<void> _saveProfileImage(File image) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'profile_picture_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedImage = await image.copy('${directory.path}/$fileName');
      
      await _dbHelper.updateProfileImage(savedImage.path);
      
      setState(() {
        _profileImage = savedImage;
      });
      
      _showSnackBar('Đã cập nhật ảnh đại diện', isError: false);
    } catch (e) {
      _showSnackBar('Lỗi khi lưu ảnh: ${e.toString()}');
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    
    if (picked != null) {
      setState(() {
        _dobController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  Future<void> _saveAccountInfo() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);
      
      try {
        // Create a map with only the changed fields
        final Map<String, dynamic> updateData = {};

        // Check each field and add to updateData if changed
        final currentData = await _dbHelper.getAccountInfo();
        
        if (_nameController.text != (currentData[AccountDBHelper.columnName] ?? '')) {
          updateData[AccountDBHelper.columnName] = _nameController.text;
        }
        
        if (_emailController.text != (currentData[AccountDBHelper.columnEmail] ?? '')) {
          updateData[AccountDBHelper.columnEmail] = _emailController.text;
        }
        
        if (_dobController.text != (currentData[AccountDBHelper.columnDob] ?? '')) {
          updateData[AccountDBHelper.columnDob] = _dobController.text;
        }
        
        if (_phoneController.text != (currentData[AccountDBHelper.columnPhone] ?? '')) {
          updateData[AccountDBHelper.columnPhone] = _phoneController.text;
        }
        
        // Only update password if it's not empty and different from current
        if (_passwordController.text.isNotEmpty && 
            _passwordController.text != (currentData[AccountDBHelper.columnPassword] ?? '')) {
          updateData[AccountDBHelper.columnPassword] = _passwordController.text;
        }

        // Only proceed with update if there are changes
        if (updateData.isNotEmpty) {
          final rowsUpdated = await _dbHelper.updateAccountInfo(updateData);
          
          if (rowsUpdated > 0) {
            _showSnackBar('Đã lưu thông tin thành công', isError: false);
            // Clear password fields after successful save
            _passwordController.clear();
            _confirmPasswordController.clear();
          } else {
            _showSnackBar('Không có thông tin nào thay đổi');
          }
        } else {
          _showSnackBar('Không có thông tin nào thay đổi');
        }
      } catch (e) {
        _showSnackBar('Lỗi khi lưu thông tin: ${e.toString()}');
        debugPrint('Error saving account info: $e');
      } finally {
        if (mounted) {
          setState(() => _isSaving = false);
        }
      }
    }
  }

  void _showSnackBar(String message, {bool isError = true}) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red : Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _dobController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color.fromRGBO(34, 34, 34, 1),
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color.fromRGBO(34, 34, 34, 1),
      appBar: AppBar(
        title: const Text(
          'Moodthod',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.blueGrey,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.blueGrey),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Account Information Section
              _buildAccountInfoSection(),
              const SizedBox(height: 24),
              // Personal Information Section
              _buildPersonalInfoSection(),
              const SizedBox(height: 24),
              _buildSaveButton(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildAccountInfoSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[950],
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'THÔNG TIN TÀI KHOẢN',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Ngày đăng ký: 01/06/2025',
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
                const SizedBox(height: 4),
                _buildMembershipLevel(),
                const SizedBox(height: 4),
                const Text(
                  'Thời gian hiệu lực: 30 ngày',
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ],
            ),
          ),
          _buildProfileAvatar(),
        ],
      ),
    );
  }

  Widget _buildMembershipLevel() {
    return Row(
      children: [
        const Text(
          'Cấp độ thành viên: ',
          style: TextStyle(fontSize: 18, color: Colors.white),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Colors.orange, Colors.deepOrange],
            ),
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Text(
            'Đồng',
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileAvatar() {
    return Stack(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.blueGrey[800],
            border: Border.all(
              color: Colors.blueGrey,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipOval(
            child: _profileImage != null
                ? Image.file(_profileImage!, fit: BoxFit.cover)
                : const Icon(
                    Icons.person,
                    size: 40,
                    color: Colors.white,
                  ),
          ),
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: GestureDetector(
            onTap: _pickImage,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.blueAccent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: 2,
                ),
              ),
              padding: const EdgeInsets.all(4),
              child: const Icon(
                Icons.camera_alt,
                size: 16,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalInfoSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[950],
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildEditableInfoSection(
            'Họ và tên',
            _nameController,
            validator: (value) => value?.isEmpty ?? true ? 'Vui lòng nhập họ và tên' : null,
          ),
          _buildEditableInfoSection(
            'Email',
            _emailController,
            validator: (value) {
              if (value?.isEmpty ?? true) return 'Vui lòng nhập email';
              if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value!)) {
                return 'Email không hợp lệ';
              }
              return null;
            },
          ),
          _buildDateField('Ngày sinh', _dobController),
          _buildEditableInfoSection(
            'Số điện thoại',
            _phoneController,
            validator: (value) {
              if (value?.isEmpty ?? true) return 'Vui lòng nhập số điện thoại';
              if (!RegExp(r'^[0-9]{10,15}$').hasMatch(value!)) {
                return 'Số điện thoại không hợp lệ';
              }
              return null;
            },
          ),
          _buildEditableInfoSection(
            'Mật khẩu',
            _passwordController,
            isPassword: true,
            validator: (value) {
              if (value!.isNotEmpty && value.length < 6) {
                return 'Mật khẩu phải có ít nhất 6 ký tự';
              }
              return null;
            },
          ),
          _buildEditableInfoSection(
            'Xác nhận mật khẩu',
            _confirmPasswordController,
            isPassword: true,
            validator: (value) {
              if (_passwordController.text.isNotEmpty && value != _passwordController.text) {
                return 'Mật khẩu không khớp';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEditableInfoSection(
    String label,
    TextEditingController controller, {
    bool isPassword = false,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          TextFormField(
            controller: controller,
            obscureText: isPassword,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[300],
            ),
            validator: validator,
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              border: InputBorder.none,
              suffixIcon: IconButton(
                icon: const Icon(Icons.edit, size: 20, color: Colors.blueGrey),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => _buildEditDialog(label, controller, isPassword),
                  );
                },
              ),
            ),
          ),
          const Divider(
            height: 16,
            thickness: 1,
            color: Colors.blueGrey,
          ),
        ],
      ),
    );
  }

  Widget _buildDateField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: () => _selectDate(context),
            child: AbsorbPointer(
              child: TextFormField(
                controller: controller,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[300],
                ),
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  border: InputBorder.none,
                  suffixIcon: const Icon(Icons.calendar_today, size: 20, color: Colors.blueGrey),
                ),
              ),
            ),
          ),
          const Divider(
            height: 16,
            thickness: 1,
            color: Colors.blueGrey,
          ),
        ],
      ),
    );
  }

  Widget _buildEditDialog(String label, TextEditingController controller, bool isPassword) {
    final dialogController = TextEditingController(text: controller.text);
    
    return AlertDialog(
      backgroundColor: Colors.grey[900],
      title: Text(
        'Chỉnh sửa $label',
        style: const TextStyle(color: Colors.white),
      ),
      content: TextFormField(
        controller: dialogController,
        obscureText: isPassword,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.blueGrey.shade400),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.blueAccent),
          ),
        ),
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('HỦY', style: TextStyle(color: Colors.white)),
        ),
        TextButton(
          onPressed: () {
            setState(() {
              controller.text = dialogController.text;
            });
            Navigator.pop(context);
          },
          child: const Text('LƯU', style: TextStyle(color: Colors.blueAccent)),
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blueAccent[400],
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          elevation: 4,
        ),
        onPressed: _isSaving ? null : _saveAccountInfo,
        child: _isSaving
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Text(
                'Lưu thông tin',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.blueGrey[800],
      selectedFontSize: 14,
      unselectedFontSize: 14,
      iconSize: 32,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Trang chủ',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.search),
          label: 'Tìm kiếm',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.more_horiz),
          label: 'Mở rộng',
        ),
      ],
      currentIndex: 2,
      selectedItemColor: Colors.blue[200],
      unselectedItemColor: Colors.grey[400],
    );
  }
}