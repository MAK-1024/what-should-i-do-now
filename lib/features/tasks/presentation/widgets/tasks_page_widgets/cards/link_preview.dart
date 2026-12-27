import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/shared/widgets/brand_surface_card.dart';

/// Parsed metadata for a link preview card (`446:409`).
class LinkPreviewData {
  const LinkPreviewData({
    required this.url,
    this.title,
    this.imageUrl,
  });

  final Uri url;
  final String? title;

  /// Video thumbnail, Open Graph preview image (`og:image`), or favicon.
  final String? imageUrl;

  String get domain {
    final host = url.host.replaceFirst(RegExp(r'^www\.'), '');
    return host.isNotEmpty ? host : url.toString();
  }

  /// Readable fallback title when no `<title>` or `og:title` was fetched.
  String get fallbackTitle {
    final String path = url.path;
    if (path.isNotEmpty && path != '/') {
      final Iterable<String> segments =
          path.split('/').where((String s) => s.isNotEmpty);
      if (segments.isNotEmpty) {
        try {
          return Uri.decodeComponent(segments.last);
        } catch (_) {
          return segments.last;
        }
      }
    }
    return domain;
  }

  bool get hasHttpScheme =>
      url.scheme == 'http' || url.scheme == 'https';

  LinkPreviewData copyWith({String? title, String? imageUrl}) =>
      LinkPreviewData(
        url: url,
        title: title ?? this.title,
        imageUrl: imageUrl ?? this.imageUrl,
      );

  /// Normalizes a raw user-entered URL so host/path parsing works even when
  /// the scheme is omitted.
  static Uri parseNormalizedUri(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return Uri();
    final normalized =
        trimmed.contains('://') ? trimmed : 'https://$trimmed';
    return Uri.tryParse(normalized) ?? Uri();
  }

  /// Whether [raw] points to a supported video link.
  static bool isVideoUrl(String raw) => isVideoUri(parseNormalizedUri(raw));

  /// Whether [uri] points to a video-based link.
  static bool isVideoUri(Uri uri) {
    if (_extractYouTubeId(uri) != null) return true;
    final host = uri.host.toLowerCase().replaceFirst(RegExp(r'^www\.'), '');
    final path = uri.path.toLowerCase();
    final isVideoFile = RegExp(r'\.(mp4|mov|webm|m4v|m3u8)$').hasMatch(path);
    const videoHosts = <String>{
      'youtube.com',
      'm.youtube.com',
      'youtube-nocookie.com',
      'youtu.be',
      'vimeo.com',
      'dailymotion.com',
      'twitch.tv',
      'tiktok.com',
    };
    return isVideoFile || videoHosts.contains(host);
  }

  /// Returns a Google S2 favicon URL for [uri], or `null` when host is empty.
  static String? faviconUrl(Uri uri) {
    final String host = uri.host.replaceFirst(RegExp(r'^www\.'), '');
    if (host.isEmpty) return null;
    return 'https://www.google.com/s2/favicons?domain=$host&sz=128';
  }

  /// Builds an instant offline seed from [raw]. YouTube links receive their
  /// thumbnail URL immediately without waiting for network metadata.
  factory LinkPreviewData.fromUrl(String raw) {
    final uri = parseNormalizedUri(raw);
    final youtubeId = _extractYouTubeId(uri);
    return LinkPreviewData(
      url: uri,
      imageUrl: youtubeId == null
          ? null
          : 'https://img.youtube.com/vi/$youtubeId/mqdefault.jpg',
    );
  }
}

/// In-memory + [SharedPreferences] cache for fetched link metadata so previews
/// render immediately on list/details rebuilds without redundant network calls.
class LinkPreviewCache {
  LinkPreviewCache._();

  static const String _prefix = 'wsid_link_preview_v1::';
  static final Map<String, LinkPreviewData> _memory =
      <String, LinkPreviewData>{};

  static LinkPreviewData? getSync(String normalizedUrl) =>
      _memory[normalizedUrl];

  static Future<LinkPreviewData?> get(Uri uri) async {
    final String keyUrl = uri.toString();
    final LinkPreviewData? inMemory = _memory[keyUrl];
    if (inMemory != null) return inMemory;
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? raw = prefs.getString('$_prefix$keyUrl');
      if (raw == null || raw.isEmpty) return null;
      final dynamic decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final LinkPreviewData cached = LinkPreviewData(
        url: uri,
        title: decoded['title'] as String?,
        imageUrl: decoded['imageUrl'] as String?,
      );
      _memory[keyUrl] = cached;
      return cached;
    } catch (_) {
      return null;
    }
  }

  static Future<void> put(LinkPreviewData data) async {
    final String keyUrl = data.url.toString();
    if (keyUrl.isEmpty) return;
    _memory[keyUrl] = data;
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        '$_prefix$keyUrl',
        jsonEncode(<String, dynamic>{
          'title': data.title,
          'imageUrl': data.imageUrl,
        }),
      );
    } catch (_) {
      // Ignore storage errors (e.g. unmocked SharedPreferences in unit tests).
    }
  }

  @visibleForTesting
  static void clearMemory() => _memory.clear();
}

String? _extractYouTubeId(Uri uri) {
  final host = uri.host.toLowerCase().replaceFirst(RegExp(r'^www\.'), '');
  if (host == 'youtu.be' && uri.pathSegments.isNotEmpty) {
    final id = uri.pathSegments.first;
    return id.isNotEmpty ? id : null;
  }
  if (host == 'youtube.com' ||
      host == 'm.youtube.com' ||
      host == 'youtube-nocookie.com') {
    final queryId = uri.queryParameters['v'];
    if (queryId != null && queryId.isNotEmpty) return queryId;
    if (uri.pathSegments.length >= 2 &&
        const {'shorts', 'embed', 'live', 'v'}
            .contains(uri.pathSegments.first)) {
      final id = uri.pathSegments[1];
      return id.isNotEmpty ? id : null;
    }
  }
  return null;
}

/// Fetches preview metadata (title and `og:image`/thumbnail/favicon) for any
/// HTTP/HTTPS [seed.url]. Uses YouTube oEmbed when applicable, direct HTML
/// scraping on native platforms, and a CORS-safe metadata fallback on Web.
Future<LinkPreviewData> fetchLinkPreview(
  LinkPreviewData seed, {
  http.Client? client,
  bool useCache = true,
  bool? isWebOverride,
}) async {
  if (!seed.hasHttpScheme || seed.url.host.isEmpty) return seed;

  if (useCache && client == null) {
    final LinkPreviewData? cached = await LinkPreviewCache.get(seed.url);
    if (cached != null) return cached;
  }

  final bool isWeb = isWebOverride ?? kIsWeb;
  final ownedClient = client == null;
  final httpClient = client ?? http.Client();
  LinkPreviewData resolved = seed;

  try {
    final youtubeId = _extractYouTubeId(seed.url);
    if (youtubeId != null) {
      final oembed = await _fetchYouTubeOEmbed(seed, youtubeId, httpClient);
      if (oembed != null) {
        resolved = oembed;
        if (useCache && client == null) {
          await LinkPreviewCache.put(resolved);
        }
        return resolved;
      }
    }

    if (isWeb) {
      final webMeta = await _fetchWebMetadataViaMicrolink(seed, httpClient);
      resolved = webMeta ?? _withFaviconFallback(seed);
    } else {
      final res = await httpClient
          .get(
            seed.url,
            headers: const <String, String>{
              'User-Agent': 'Mozilla/5.0 (compatible; DaoobBot/1.0)',
              'Accept': 'text/html,application/xhtml+xml',
            },
          )
          .timeout(const Duration(seconds: 6));
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final String html = utf8.decode(res.bodyBytes, allowMalformed: true);
        resolved = _withFaviconFallback(parseHtmlLinkPreview(seed, html));
      } else {
        resolved = _withFaviconFallback(seed);
      }
    }
  } catch (_) {
    resolved = _withFaviconFallback(seed);
  } finally {
    if (ownedClient) httpClient.close();
  }

  if (useCache && client == null) {
    await LinkPreviewCache.put(resolved);
  }
  return resolved;
}

LinkPreviewData _withFaviconFallback(LinkPreviewData data) {
  if (data.imageUrl != null && data.imageUrl!.trim().isNotEmpty) {
    return data;
  }
  return data.copyWith(imageUrl: LinkPreviewData.faviconUrl(data.url));
}

/// Fire-and-forget helper called when a task with a link is created or updated
/// so its metadata is cached before the user opens Task Details.
Future<void> prefetchLinkPreview(String rawUrl) async {
  final LinkPreviewData seed = LinkPreviewData.fromUrl(rawUrl);
  if (!seed.hasHttpScheme || seed.url.host.isEmpty) return;
  await fetchLinkPreview(seed);
}

Future<LinkPreviewData?> _fetchYouTubeOEmbed(
  LinkPreviewData seed,
  String youtubeId,
  http.Client client,
) async {
  try {
    final oembedUri = Uri.https('www.youtube.com', '/oembed', <String, String>{
      'url': 'https://www.youtube.com/watch?v=$youtubeId',
      'format': 'json',
    });
    final res = await client.get(oembedUri).timeout(const Duration(seconds: 5));
    if (res.statusCode < 200 || res.statusCode >= 300) return null;
    final decoded = jsonDecode(res.body);
    if (decoded is! Map<String, dynamic>) return null;
    final title = (decoded['title'] as String?)?.trim();
    final thumb = (decoded['thumbnail_url'] as String?)?.trim();
    if ((title == null || title.isEmpty) &&
        (thumb == null || thumb.isEmpty)) {
      return null;
    }
    return LinkPreviewData(
      url: seed.url,
      title: (title == null || title.isEmpty) ? seed.title : title,
      imageUrl: seed.imageUrl ?? (thumb?.isNotEmpty == true ? thumb : null),
    );
  } catch (_) {
    return null;
  }
}

Future<LinkPreviewData?> _fetchWebMetadataViaMicrolink(
  LinkPreviewData seed,
  http.Client client,
) async {
  try {
    final Uri apiUri = Uri.https('api.microlink.io', '/', <String, String>{
      'url': seed.url.toString(),
    });
    final http.Response res =
        await client.get(apiUri).timeout(const Duration(seconds: 5));
    if (res.statusCode < 200 || res.statusCode >= 300) return null;
    final dynamic decoded = jsonDecode(res.body);
    if (decoded is! Map<String, dynamic>) return null;
    final dynamic data = decoded['data'];
    if (data is! Map<String, dynamic>) return null;

    final String? title = (data['title'] as String?)?.trim();
    final dynamic imageObj = data['image'];
    final dynamic logoObj = data['logo'];
    final String? imageUrl =
        (imageObj is Map<String, dynamic> ? imageObj['url'] as String? : null)
                ?.trim() ??
            (logoObj is Map<String, dynamic> ? logoObj['url'] as String? : null)
                ?.trim();

    return _withFaviconFallback(
      LinkPreviewData(
        url: seed.url,
        title: (title == null || title.isEmpty) ? seed.title : title,
        imageUrl: seed.imageUrl ??
            (imageUrl != null && imageUrl.isNotEmpty ? imageUrl : null),
      ),
    );
  } catch (_) {
    return null;
  }
}

/// Extracts `og:title` / `twitter:title` / `<title>` and `og:image` /
/// `twitter:image` / `<link rel="icon">` from an HTML document.
@visibleForTesting
LinkPreviewData parseHtmlLinkPreview(LinkPreviewData seed, String html) {
  String? meta(String property) {
    final tagPattern =
        '<meta[^>]+(?:property|name)=(?:"$property"|\'$property\')[^>]*>';
    final tag =
        RegExp(tagPattern, caseSensitive: false).firstMatch(html)?.group(0);
    if (tag == null) return null;
    final match = RegExp(
      '''content=(?:"([^"]*)"|'([^']*)')''',
      caseSensitive: false,
    ).firstMatch(tag);
    final raw = match?.group(1) ?? match?.group(2);
    if (raw == null || raw.trim().isEmpty) return null;
    return _unescape(raw.trim());
  }

  String? linkIcon() {
    const tagPattern =
        '<link[^>]+rel=(?:"[^"]*icon[^"]*"|\'[^\']*icon[^\']*\')[^>]*>';
    final tag =
        RegExp(tagPattern, caseSensitive: false).firstMatch(html)?.group(0);
    if (tag == null) return null;
    final match = RegExp(
      '''href=(?:"([^"]*)"|'([^']*)')''',
      caseSensitive: false,
    ).firstMatch(tag);
    final raw = match?.group(1) ?? match?.group(2);
    if (raw == null || raw.trim().isEmpty) return null;
    return raw.trim();
  }

  final rawTitle = meta('og:title') ??
      meta('twitter:title') ??
      meta('title') ??
      RegExp(r'<title[^>]*>([^<]*)</title>', caseSensitive: false)
          .firstMatch(html)
          ?.group(1)
          ?.trim();

  var image = meta('og:image') ?? meta('twitter:image') ?? meta('twitter:image:src') ?? linkIcon();
  if (image != null && image.isNotEmpty) {
    image = seed.url.resolve(image).toString();
  }

  final title = (rawTitle == null || rawTitle.isEmpty)
      ? seed.title
      : _unescape(rawTitle);

  return LinkPreviewData(
    url: seed.url,
    title: title,
    imageUrl: seed.imageUrl ?? image,
  );
}

String _unescape(String s) => s
    .replaceAll('&amp;', '&')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&#x27;', "'")
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>');

/// Displays a compact social-style preview (thumbnail/favicon, title, and
/// domain) for any HTTP/HTTPS URL, with instant cache hits and clean domain
/// fallback when scraping is blocked.
class LinkPreviewCard extends StatefulWidget {
  const LinkPreviewCard({
    super.key,
    required this.url,
    this.onTap,
    this.data,
    this.loader = fetchLinkPreview,
  });

  final String url;

  /// Called when the card is tapped (e.g., to open the link externally).
  final VoidCallback? onTap;

  /// Optional pre-fetched/cached preview data to skip the network request.
  final LinkPreviewData? data;

  final Future<LinkPreviewData> Function(LinkPreviewData seed) loader;

  @override
  State<LinkPreviewCard> createState() => _LinkPreviewCardState();
}

class _LinkPreviewCardState extends State<LinkPreviewCard> {
  late LinkPreviewData _seed;
  Future<LinkPreviewData>? _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant LinkPreviewCard old) {
    super.didUpdateWidget(old);
    if (old.url != widget.url ||
        old.data != widget.data ||
        old.loader != widget.loader) {
      _load();
    }
  }

  void _load() {
    if (widget.data != null) {
      _seed = widget.data!;
      _future = null;
      return;
    }
    _seed = LinkPreviewData.fromUrl(widget.url);
    if (widget.loader == fetchLinkPreview) {
      final LinkPreviewData? cached =
          LinkPreviewCache.getSync(_seed.url.toString());
      if (cached != null) {
        _seed = cached;
        _future = null;
        return;
      }
    }
    _future = _seed.hasHttpScheme && _seed.url.host.isNotEmpty
        ? widget.loader(_seed)
        : null;
  }

  @override
  Widget build(BuildContext context) {
    if (_future == null) {
      return _PreviewCard(data: _seed, onTap: widget.onTap);
    }
    return FutureBuilder<LinkPreviewData>(
      future: _future,
      initialData: _seed,
      builder: (context, snap) =>
          _PreviewCard(data: snap.data ?? _seed, onTap: widget.onTap),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.data, this.onTap});

  final LinkPreviewData data;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final String displayTitle =
        (data.title != null && data.title!.trim().isNotEmpty)
            ? data.title!.trim()
            : data.fallbackTitle;

    return BrandSurfaceCard(
      onTap: onTap,
      padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 16, 12),
      child: Row(
        children: <Widget>[
          _Thumbnail(imageUrl: data.imageUrl),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  displayTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.isLightTheme
                      ? context.typo.bodyBold.copyWith(
                          color: brand.headlineText,
                          height: 1.25,
                        )
                      : context.txt.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: context.colors.primary,
                          height: 1.25,
                        ),
                ),
                const SizedBox(height: 2),
                Text(
                  data.domain,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.isLightTheme
                      ? context.typo.caption.copyWith(color: brand.mutedText)
                      : context.txt.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: brand.mutedText,
          ),
        ],
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({this.imageUrl});

  final String? imageUrl;

  static const double _size = 64;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final Widget fallback = Icon(
      Icons.link_rounded,
      size: 28,
      color: context.isLightTheme ? AppColors.green700 : brand.iconOnTint,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: _size,
        height: _size,
        color: brand.linkThumbBg,
        alignment: Alignment.center,
        child: imageUrl == null
            ? fallback
            : Image.network(
                imageUrl!,
                width: _size,
                height: _size,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Center(child: fallback),
              ),
      ),
    );
  }
}
