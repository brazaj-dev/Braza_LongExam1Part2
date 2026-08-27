import '../providers/theme_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:braza_advmobprog_longexam1/widgets/fullscreen_image_viewer.dart';
import 'package:braza_advmobprog_longexam1/widgets/loading_animation.dart';

import '../widgets/custom_inkwell_button.dart';
import '../screens/detail_screen.dart';

import '../constants.dart';
import 'custom_font.dart';

import 'package:flutter/material.dart';

class PostCard extends StatefulWidget {
  final int postId;
  final String userName;
  final String postContent;
  final String date;
  final int numOfLikes;
  final String imageUrl;
  final String profileImageUrl;
  final String adsMarket;

  const PostCard({
    super.key,
    this.postId = 0,
    required this.userName,
    required this.postContent,
    this.numOfLikes = 0,
    required this.date,
    this.imageUrl = "",
    this.profileImageUrl = "",
    this.adsMarket = "",
  });

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  late int _likes;
  bool _isLiked = false;

  @override
  void initState() {
    super.initState();
    _likes = widget.numOfLikes;
  }

  void _toggleLike() {
    setState(() {
      _isLiked = !_isLiked;
      _likes += _isLiked ? 1 : -1;
    });
  }

  void _openDetail() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailScreen(
          postId: widget.postId,
          userName: widget.userName,
          postContent: widget.postContent,
          numOfLikes: _likes,
          date: widget.date,
          imageUrl: widget.imageUrl,
          profileImage: widget.profileImageUrl,
        ),
      ),
    );
  }

  void _sharePost() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Post ready to share')));
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _openDetail,
      child: Card(
        color: context.cardBg,
        margin: EdgeInsets.all(ScreenUtil().setSp(10)),
        child: Padding(
          padding: EdgeInsets.all(ScreenUtil().setSp(15)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Post Header ──────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  widget.profileImageUrl == ""
                      ? Icon(Icons.person, color: context.textWhite)
                      : GestureDetector(
                          onTap: () {
                            if (widget.profileImageUrl.isNotEmpty) {
                              showDialog(
                                context: context,
                                builder: (_) => FullscreenImageViewer(
                                  imageUrl: widget.profileImageUrl,
                                ),
                              );
                            }
                          },
                          child: ClipOval(
                            child: widget.profileImageUrl.startsWith('http')
                                ? CachedNetworkImage(
                                    fit: BoxFit.cover,
                                    width: 40,
                                    height: 40,
                                    imageUrl: widget.profileImageUrl,
                                    progressIndicatorBuilder:
                                        (context, url, downloadProgress) =>
                                            SizedBox(
                                              width: 40,
                                              height: 40,
                                              child: CustomLoadingAnimation(
                                                size: 18,
                                              ),
                                            ),
                                    errorWidget: (context, url, error) =>
                                        Icon(
                                          Icons.person,
                                          color: context.textWhite,
                                        ),
                                  )
                                : Image.asset(
                                    widget.profileImageUrl,
                                    width: 40,
                                    height: 40,
                                    fit: BoxFit.cover,
                                  ),
                          ),
                        ),
                  SizedBox(width: ScreenUtil().setWidth(10)),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomFont(
                        text: widget.userName,
                        fontSize: ScreenUtil().setSp(15),
                        color: context.textWhite,
                        fontWeight: FontWeight.bold,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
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
                            size: ScreenUtil().setSp(15),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Spacer(),
                  Icon(Icons.more_horiz, color: Colors.grey.shade400),
                ],
              ),

              SizedBox(height: ScreenUtil().setHeight(8)),

              // ── Post Body ────────────────────────────────────────────────
              CustomFont(
                text: widget.postContent,
                fontSize: ScreenUtil().setSp(13),
                color: context.textWhite,
              ),

              SizedBox(height: ScreenUtil().setHeight(8)),

              // ── Post Image ───────────────────────────────────────────────
              widget.imageUrl == ""
                  ? const SizedBox()
                  : Align(
                      alignment: Alignment.center,
                      child: GestureDetector(
                        onTap: () {
                          if (widget.imageUrl.isNotEmpty) {
                            showDialog(
                              context: context,
                              builder: (_) => FullscreenImageViewer(
                                imageUrl: widget.imageUrl,
                              ),
                            );
                          }
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8.r),
                          child: CachedNetworkImage(
                            imageUrl: widget.imageUrl,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            progressIndicatorBuilder:
                                (context, url, downloadProgress) => SizedBox(
                                  height: 160.h,
                                  child: Center(
                                    child: CustomLoadingAnimation(size: 36),
                                  ),
                                ),
                            errorWidget: (context, url, error) => Container(
                              height: 160.h,
                              color: Colors.grey[900],
                              child: Icon(
                                Icons.error,
                                color: context.textWhite,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

              SizedBox(height: ScreenUtil().setHeight(8)),

              // ── Action Buttons ───────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Like button (toggle)
                  TextButton.icon(
                    onPressed: _toggleLike,
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        _isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
                        key: ValueKey(_isLiked),
                        color: _isLiked ? context.primary : Colors.grey.shade400,
                        size: 20,
                      ),
                    ),
                    label: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: CustomFont(
                        key: ValueKey(_likes),
                        text: _likes == 0
                            ? 'Like'
                            : _likes.toString(),
                        fontSize: ScreenUtil().setSp(13),
                        color: _isLiked ? context.primary : context.textWhite,
                      ),
                    ),
                  ),

                  // Comment button — opens detail screen
                  TextButton.icon(
                    onPressed: _openDetail,
                    icon: Icon(
                      Icons.comment_outlined,
                      color: context.primary,
                      size: 20,
                    ),
                    label: CustomFont(
                      text: 'Comment',
                      fontSize: ScreenUtil().setSp(13),
                      color: context.textWhite,
                    ),
                  ),

                  // Share button
                  TextButton.icon(
                    onPressed: _sharePost,
                    icon: Icon(Icons.share_outlined, color: context.primary, size: 20),
                    label: CustomFont(
                      text: 'Share',
                      fontSize: ScreenUtil().setSp(13),
                      color: context.textWhite,
                    ),
                  ),
                ],
              ),

              // ── Ads section (unchanged) ──────────────────────────────────
              widget.adsMarket == ""
                  ? const SizedBox()
                  : Row(
                      children: [
                        Icon(Icons.person, color: context.textWhite),
                        SizedBox(width: ScreenUtil().setWidth(10)),
                        Container(
                          padding: EdgeInsets.fromLTRB(
                            ScreenUtil().setSp(10),
                            0,
                            0,
                            0,
                          ),
                          alignment: Alignment.centerLeft,
                          height: ScreenUtil().setHeight(25),
                          width: ScreenUtil().setWidth(310),
                          decoration: BoxDecoration(
                            color: Colors.grey[800],
                            borderRadius: BorderRadius.all(
                              Radius.circular(ScreenUtil().setSp(10)),
                            ),
                          ),
                          child: CustomFont(
                            text: 'Write a comment...',
                            fontSize: ScreenUtil().setSp(11),
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
              widget.adsMarket != ""
                  ? Container(
                      padding: EdgeInsets.all(5.sp),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomFont(
                                text: 'SHOP DETAILS',
                                fontSize: 12.sp,
                                color: context.textWhite,
                              ),
                              CustomFont(
                                text: widget.adsMarket,
                                fontSize: 12.sp,
                                color: context.textWhite,
                                fontWeight: FontWeight.bold,
                              ),
                            ],
                          ),
                          CustomInkwellButton(
                            width: 80.w,
                            height: 40.h,
                            icon: const Icon(
                              Icons.arrow_right_alt,
                              color: fbLightPrimary,
                            ),
                            onTap: _openDetail,
                          ),
                        ],
                      ),
                    )
                  : const SizedBox(),
              widget.adsMarket == ""
                  ? const SizedBox()
                  : SizedBox(height: ScreenUtil().setHeight(10)),
              widget.adsMarket == ""
                  ? const SizedBox()
                  : CustomFont(
                      text: "View comments",
                      fontSize: ScreenUtil().setSp(12),
                      fontWeight: FontWeight.bold,
                      color: context.textWhite,
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
