import '../providers/theme_provider.dart';
import '../constants.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../widgets/custom_font.dart';
import '../widgets/fullscreen_image_viewer.dart';
import '../widgets/loading_animation.dart';
import '../models/comment.dart';
import '../services/comment_service.dart';
import '../services/user_service.dart';

class DetailScreen extends StatefulWidget {
  final int postId;
  final String userName;
  final String postContent;
  final int numOfLikes;
  final String date;
  final String imageUrl;
  final String profileImage;

  const DetailScreen({
    super.key,
    this.postId = 0,
    required this.userName,
    required this.postContent,
    required this.numOfLikes,
    required this.date,
    this.imageUrl = '',
    this.profileImage = '',
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late int _likes;
  bool _isLiked = false;

  List<Comment> _comments = [];
  bool _commentsLoading = false;
  String? _commentsError;
  bool _isPostingComment = false;

  final TextEditingController _commentCtrl = TextEditingController();
  final FocusNode _commentFocus = FocusNode();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _likes = widget.numOfLikes;
    if (widget.postId > 0) {
      _fetchComments();
    }
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    _commentFocus.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchComments() async {
    setState(() {
      _commentsLoading = true;
      _commentsError = null;
    });

    try {
      final comments =
          await CommentService.getCommentsByPostId(widget.postId);
      if (!mounted) return;
      setState(() {
        _comments = comments;
        _commentsLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _commentsError = 'Could not load comments.';
        _commentsLoading = false;
      });
    }
  }

  Future<void> _submitComment() async {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;

    setState(() => _isPostingComment = true);
    _commentCtrl.clear();
    _commentFocus.unfocus();

    final user = UserService.currentUser;
    final userId = int.tryParse(user?.id ?? '') ?? 1;

    // Optimistically add the comment locally
    final optimistic = Comment(
      id: DateTime.now().millisecondsSinceEpoch,
      body: text,
      postId: widget.postId,
      userId: userId,
      user: CommentUser(
        id: userId,
        username: user?.username ?? 'you',
        fullName: UserService.displayName(),
      ),
      likes: 0,
      createdAt: DateTime.now(),
    );

    setState(() {
      _comments.insert(0, optimistic);
    });

    try {
      if (widget.postId > 0) {
        await CommentService.addComment(
          postId: widget.postId,
          body: text,
          userId: userId,
        );
      }
    } catch (_) {
      // Keep the optimistic comment even on failure (DummyJSON doesn't persist)
    } finally {
      if (mounted) setState(() => _isPostingComment = false);
    }

    // Scroll to top to show the new comment
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
      );
    }
  }

  void _toggleLike() {
    setState(() {
      _isLiked = !_isLiked;
      _likes += _isLiked ? 1 : -1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.darkPrimary,
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.pets, color: context.primary, size: 20),
            SizedBox(width: ScreenUtil().setWidth(6)),
            CustomFont(
              text: widget.userName,
              fontSize: ScreenUtil().setSp(18),
              color: context.textWhite,
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // ── Scrollable post + comments ─────────────────────────────────
          Expanded(
            child: ListView(
              controller: _scrollController,
              children: [
                // Post image
                if (widget.imageUrl.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (_) =>
                            FullscreenImageViewer(imageUrl: widget.imageUrl),
                      );
                    },
                    child: CachedNetworkImage(
                      imageUrl: widget.imageUrl,
                      placeholder: (c, s) => SizedBox(
                        height: ScreenUtil().setHeight(200),
                        child: Center(
                          child: CustomLoadingAnimation(size: 36),
                        ),
                      ),
                      errorWidget: (c, s, e) => SizedBox(
                        height: ScreenUtil().setHeight(200),
                        child: const Center(child: Icon(Icons.broken_image)),
                      ),
                    ),
                  ),

                SizedBox(height: ScreenUtil().setHeight(16)),

                // Post header (avatar + name + date)
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: ScreenUtil().setWidth(16),
                  ),
                  child: Row(
                    children: [
                      _buildAvatar(widget.profileImage, size: 24),
                      SizedBox(width: ScreenUtil().setWidth(10)),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomFont(
                            text: widget.userName,
                            fontSize: ScreenUtil().setSp(17),
                            color: context.textWhite,
                            fontWeight: FontWeight.bold,
                          ),
                          Row(
                            children: [
                              CustomFont(
                                text: widget.date,
                                fontSize: ScreenUtil().setSp(12),
                                color: Colors.grey.shade400,
                              ),
                              SizedBox(width: ScreenUtil().setWidth(3)),
                              Icon(
                                Icons.public,
                                color: Colors.grey,
                                size: ScreenUtil().setSp(14),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Spacer(),
                      Icon(Icons.more_horiz, color: Colors.grey.shade400),
                    ],
                  ),
                ),

                SizedBox(height: ScreenUtil().setHeight(12)),

                // Post body
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: ScreenUtil().setWidth(16),
                  ),
                  child: CustomFont(
                    text: widget.postContent,
                    fontSize: ScreenUtil().setSp(16),
                    color: context.textWhite,
                  ),
                ),

                SizedBox(height: ScreenUtil().setHeight(16)),

                // Likes summary
                if (_likes > 0)
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: ScreenUtil().setWidth(16),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 10,
                          backgroundColor: context.primary,
                          child: const Icon(
                            Icons.thumb_up,
                            size: 12,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: ScreenUtil().setWidth(6)),
                        Text(
                          '$_likes',
                          style: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: ScreenUtil().setSp(13),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${_comments.length} comment${_comments.length == 1 ? '' : 's'}',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: ScreenUtil().setSp(12),
                          ),
                        ),
                      ],
                    ),
                  ),

                Divider(
                  color: Colors.grey.shade800,
                  height: ScreenUtil().setHeight(24),
                ),

                // Like / Comment / Share buttons
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: ScreenUtil().setWidth(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _actionButton(
                        icon: _isLiked
                            ? Icons.thumb_up
                            : Icons.thumb_up_outlined,
                        label: _isLiked ? 'Liked' : 'Like',
                        color: _isLiked ? context.primary : Colors.grey.shade400,
                        onTap: _toggleLike,
                      ),
                      _actionButton(
                        icon: Icons.comment_outlined,
                        label: 'Comment',
                        color: Colors.grey.shade400,
                        onTap: () => _commentFocus.requestFocus(),
                      ),
                      _actionButton(
                        icon: Icons.share_outlined,
                        label: 'Share',
                        color: Colors.grey.shade400,
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Post ready to share')),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                Divider(
                  color: Colors.grey.shade800,
                  height: ScreenUtil().setHeight(24),
                ),

                // Comments header
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: ScreenUtil().setWidth(16),
                    vertical: ScreenUtil().setHeight(4),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Comments',
                        style: TextStyle(
                          fontSize: ScreenUtil().setSp(16),
                          fontWeight: FontWeight.bold,
                          color: context.textWhite,
                        ),
                      ),
                      if (_commentsLoading)
                        Padding(
                          padding: const EdgeInsets.only(left: 10),
                          child: SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 1.5,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(context.primary),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Comments error
                if (_commentsError != null)
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: ScreenUtil().setWidth(16),
                      vertical: ScreenUtil().setHeight(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Colors.red.shade400,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _commentsError!,
                          style: TextStyle(
                            color: Colors.red.shade400,
                            fontSize: 13,
                          ),
                        ),
                        TextButton(
                          onPressed: _fetchComments,
                          child: Text(
                            'Retry',
                            style: TextStyle(color: context.primary),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Comments list
                if (_comments.isEmpty && !_commentsLoading && _commentsError == null)
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: ScreenUtil().setWidth(16),
                      vertical: ScreenUtil().setHeight(16),
                    ),
                    child: Text(
                      'No comments yet. Be the first to comment!',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: ScreenUtil().setSp(13),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),

                ..._comments.map((c) => _buildCommentTile(c)),

                SizedBox(height: ScreenUtil().setHeight(16)),
              ],
            ),
          ),

          // ── Comment Input Bar ──────────────────────────────────────────
          Container(
            color: context.cardBg,
            padding: EdgeInsets.symmetric(
              horizontal: ScreenUtil().setWidth(12),
              vertical: ScreenUtil().setHeight(8),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: context.primary.withValues(alpha: 0.2),
                    child: Icon(Icons.person, color: context.primary, size: 20),
                  ),
                  SizedBox(width: ScreenUtil().setWidth(10)),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[850],
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: TextField(
                        controller: _commentCtrl,
                        focusNode: _commentFocus,
                        style: TextStyle(
                          color: context.textWhite,
                          fontSize: ScreenUtil().setSp(14),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Write a comment...',
                          hintStyle: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: ScreenUtil().setSp(14),
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: ScreenUtil().setWidth(14),
                            vertical: ScreenUtil().setHeight(10),
                          ),
                        ),
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _submitComment(),
                        maxLines: null,
                      ),
                    ),
                  ),
                  SizedBox(width: ScreenUtil().setWidth(8)),
                  _isPostingComment
                      ? SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(context.primary),
                          ),
                        )
                      : GestureDetector(
                          onTap: _submitComment,
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: context.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.send,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentTile(Comment comment) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: ScreenUtil().setWidth(12),
        vertical: ScreenUtil().setHeight(6),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: context.primary.withValues(alpha: 0.15),
            child: Text(
              (comment.displayName.isNotEmpty
                      ? comment.displayName[0]
                      : '?')
                  .toUpperCase(),
              style: TextStyle(
                color: context.primary,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          SizedBox(width: ScreenUtil().setWidth(10)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: ScreenUtil().setWidth(12),
                    vertical: ScreenUtil().setHeight(8),
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[850],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        comment.displayName,
                        style: TextStyle(
                          fontSize: ScreenUtil().setSp(13),
                          fontWeight: FontWeight.bold,
                          color: context.textWhite,
                        ),
                      ),
                      SizedBox(height: ScreenUtil().setHeight(3)),
                      Text(
                        comment.body,
                        style: TextStyle(
                          fontSize: ScreenUtil().setSp(13),
                          color: Colors.grey.shade200,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: ScreenUtil().setHeight(4)),
                Row(
                  children: [
                    if (comment.likes > 0) ...[
                      Icon(
                        Icons.thumb_up,
                        size: 12,
                        color: context.primary,
                      ),
                      SizedBox(width: ScreenUtil().setWidth(4)),
                      Text(
                        '${comment.likes}',
                        style: TextStyle(
                          fontSize: ScreenUtil().setSp(11),
                          color: Colors.grey.shade500,
                        ),
                      ),
                      SizedBox(width: ScreenUtil().setWidth(10)),
                    ],
                    GestureDetector(
                      onTap: () {},
                      child: Text(
                        'Like',
                        style: TextStyle(
                          fontSize: ScreenUtil().setSp(11),
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ),
                    SizedBox(width: ScreenUtil().setWidth(10)),
                    GestureDetector(
                      onTap: () {},
                      child: Text(
                        'Reply',
                        style: TextStyle(
                          fontSize: ScreenUtil().setSp(11),
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(String url, {double size = 20}) {
    if (url.isEmpty) {
      return CircleAvatar(
        radius: size,
        backgroundColor: Colors.grey[800],
        child: const Icon(Icons.person, color: Colors.white),
      );
    }
    if (url.startsWith('http')) {
      return CircleAvatar(
        radius: size,
        backgroundImage: CachedNetworkImageProvider(url),
      );
    }
    return CircleAvatar(
      radius: size,
      backgroundImage: AssetImage(url),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: ScreenUtil().setWidth(12),
          vertical: ScreenUtil().setHeight(8),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            SizedBox(width: ScreenUtil().setWidth(6)),
            Text(
              label,
              style: TextStyle(
                fontSize: ScreenUtil().setSp(13),
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}