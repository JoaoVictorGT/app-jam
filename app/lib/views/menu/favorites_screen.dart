import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/favorite_model.dart';
import '../../services/favorite_service.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  bool _isLoading = true;
  bool _hasError = false;
  List<FavoriteModel> _favorites = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final favorites = await context.read<FavoriteService>().fetchMine();
      if (!mounted) return;
      setState(() => _favorites = favorites);
    } catch (_) {
      if (!mounted) return;
      setState(() => _hasError = true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _remove(FavoriteModel favorite) async {
    final previous = _favorites;
    setState(() => _favorites = _favorites.where((f) => f.id != favorite.id).toList());
    try {
      await context.read<FavoriteService>().remove(favorite.id);
    } catch (_) {
      if (mounted) setState(() => _favorites = previous);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.favoritesTitle)),
      body: SafeArea(child: RefreshIndicator(onRefresh: _load, child: _buildBody(l10n))),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_isLoading && _favorites.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_hasError && _favorites.isEmpty) {
      return _emptyState(l10n.commonGenericError);
    }

    if (_favorites.isEmpty) {
      return _emptyState(l10n.favoritesEmpty);
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _favorites.length,
      itemBuilder: (context, index) {
        final favorite = _favorites[index];
        return ListTile(
          leading: const Icon(Icons.place_outlined),
          title: Text(favorite.placeName),
          trailing: IconButton(
            tooltip: l10n.placeUnfavoriteTooltip,
            icon: const Icon(Icons.favorite, color: Colors.redAccent),
            onPressed: () => _remove(favorite),
          ),
        );
      },
    );
  }

  Widget _emptyState(String message) {
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 96, horizontal: 24),
          child: Center(child: Text(message, textAlign: TextAlign.center)),
        ),
      ],
    );
  }
}
