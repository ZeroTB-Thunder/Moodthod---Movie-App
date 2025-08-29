// File: lib/screens/firebase_movie_form_screen.dart
import 'package:flutter/material.dart';

import '../data/firebase_helper.dart';
import '../widgets/app_drawer.dart';

class FirebaseMovieFormScreen extends StatefulWidget {
  const FirebaseMovieFormScreen({super.key});

  @override
  State<FirebaseMovieFormScreen> createState() => _FirebaseMovieFormScreenState();
}

class _FirebaseMovieFormScreenState extends State<FirebaseMovieFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _movieNameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _authorController = TextEditingController();
  final TextEditingController _actorsController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();
  final TextEditingController _episodesController = TextEditingController();
  final TextEditingController _linkController = TextEditingController();
  final TextEditingController _releaseDateController = TextEditingController();
  final TextEditingController _imageUrlController = TextEditingController();

  List<Map<String, dynamic>> _categories = [];
  String? _selectedCategoryId;
  bool _isLoading = true;
  List<Map<String, dynamic>> _movies = [];
  bool _isEditing = false;
  String? _editingMovieId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _movieNameController.dispose();
    _descriptionController.dispose();
    _authorController.dispose();
    _actorsController.dispose();
    _durationController.dispose();
    _episodesController.dispose();
    _linkController.dispose();
    _releaseDateController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final categoriesData = await FirebaseHelper().getCategories();
      final moviesData = await FirebaseHelper().getMovies();
      setState(() {
        _categories = categoriesData;
        _movies = moviesData;
        _isLoading = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi khi tải dữ liệu: $e')),
      );
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveMovie() async {
    if (_formKey.currentState!.validate()) {
      final movieData = {
        'categoryId': _selectedCategoryId,
        'movieName': _movieNameController.text,
        'description': _descriptionController.text,
        'author': _authorController.text,
        'actors': _actorsController.text,
        'duration': int.tryParse(_durationController.text) ?? 0,
        'episodes': int.tryParse(_episodesController.text) ?? 0,
        'link': _linkController.text,
        'imageUrl': _imageUrlController.text,
        'releaseDate': _releaseDateController.text,
      };

      try {
        if (_isEditing) {
          await FirebaseHelper().updateMovie(_editingMovieId!, movieData);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cập nhật phim thành công!')),
          );
        } else {
          await FirebaseHelper().insertMovie(movieData);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Thêm phim thành công!')),
          );
        }
        _resetForm();
        _loadData();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi khi lưu phim: $e')),
        );
      }
    }
  }

  void _resetForm() {
    _formKey.currentState!.reset();
    setState(() {
      _selectedCategoryId = null;
      _isEditing = false;
      _editingMovieId = null;
      _movieNameController.clear();
      _descriptionController.clear();
      _authorController.clear();
      _actorsController.clear();
      _durationController.clear();
      _episodesController.clear();
      _linkController.clear();
      _releaseDateController.clear();
      _imageUrlController.clear();
    });
  }

  void _editMovie(Map<String, dynamic> movie) {
    setState(() {
      _isEditing = true;
      _editingMovieId = movie['id'];
      _movieNameController.text = movie['movieName'] ?? '';
      _descriptionController.text = movie['description'] ?? '';
      _authorController.text = movie['author'] ?? '';
      _actorsController.text = movie['actors'] ?? '';
      _durationController.text = movie['duration']?.toString() ?? '';
      _episodesController.text = movie['episodes']?.toString() ?? '';
      _linkController.text = movie['link'] ?? '';
      _imageUrlController.text = movie['imageUrl'] ?? '';
      _releaseDateController.text = movie['releaseDate'] ?? '';
      _selectedCategoryId = movie['categoryId'];
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeIn,
      );
    });
  }

  Future<void> _deleteMovie(String movieId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc chắn muốn xóa bộ phim này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await FirebaseHelper().deleteMovie(movieId);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã xóa phim thành công!')),
        );
        _loadData();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi khi xóa phim: $e')),
        );
      }
    }
  }

  String _getCategoryName(String? categoryId) {
    if (categoryId == null) return 'Không có danh mục';
    final category = _categories.firstWhere(
      (cat) => cat['id'] == categoryId,
      orElse: () => {'categoryName': 'Không xác định'},
    );
    return category['categoryName'] ?? 'Không xác định';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Sửa Phim' : 'Thêm Phim mới'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: 'Làm mới dữ liệu',
          ),
        ],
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
          children: <Widget>[
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  TextFormField(
                    controller: _movieNameController,
                    decoration: const InputDecoration(
                      labelText: 'Tên bộ phim',
                      border: OutlineInputBorder(), // Viền hình chữ nhật vuông góc
                      contentPadding: EdgeInsets.symmetric(horizontal: 10), // Padding cách lề trái phải
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Vui lòng nhập tên bộ phim';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : DropdownButtonFormField<String>(
                          value: _selectedCategoryId,
                          decoration: const InputDecoration(
                            labelText: 'Danh mục',
                            border: OutlineInputBorder(), // Viền hình chữ nhật vuông góc
                            contentPadding: EdgeInsets.symmetric(horizontal: 10), // Padding cách lề trái phải
                          ),
                          items: _categories.map((category) {
                            final categoryId = category['id'] as String?;
                            final categoryName = category['categoryName'] as String?;
                            return DropdownMenuItem<String>(
                              value: categoryId,
                              child: Text(categoryName ?? 'Không xác định'),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            setState(() {
                              _selectedCategoryId = newValue;
                            });
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Vui lòng chọn một danh mục';
                            }
                            return null;
                          },
                        ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Mô tả bộ phim',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _authorController,
                    decoration: const InputDecoration(
                      labelText: 'Tác giả',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 10),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _actorsController,
                    decoration: const InputDecoration(
                      labelText: 'Diễn viên nổi bật (cách nhau bởi dấu phẩy)',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 10),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _durationController,
                    decoration: const InputDecoration(
                      labelText: 'Thời lượng phim (phút)',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 10),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value != null && value.isNotEmpty && int.tryParse(value) == null) {
                        return 'Vui lòng nhập một số hợp lệ';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _episodesController,
                    decoration: const InputDecoration(
                      labelText: 'Số tập phim',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 10),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value != null && value.isNotEmpty && int.tryParse(value) == null) {
                        return 'Vui lòng nhập một số hợp lệ';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _linkController,
                    decoration: const InputDecoration(
                      labelText: 'Link phim',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 10),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Vui lòng nhập link phim';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _imageUrlController,
                    decoration: const InputDecoration(
                      labelText: 'Link ảnh phim',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 10),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _releaseDateController,
                    decoration: const InputDecoration(
                      labelText: 'Ngày ra mắt (YYYY-MM-DD)',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 10),
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _saveMovie,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: Text(_isEditing ? 'Cập nhật Phim' : 'Lưu Phim'),
                  ),
                  if (_isEditing)
                    TextButton(
                      onPressed: _resetForm,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.grey,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      child: const Text('Hủy'),
                    ),
                ],
              ),
            ),
            const Divider(height: 48, thickness: 1),
            Text(
              'Danh sách phim có sẵn (${_movies.length})',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _movies.isEmpty
                    ? const Center(child: Text('Chưa có phim nào.'))
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _movies.length,
                        itemBuilder: (context, index) {
                          final movie = _movies[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            elevation: 0, // Bỏ đổ bóng
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.zero, // Viền vuông góc
                              side: BorderSide(color: Colors.grey, width: 1), // Thêm viền để dễ nhìn
                            ),
                            child: ListTile(
                              leading: movie['imageUrl'] != null && movie['imageUrl'] != ''
                                  ? Image.network(
                                      movie['imageUrl'],
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.movie, size: 40),
                                    )
                                  : const Icon(Icons.movie, size: 40),
                              title: Text(movie['movieName'] ?? 'Không có tên'),
                              subtitle: Text(
                                'Tác giả: ${movie['author'] ?? 'Không rõ'}\nDanh mục: ${_getCategoryName(movie['categoryId'])}',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.blue),
                                    onPressed: () => _editMovie(movie),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _deleteMovie(movie['id']),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ],
        ),
      ),
    );
  }
}