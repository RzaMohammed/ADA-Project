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
    // Live filter matches title, brand, or category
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
        title: TextField(
          controller: _controller,
          focusNode: _focusNode,
          autofocus: true,
          style: const TextStyle(color: Colors.white, fontSize: 16),
          cursorColor: Colors.white,
          decoration: InputDecoration(
            hintText: 'Search products, brands and categories...',
            hintStyle: const TextStyle(color: Colors.white70, fontSize: 14),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close, color: Colors.white70),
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
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _submitSearch(_controller.text),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: _query.isEmpty ? _buildInitialState() : _buildSuggestions(matches),
        ),
      ),
    );
  }

  Widget _buildInitialState() {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        // Recent searches
        ValueListenableBuilder<List<String>>(
          valueListenable: AppStore.instance.recentSearches,
          builder: (context, searches, _) {
            if (searches.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recent Searches',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    TextButton(
                      onPressed: () => AppStore.instance.clearRecentSearches(),
                      child: const Text('Clear all', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  children: searches.map((s) {
                    return ActionChip(
                      avatar: const Icon(Icons.history, size: 16),
                      label: Text(s),
                      onPressed: () => _submitSearch(s),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 10),
              ],
            );
          },
        ),

        // Popular searches
        const Text(
          'Popular Searches',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: popularSearches.map((term) {
            return ActionChip(
              avatar: const Icon(Icons.trending_up, size: 16, color: AppColors.accent),
              label: Text(term),
              onPressed: () => _submitSearch(term),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSuggestions(List<Product> matches) {
    if (matches.isEmpty) {
      return const EmptyState(
        icon: Icons.search_off_rounded,
        title: 'No results found',
        message: 'Try checking your spelling or use more general keywords.',
      );
    }

    return ListView.separated(
      itemCount: matches.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final p = matches[index];
        return ListTile(
          leading: const Icon(Icons.search, color: AppColors.textSecondary, size: 20),
          title: Text(
            p.name,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            'in ${p.category} • ${p.brand}',
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          trailing: const Icon(Icons.north_west, size: 14, color: AppColors.textSecondary),
          onTap: () {
            AppStore.instance.addRecentSearch(p.name);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailsScreen(product: p),
              ),
            );
          },
        );
      },
    );
  }
}
