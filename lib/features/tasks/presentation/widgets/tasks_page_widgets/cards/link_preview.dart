// import 'dart:async';

// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;

// /// Design tokens taken from the Figma file ("Link Preview", node 446:409).
// class _LinkPreviewTokens {
//   static const green100 = Color(0xFFCCDAD2); // thumbnail background
//   static const green700 = Color(0xFF41614F); // link icon
//   static const grey50 = Color(0xFFF0F1F2); // border
//   static const grey500 = Color(0xFF6B7280); // domain text / chevron
//   static const grey900 = Color(0xFF2D3036); // title text
//   static const fontFamily = 'Tajawal';
// }

// /// What the card needs to render.
// class LinkPreviewData {
//   const LinkPreviewData({
//     required this.url,
//     this.title,
//     this.imageUrl,
//     this.isVideo = false,
//   });

//   final Uri url;
//   final String? title;

//   /// Page image (og:image) or a video thumbnail.
//   final String? imageUrl;

//   /// When true the thumbnail gets a play badge.
//   final bool isVideo;

//   String get domain => url.host.replaceFirst(RegExp(r'^www\.'), '');

//   LinkPreviewData copyWith({String? title, String? imageUrl, bool? isVideo}) =>
//       LinkPreviewData(
//         url: url,
//         title: title ?? this.title,
//         imageUrl: imageUrl ?? this.imageUrl,
//         isVideo: isVideo ?? this.isVideo,
//       );

//   /// Instant, offline guess from the URL alone (no network).
//   /// YouTube links get their thumbnail straight away.
//   factory LinkPreviewData.fromUrl(String raw) {
//     final uri = Uri.tryParse(raw.trim()) ?? Uri();
//     final host = uri.host.toLowerCase().replaceFirst(RegExp(r'^www\.'), '');
//     final path = uri.path.toLowerCase();

//     String? youtubeId;
//     if (host == 'youtu.be' && uri.pathSegments.isNotEmpty) {
//       youtubeId = uri.pathSegments.first;
//     } else if (host.endsWith('youtube.com')) {
//       if (uri.queryParameters['v'] != null) {
//         youtubeId = uri.queryParameters['v'];
//       } else if (uri.pathSegments.length >= 2 &&
//           const {'shorts', 'embed', 'live'}.contains(uri.pathSegments.first)) {
//         youtubeId = uri.pathSegments[1];
//       }
//     }

//     final isVideoFile = RegExp(r'\.(mp4|mov|webm|m4v|m3u8)$').hasMatch(path);
//     final isVideoHost = const {
//       'youtube.com',
//       'm.youtube.com',
//       'youtu.be',
//       'vimeo.com',
//       'dailymotion.com',
//       'twitch.tv',
//       'tiktok.com',
//     }.contains(host);

//     return LinkPreviewData(
//       url: uri,
//       isVideo: youtubeId != null || isVideoFile || isVideoHost,
//       imageUrl: youtubeId == null
//           ? null
//           : 'https://img.youtube.com/vi/$youtubeId/hqdefault.jpg',
//     );
//   }
// }

// /// Fetches Open Graph metadata for [seed.url] and merges it into [seed].
// /// Swap this for your own (e.g. a Supabase Edge Function) if you hit CORS
// /// limits on web, or want to cache results.
// Future<LinkPreviewData> fetchLinkPreview(LinkPreviewData seed) async {
//   try {
//     final res = await http
//         .get(seed.url, headers: const {'User-Agent': 'Mozilla/5.0'})
//         .timeout(const Duration(seconds: 6));
//     if (res.statusCode < 200 || res.statusCode >= 300) return seed;

//     final html = res.body;

//     String? meta(String property) {
//       final tag = RegExp(
//         '<meta[^>]+(?:property|name)=["\']$property["\'][^>]*>',
//         caseSensitive: false,
//       ).firstMatch(html)?.group(0);
//       if (tag == null) return null;
//       final value = RegExp(
//         r'content=["\']([^"\']*)["\']',
//         caseSensitive: false,
//       ).firstMatch(tag)?.group(1);
//       return (value == null || value.trim().isEmpty) ? null : _unescape(value);
//     }

//     final title = meta('og:title') ??
//         meta('twitter:title') ??
//         RegExp(r'<title[^>]*>([^<]*)</title>', caseSensitive: false)
//             .firstMatch(html)
//             ?.group(1)
//             ?.trim();

//     var image = meta('og:image') ?? meta('twitter:image');
//     if (image != null) image = seed.url.resolve(image).toString();

//     final type = meta('og:type') ?? '';
//     final hasVideoTag = meta('og:video') != null ||
//         meta('og:video:url') != null ||
//         meta('twitter:player') != null;

//     return LinkPreviewData(
//       url: seed.url,
//       title: (title == null || title.isEmpty) ? seed.title : _unescape(title),
//       imageUrl: seed.imageUrl ?? image, // keep the YouTube thumbnail if set
//       isVideo: seed.isVideo || type.startsWith('video') || hasVideoTag,
//     );
//   } catch (_) {
//     return seed; // offline / blocked: fall back to the URL-only preview
//   }
// }

// String _unescape(String s) => s
//     .replaceAll('&amp;', '&')
//     .replaceAll('&quot;', '"')
//     .replaceAll('&#39;', "'")
//     .replaceAll('&lt;', '<')
//     .replaceAll('&gt;', '>');

// /// Preview card for a web link.
// ///
// /// * Video links (YouTube, Vimeo, .mp4 …) show the video thumbnail with a
// ///   play badge.
// /// * Other links show their page image (og:image) when available.
// /// * Otherwise it falls back to the link icon from the design.
// class LinkPreviewCard extends StatefulWidget {
//   const LinkPreviewCard({
//     super.key,
//     required this.url,
//     this.onTap,
//     this.data,
//     this.loader = fetchLinkPreview,
//   });

//   final String url;

//   /// Open the link here (e.g. with `url_launcher`).
//   final VoidCallback? onTap;

//   /// Pass pre-fetched/cached data to skip the network request.
//   final LinkPreviewData? data;

//   final Future<LinkPreviewData> Function(LinkPreviewData seed) loader;

//   @override
//   State<LinkPreviewCard> createState() => _LinkPreviewCardState();
// }

// class _LinkPreviewCardState extends State<LinkPreviewCard> {
//   late LinkPreviewData _seed;
//   Future<LinkPreviewData>? _future;

//   @override
//   void initState() {
//     super.initState();
//     _load();
//   }

//   @override
//   void didUpdateWidget(covariant LinkPreviewCard old) {
//     super.didUpdateWidget(old);
//     if (old.url != widget.url || old.data != widget.data) _load();
//   }

//   void _load() {
//     _seed = widget.data ?? LinkPreviewData.fromUrl(widget.url);
//     _future = widget.data != null ? null : widget.loader(_seed);
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (_future == null) return _Card(data: _seed, onTap: widget.onTap);
//     return FutureBuilder<LinkPreviewData>(
//       future: _future,
//       initialData: _seed,
//       builder: (context, snap) =>
//           _Card(data: snap.data ?? _seed, onTap: widget.onTap),
//     );
//   }
// }

// class _Card extends StatelessWidget {
//   const _Card({required this.data, this.onTap});

//   final LinkPreviewData data;
//   final VoidCallback? onTap;

//   @override
//   Widget build(BuildContext context) {
//     final title = (data.title?.isNotEmpty ?? false) ? data.title! : data.domain;

//     return Material(
//       color: Colors.white,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(20),
//         side: const BorderSide(color: _LinkPreviewTokens.grey50),
//       ),
//       clipBehavior: Clip.antiAlias,
//       child: InkWell(
//         onTap: onTap,
//         child: Padding(
//           padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 16, 12),
//           child: Row(
//             children: [
//               _Thumbnail(data: data),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       title,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                         fontFamily: _LinkPreviewTokens.fontFamily,
//                         fontWeight: FontWeight.w700,
//                         fontSize: 14,
//                         height: 1,
//                         color: _LinkPreviewTokens.grey900,
//                       ),
//                     ),
//                     const SizedBox(height: 2),
//                     Text(
//                       data.domain,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                         fontFamily: _LinkPreviewTokens.fontFamily,
//                         fontWeight: FontWeight.w500,
//                         fontSize: 13,
//                         height: 1,
//                         color: _LinkPreviewTokens.grey500,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(width: 12),
//               const Icon(
//                 Icons.chevron_right_rounded, // mirrors automatically in RTL
//                 size: 20,
//                 color: _LinkPreviewTokens.grey500,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _Thumbnail extends StatelessWidget {
//   const _Thumbnail({required this.data});

//   final LinkPreviewData data;

//   static const double _size = 64;

//   Widget get _fallbackIcon => Icon(
//         data.isVideo ? Icons.play_circle_outline_rounded : Icons.link_rounded,
//         size: 28,
//         color: _LinkPreviewTokens.green700,
//       );

//   @override
//   Widget build(BuildContext context) {
//     final image = data.imageUrl;

//     return ClipRRect(
//       borderRadius: BorderRadius.circular(14),
//       child: Container(
//         width: _size,
//         height: _size,
//         color: _LinkPreviewTokens.green100,
//         alignment: Alignment.center,
//         child: image == null
//             ? _fallbackIcon
//             : Stack(
//                 fit: StackFit.expand,
//                 alignment: Alignment.center,
//                 children: [
//                   Image.network(
//                     image,
//                     fit: BoxFit.cover,
//                     errorBuilder: (_, __, ___) => Center(child: _fallbackIcon),
//                   ),
//                   if (data.isVideo) const Center(child: _PlayBadge()),
//                 ],
//               ),
//       ),
//     );
//   }
// }

// class _PlayBadge extends StatelessWidget {
//   const _PlayBadge();

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: 28,
//       height: 28,
//       decoration: const BoxDecoration(
//         color: Color(0x99000000),
//         shape: BoxShape.circle,
//       ),
//       child: const Icon(Icons.play_arrow_rounded, size: 20, color: Colors.white),
//     );
//   }
// }
