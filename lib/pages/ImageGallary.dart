import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ImageGalleryPage extends StatefulWidget {
  const ImageGalleryPage({super.key});

  @override
  State<ImageGalleryPage> createState() => _ImageGalleryPageState();
}

class _ImageGalleryPageState extends State<ImageGalleryPage> {
  List<Uint8List> _images = [];
  bool _isLoading = false;
  String _error = '';

  // Get appropriate host based on platform
  String _getHost() {
    if (Platform.isAndroid) return "10.0.2.2";
    if (Platform.isIOS) return "localhost";
    return "127.0.0.1"; // For desktop and physical devices
  }

  @override
  void initState() {
    super.initState();
    _testServerConnection();
  }

  Future<void> _testServerConnection() async {
    final host = _getHost();
    try {
      final response = await http.get(Uri.parse('http://$host:3000/test'));
      if (response.statusCode == 200) {
        fetchImages();
      } else {
        setState(() => _error = 'Server error: ${response.statusCode}');
      }
    } catch (e) {
      setState(() => _error = 'Connection failed: $e\n'
          'Ensure server is running at http://$host:3000');
    }
  }

  Future<void> fetchImages() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });
    
    final host = _getHost();
    try {
      final response = await http.get(Uri.parse('http://$host:3000/upload'));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final List<Uint8List> images = [];

        for (var img in data) {
          if (img['imageBase64'] != null) {
            try {
              images.add(base64Decode(img['imageBase64'] as String));
            } catch (e) {
              debugPrint("Base64 decode error: $e");
            }
          }
        }

        setState(() => _images = images);
      } else {
        final errorBody = jsonDecode(response.body);
        setState(() => _error = 'Error ${response.statusCode}: ${errorBody['error']}\n'
            'Details: ${errorBody['details'] ?? 'No details'}');
      }
    } catch (e) {
      setState(() => _error = 'Network error: $e\n'
          'Make sure:\n'
          '1. Server is running\n'
          '2. Correct IP address (current: $host)\n'
          '3. No firewall blocking port 3000');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Uploaded Images'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchImages,
            tooltip: 'Refresh Images',
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_error.isNotEmpty) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.error, size: 80, color: Colors.red),
            const SizedBox(height: 20),
            Text(
              _error,
              style: const TextStyle(fontSize: 16, color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _testServerConnection,
              child: const Text('Retry Connection'),
            )
          ],
        ),
      );
    }
    
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (_images.isEmpty) {
      return const Center(
        child: Text('No images found', style: TextStyle(fontSize: 18)),
      );
    }
    
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: _images.length,
      itemBuilder: (context, index) {
        return Image.memory(
          _images[index],
          fit: BoxFit.cover,
          errorBuilder: (ctx, err, stack) => Container(
            color: Colors.grey[300],
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.broken_image, color: Colors.red, size: 50),
                Text('Load Failed', style: TextStyle(color: Colors.red))
              ],
            ),
          ),
        );
      },
    );
  }
}