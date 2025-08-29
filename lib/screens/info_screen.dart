import 'package:flutter/material.dart';
import 'package:demo1/app_colors.dart';

class Info extends StatelessWidget {
  final String name;      
  final String imageUrl;  
  final String email;     
  final String phone;     
  final String birthDate; 

  const Info({
    super.key,
    required this.name,
    required this.imageUrl,
    required this.email,
    required this.phone,
    required this.birthDate,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, 
      body: Container(
        height: MediaQuery.of(context).size.height,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    if (imageUrl.isNotEmpty)
                      ClipOval(
                        child: Image.network(
                          imageUrl,
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.person_outline,
                              color: Colors.white70,
                              size: 100,
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 16),
                    Text(
                      'Xin chào, $name!',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white, 
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildInfoCard('Email', email),
              _buildInfoCard('Số điện thoại', phone),
              _buildInfoCard('Ngày sinh', birthDate),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(String label, String value) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      elevation: 2, 
      color: const Color(0xFF1E1E1E), 
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10), 
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 120,
              child: Text(
                '$label:',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.white70, 
                ),
              ),
            ),
            Expanded(
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppColors {

  static const Color backgroundColor = Colors.black;
  static const Color cardColor = Color(0xFF1E1E1E);
  static const Color textColor = Colors.white;
}