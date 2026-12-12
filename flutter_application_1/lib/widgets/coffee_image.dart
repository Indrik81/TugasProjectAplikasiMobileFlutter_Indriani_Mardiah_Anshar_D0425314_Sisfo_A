import 'package:material_ui/material_ui.dart';

class CoffeeImage extends StatelessWidget {
  const CoffeeImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
  });

  final String imageUrl;
  final BoxFit fit;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: Image.network(
        imageUrl,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => Container(
          color: const Color(0xFFE9DED0),
          alignment: Alignment.center,
          child: const Icon(
            Icons.local_cafe_rounded,
            color: Color(0xFF8A6650),
            size: 42,
          ),
        ),
      ),
    );
  }
}
