import 'package:flutter/material.dart';
import '../../models/post_model.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';

class PostCard extends StatefulWidget {
  final Post post;

  const PostCard({super.key, required this.post});

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  bool _isLiked = false;
  bool _isExpanded = false;
  int get _likeCount => 200 + (widget.post.id * 7 % 80);
  int get _commentCount => 10 + (widget.post.id * 3 % 30);
  int get _repostCount => 30 + (widget.post.id * 5 % 40);
  int get _viewCount => 20 + (widget.post.id * 2 % 30);

  String get _timeAgo {
    final hours = 1 + (widget.post.id % 24);
    if (hours < 24) return '${hours}h';
    return '${hours ~/ 24}d';
  }

  String get _handle => '@user_${widget.post.userId}${widget.post.id}';

  bool get _isReposted => widget.post.id % 3 == 0;

  void _showComments(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Comments',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            Divider(color: Colors.grey[200]),
            Expanded(
              child: ListView.builder(
                itemCount: 5,
                itemBuilder: (context, index) => ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.grey[200],
                    child: Icon(
                      Icons.person,
                      color: Colors.grey[600],
                      size: 18,
                    ),
                  ),
                  title: Text(
                    'User ${index + 1}',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  subtitle: Text(
                    'This is a comment for post ${widget.post.id}',
                    style: GoogleFonts.poppins(fontSize: 12),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                left: 16,
                right: 16,
                top: 8,
              ),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Add a comment...',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                  suffixIcon: const Icon(Icons.send, color: Color(0xFF1565C0)),
                  filled: true,
                  fillColor: Colors.grey[100],
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl =
        'https://picsum.photos/id/${(widget.post.id % 50) + 10}/600/400';

    return Container(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_isReposted)
            Padding(
              padding: const EdgeInsets.only(left: 52, top: 10, bottom: 2),
              child: Row(
                children: [
                  Icon(Icons.repeat, size: 14, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                  Text(
                    'You Reposted',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),

          Padding(
            padding: EdgeInsets.only(
              left: 12,
              right: 12,
              top: _isReposted ? 4 : 12,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: const Color(0xFFE3F2FD),
                  child: Text(
                    widget.post.userId.toString(),
                    style: const TextStyle(
                      color: Color(0xFF1565C0),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'User ${widget.post.userId}',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.verified,
                            size: 14,
                            color: Color(0xFF1565C0),
                          ),
                          const Spacer(),
                          Text(
                            _timeAgo,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: Colors.grey[500],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            Icons.more_vert,
                            size: 18,
                            color: Colors.grey[600],
                          ),
                        ],
                      ),
                      Text(
                        _handle,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: Colors.grey[500],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 11,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(width: 2),
                          Text(
                            'Mumbai, India',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: RichText(
              text: TextSpan(
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: Colors.black87,
                  height: 1.45,
                ),
                children: [
                  TextSpan(
                    text: widget.post.title.isNotEmpty
                        ? '${widget.post.title[0].toUpperCase()}${widget.post.title.substring(1)}: '
                        : '',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(
                    text: _isExpanded
                        ? widget.post.body
                        : widget.post.body.length > 120
                        ? widget.post.body.substring(0, 120)
                        : widget.post.body,
                  ),
                  if (!_isExpanded && widget.post.body.length > 120)
                    WidgetSpan(
                      child: GestureDetector(
                        onTap: () => setState(() => _isExpanded = true),
                        child: Text(
                          '...Read More',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: const Color(0xFF1565C0),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Stack(
            children: [
              CachedNetworkImage(
                imageUrl: imageUrl,
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    Container(height: 220, color: Colors.grey[200]),
                errorWidget: (context, url, error) => Container(
                  height: 220,
                  color: Colors.grey[200],
                  child: const Icon(
                    Icons.image_not_supported,
                    color: Colors.grey,
                  ),
                ),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.55),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '1/1',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                _ActionBtn(
                  icon: _isLiked ? Icons.favorite : Icons.favorite_border,
                  color: _isLiked ? Colors.red : Colors.grey[600]!,
                  count: _likeCount + (_isLiked ? 1 : 0),
                  onTap: () => setState(() => _isLiked = !_isLiked),
                ),
                const SizedBox(width: 16),
                _ActionBtn(
                  icon: Icons.chat_bubble_outline,
                  color: Colors.grey[600]!,
                  count: _commentCount,
                  onTap: () => _showComments(context),
                ),
                const SizedBox(width: 16),
                _ActionBtn(
                  icon: Icons.repeat,
                  color: Colors.grey[600]!,
                  count: _repostCount,
                  onTap: () {},
                ),
                const SizedBox(width: 16),
                _ActionBtn(
                  icon: Icons.remove_red_eye_outlined,
                  color: Colors.grey[600]!,
                  count: _viewCount,
                  onTap: () {},
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    Share.share(
                      'Check out: ${widget.post.title}\n\n${widget.post.body}',
                    );
                  },
                  child: Icon(
                    Icons.share_outlined,
                    size: 20,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 0.5, color: Colors.grey[200]),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final int count;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.color,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 19, color: color),
          const SizedBox(width: 4),
          Text(
            count.toString(),
            style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}
