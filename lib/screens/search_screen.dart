import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../state/app_store.dart';
import '../models/product.dart';
import '../data/products.dart';
import '../widgets/empty_state.dart';
import 'product_list_screen.dart';
import 'product_details_screen.dart';

/// Interactive search experience with instant autocomplete, recent search history,
/// and popular suggestions chips.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String _query = '';

  static const List<String> popularSearches = [
    'phone',
    'laptop',
    'shoes',
    'watch',
    'sunglasses',
    'shirt',
  ];

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submitSearch(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    AppStore.instance.addRecentSearch(trimmed);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ProductListScreen(searchQuery: trimmed),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final matches = _query.isEmpty
        ? <Product>[]
        : sampleProducts.where((p) {
            final q = _query.toLowerCase();
            return p.name.toLowerCase().contains(q) ||
                p.brand.toLowerCase().contains(q) ||
                p.category.toLowerCase().contains(q);
          }).toList();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Container(
          height: 40,
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
            color: AppColors.inputFill,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: AppColors.divider),
          ),
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            autofocus: true,
            style: const TextStyle(color: AppColors.ink, fontSize: 14),
            cursorColor: AppColors.accent,
            decoration: InputDecoration(
              hintText: 'Search products, brands...',
              hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close, size: 18, color: AppColors.textSecondary),
                      onPressed: () {
                        _controller.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
            ),
            onChanged: (val) => setState(() => _query = val),
            onSubmitted: _submitSearch,
            textInputAction: TextInputAction.search,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.ink),
            onPressed: () => _submitSearch(_controller.text),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: _query.isEmpty ? _buildDiscoveryView() : _buildResultsView(matches),
        ),
      ),
    );
  }

  Widget _buildDiscoveryView() {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        ValueListenableBuilder<List<String>>(
          valueListenable: AppStore.instance.recentSearches,
          builder: (context, recents, _) {
            if (recents.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Recent Searches', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.ink)),
                    TextButton(
                      onPressed: () => AppStore.instance.clearRecentSearches(),
                      child: const Text('Clear All', style: TextStyle(fontSize: 12, color: AppColors.accent)),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: recents.map((s) {
                    return ActionChip(
                      avatar: const Icon(Icons.history, size: 16, color: AppColors.textSecondary),
                      label: Text(s),
                      backgroundColor: AppColors.imageTile,
                      side: const BorderSide(color: AppColors.divider),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                      onPressed: () => _submitSearch(s),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
              ],
            );
          },
        ),
        const Text('Popular Searches', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.ink)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: popularSearches.map((s) {
            return ActionChip(
              avatar: const Icon(Icons.trending_up, size: 16, color: AppColors.accent),
              label: Text(s),
              backgroundColor: AppColors.surface,
              side: const BorderSide(color: AppColors.divider),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
              onPressed: () => _submitSearch(s),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildResultsView(List<Product> matches) {
    if (matches.isEmpty) {
      return EmptyState(
        icon: Icons.search_off_rounded,
        title: 'No products found',
        message: 'No results for "$_query". Try another keyword.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: matches.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final p = matches[index];
        return ListTile(
          leading: const Icon(Icons.search, color: AppColors.textSecondary),
          title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text('${p.brand} • in ${p.category}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          trailing: const Icon(Icons.north_west, size: 16, color: AppColors.textSecondary),
          onTap: () {
            AppStore.instance.addRecentSearch(_query);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ProductDetailsScreen(product: p)),
            );
          },
        );
      },
    );
  }
}
