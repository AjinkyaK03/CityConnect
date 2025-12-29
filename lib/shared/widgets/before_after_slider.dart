import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class BeforeAfterSlider extends StatefulWidget {
  final String beforeImage;
  final String afterImage;

  const BeforeAfterSlider({
    super.key,
    required this.beforeImage,
    required this.afterImage,
  });

  @override
  State<BeforeAfterSlider> createState() => _BeforeAfterSliderState();
}

class _BeforeAfterSliderState extends State<BeforeAfterSlider> {
  double _sliderPosition = 0.5;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = width * 0.75; // 4:3 Aspect Ratio

        return GestureDetector(
          onHorizontalDragUpdate: (details) {
            setState(() {
              _sliderPosition += details.delta.dx / width;
              _sliderPosition = _sliderPosition.clamp(0.0, 1.0);
            });
          },
          child: SizedBox(
            width: width,
            height: height,
            child: Stack(
              children: [
                // Before Image (Bottom Layer)
                SizedBox(
                  width: width,
                  height: height,
                  child: CachedNetworkImage(
                    imageUrl: widget.beforeImage,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(color: Colors.grey[300]),
                    errorWidget: (context, url, error) => const Icon(Icons.error),
                  ),
                ),
                // After Image (Top Layer - Clipped)
                ClipRect(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    widthFactor: _sliderPosition,
                    child: SizedBox(
                      width: width,
                      height: height,
                      child: CachedNetworkImage(
                        imageUrl: widget.afterImage,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(color: Colors.grey[300]),
                        errorWidget: (context, url, error) => const Icon(Icons.error),
                      ),
                    ),
                  ),
                ),
                // Slider Handle
                Positioned(
                  left: (width * _sliderPosition) - 1.5, // Center the line
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 3,
                    color: Colors.white,
                  ),
                ),
                Positioned(
                  left: (width * _sliderPosition) - 16, // Center the circle
                  top: (height / 2) - 16,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.compare_arrows, size: 20, color: Colors.black),
                  ),
                ),
                // Labels
                Positioned(
                  bottom: 10,
                  left: 10,
                  child: Opacity(
                    opacity: _sliderPosition > 0.1 ? 1.0 : 0.0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text('AFTER', style: TextStyle(color: Colors.white, fontSize: 12)),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 10,
                  right: 10,
                  child: Opacity(
                    opacity: _sliderPosition < 0.9 ? 1.0 : 0.0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text('BEFORE', style: TextStyle(color: Colors.white, fontSize: 12)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
