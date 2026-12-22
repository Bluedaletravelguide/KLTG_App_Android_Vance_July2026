import 'dart:convert';
import 'package:kltheguide/services/interstitial_ad_manager.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:kltheguide/core/cache/app_image_cache.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/data/models/place.dart';
import 'package:kltheguide/data/repositories/bookmark_repository.dart';
import 'package:kltheguide/features/place/place_detail_page.dart';
import 'blog_page.dart';
import 'widgets/content_safe_area.dart'; // for ArticlePage

class BookmarkPage extends StatefulWidget {
  const BookmarkPage({super.key});

  @override
  State<BookmarkPage> createState() => _BookmarkPageState();
}

class _BookmarkPageState extends State<BookmarkPage> {
  late SharedPreferences _prefs;
  List<dynamic> _bookmarks = [];

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    _prefs = await SharedPreferences.getInstance();
    _loadBookmarks();
  }

  void _loadBookmarks() {
    final list = _prefs.getStringList('bookmarks') ?? <String>[];
    setState(() {
      _bookmarks = list.map((s) => json.decode(s)).toList();
    });
  }

  String _formatDate(dynamic raw) {
    try {
      final parsed = DateTime.parse(raw.toString());
      return DateFormat('d MMMM y').format(parsed);
    } catch (_) {
      return '';
    }
  }

  Future<void> _remove(dynamic post, HomePalette palette) async {
    final raw = _prefs.getStringList('bookmarks') ?? <String>[];
    final encoded = json.encode(post);
    raw.remove(encoded);
    await _prefs.setStringList('bookmarks', raw);

    // also clear the quick flag so the icon matches everywhere
    final postId = post['id']?.toString();
    if (postId != null) {
      await _prefs.setBool(postId, false);
    }

    _loadBookmarks();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Removed from Saved'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: palette.accent,
          duration: const Duration(seconds: 2),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  /// Saved blog posts open the article; saved places (see
  /// BookmarkRepository) open the place page, and the list is re-read on
  /// return in case the place was un-saved there.
  Future<void> _open(dynamic post) async {
    if (BookmarkRepository.isPlaceEntry(post)) {
      final place =
          Place.fromJson((post as Map).cast<String, dynamic>());
      await Navigator.of(context).push(PlaceDetailPage.route(place));
      if (mounted) _loadBookmarks();
      return;
    }
    pushWithAd(
      context,
      MaterialPageRoute(builder: (_) => ArticlePage(article: post)),
    );
  }

  /// The line under the title: the date for a blog post, "Sub-category ·
  /// Area" for a place.
  String _subtitle(dynamic post) => BookmarkRepository.isPlaceEntry(post)
      ? Place.fromJson((post as Map).cast<String, dynamic>()).chipLabel
      : _formatDate(post['published']);

  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        elevation: 0,
        iconTheme: IconThemeData(color: palette.accent),
        title: Text(
          'Saved',
          style: TextStyle(
            fontFamily: 'Raleway',
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: palette.textPrimary,
          ),
        ),
      ),
      body: ContentSafeArea(child: _bookmarks.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bookmark_border,
                        size: 72, color: palette.textSecondary),
                    const SizedBox(height: 12),
                    Text(
                      'Nothing saved yet',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tap the bookmark icon on a place or blog post to save it here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: palette.textSecondary),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _bookmarks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final post = _bookmarks[i];
                final title = (post['title'] ?? '').toString();
                final imageUrl = (post['images'] != null &&
                        post['images'] is List &&
                        post['images'].isNotEmpty)
                    ? post['images'][0]['url']
                    : null;
                final date = _subtitle(post);

                return Material(
                  color: palette.card,
                  borderRadius: BorderRadius.circular(16),
                  elevation: 2,
                  child: InkWell(
                    onTap: () => _open(post),
                    borderRadius: BorderRadius.circular(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(16),
                            bottomLeft: Radius.circular(16),
                          ),
                          child: imageUrl == null
                              ? Container(
                                  width: 110,
                                  height: 90,
                                  color: palette.background,
                                  child: const Icon(
                                      Icons.image_not_supported_outlined),
                                )
                              : CachedNetworkImage(
                                  cacheManager: AppImageCache.instance,
                                  imageUrl: imageUrl,
                                  width: 110,
                                  height: 90,
                                  fit: BoxFit.cover,
                                  memCacheWidth: 330,
                                  memCacheHeight: 270,
                                ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: palette.textPrimary),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Icon(
                                        BookmarkRepository.isPlaceEntry(post)
                                            ? Icons.place_outlined
                                            : Icons.calendar_today_outlined,
                                        size: 14, color: palette.textSecondary),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        date,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: palette.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Remove',
                          onPressed: () => _remove(post, palette),
                          icon: Icon(Icons.bookmark_remove_outlined,
                              color: palette.accent),
                        ),
                        const SizedBox(width: 4),
                      ],
                    ),
                  ),
                );
              },
            )),
    );
  }
}
