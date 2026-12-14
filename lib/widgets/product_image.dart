// Widget gambar produk dengan loading dan gambar pengganti kalau gagal.
// Sekalian ada double tap favorit dengan animasi hati besar.

import 'package:flutter/material.dart';

class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.url,
    this.height,
    this.cacheWidth,
  });

  final String url;
  final double? height;
  final int? cacheWidth;

  static const Map<String, String> _headers = <String, String>{
    'User-Agent': 'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 '
        '(KHTML, like Gecko) Chrome/120.0 Mobile Safari/537.36',
    'Accept': 'image/jpeg,image/png,image/webp,image/*;q=0.8',
  };

  String get _fallbackUrl {
    final width =
        cacheWidth == null ? 1000 : (cacheWidth! * 2).clamp(168, 800).toInt();
    final params = <String, String>{
      'url': url,
      'w': '$width',
      'output': 'jpg',
      'q': '80',
    };
    if (cacheWidth != null) {
      params['h'] = '$width';
      params['fit'] = 'cover';
    }
    return Uri.https('images.weserv.nl', '/', params).toString();
  }

  Widget _placeholder() {
    return const ColoredBox(
      color: Color(0xFFF9C5D5),
      child: Center(
        child: Icon(Icons.image, color: Color(0xFFE87AA8), size: 32),
      ),
    );
  }

  Widget _loading(
    BuildContext context,
    Widget child,
    ImageChunkEvent? loadingProgress,
  ) {
    if (loadingProgress == null) return child;
    return const ColoredBox(
      color: Color(0xFFF9C5D5),
      child: Center(
        child: CircularProgressIndicator(color: Color(0xFFF7A8C4)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (url.trim().isEmpty) return _placeholder();

    return Image.network(
      url,
      height: height,
      fit: BoxFit.cover,
      cacheWidth: cacheWidth,
      headers: _headers,
      loadingBuilder: _loading,
      // Kalau gambar asli gagal, coba jalur cadangan dulu.
      errorBuilder: (context, error, stackTrace) {
        return Image.network(
          _fallbackUrl,
          height: height,
          fit: BoxFit.cover,
          cacheWidth: cacheWidth,
          headers: _headers,
          loadingBuilder: _loading,
          errorBuilder: (context, error, stackTrace) => _placeholder(),
        );
      },
    );
  }
}

/// ketuk 2x un add fav 
class DoubleTapFavoriteImage extends StatefulWidget {
  const DoubleTapFavoriteImage({
    super.key,
    required this.child,
    // Double tap gambar untuk favorit, sekalian muncul animasi hati.
    required this.onDoubleTap,
  });

  final Widget child;

  final bool Function() onDoubleTap;

  @override
  State<DoubleTapFavoriteImage> createState() => _DoubleTapFavoriteImageState();
}

class _DoubleTapFavoriteImageState extends State<DoubleTapFavoriteImage> {
  bool _showHeart = false;
  bool _added = true;

  Future<void> _handleDoubleTap() async {
    final added = widget.onDoubleTap();
    setState(() {
      _added = added;
      _showHeart = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (mounted) setState(() => _showHeart = false);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTap: _handleDoubleTap,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          widget.child,
          AnimatedScale(
            scale: _showHeart ? 1 : 0.4,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            child: AnimatedOpacity(
              opacity: _showHeart ? 1 : 0,
              duration: const Duration(milliseconds: 180),
              child: Icon(
                _added ? Icons.favorite : Icons.favorite_border,
                size: 96,
                color: const Color(0xFFE87AA8),
                shadows: const <Shadow>[
                  Shadow(color: Colors.black38, blurRadius: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
