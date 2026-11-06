import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'product_image.dart';

/// Interactive gallery with main swipeable image and thumbnail strip
class ProductGallery extends StatefulWidget {
  final List<String> images;
  final int productId;

  const ProductGallery({
    super.key,
    required this.images,
    required this.productId,
  });

  @override
  State<ProductGallery> createState() => _ProductGalleryState();
}

class _ProductGalleryState extends State<ProductGallery> {
  int _currentIndex = 0;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _selectImage(int index) {
    setState(() => _currentIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final imgs = widget.images.isNotEmpty ? widget.images : [''];

    return Column(
      children: [
        // Main view
        Container(
          height: 320,
          color: AppColors.imageTile,
          child: Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                itemCount: imgs.length,
                onPageChanged: (i) => setState(() => _currentIndex = i),
                itemBuilder: (context, index) {
                  final img = imgs[index];
                  return index == 0
                      ? Hero(
                          tag: 'product-hero-${widget.productId}',
                          child: ProductImage(imageUrl: img, fit: BoxFit.contain),
                        )
                      : ProductImage(imageUrl: img, fit: BoxFit.contain);
                },
              ),
              if (imgs.length > 1)
                Positioned(
                  bottom: 12,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      imgs.length,
                      (i) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: _currentIndex == i ? 16 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: _currentIndex == i ? AppColors.accent : Colors.black26,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        // Thumbnails
        if (imgs.length > 1)
          Container(
            height: 64,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              itemCount: imgs.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final isSelected = _currentIndex == index;
                return GestureDetector(
                  onTap: () => _selectImage(index),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.imageTile,
                      borderRadius: BorderRadius.circular(AppRadius.input),
                      border: Border.all(
                        color: isSelected ? AppColors.accent : AppColors.divider,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    padding: const EdgeInsets.all(2),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.input - 2),
                      child: ProductImage(imageUrl: imgs[index], fit: BoxFit.contain),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
