import '../providers/theme_provider.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../widgets/post_card.dart';
import '../services/post_service.dart';
import '../models/post.dart';

class NewsFeedScreen extends StatefulWidget {
  const NewsFeedScreen({super.key});

  @override
  State<NewsFeedScreen> createState() => _NewsFeedScreenState();
}

class _NewsFeedScreenState extends State<NewsFeedScreen> {
  final TextEditingController _textCtrl = TextEditingController();
  final TextEditingController _imageCtrl = TextEditingController();

  void _showCreatePostDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Post'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _textCtrl,
              decoration: const InputDecoration(hintText: 'Write something...'),
            ),
            TextField(
              controller: _imageCtrl,
              decoration: const InputDecoration(hintText: 'Optional image URL'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final content = _textCtrl.text.trim();
              final imageUrl = _imageCtrl.text.trim();
              if (content.isNotEmpty) {
                final newPost = Post(
                  userName: 'You',
                  profileImageAsset: 'assets/icons/Joshua.jpg',
                  postContent: content,
                  date: 'Today',
                  numOfLikes: 0,
                  hasImage: imageUrl.isNotEmpty,
                  imageUrl: imageUrl,
                );
                setState(() {
                  samplePosts.insert(0, newPost);
                  if (imageUrl.isNotEmpty) samplePosts.insert(0, newPost);
                });
                _textCtrl.clear();
                _imageCtrl.clear();
                Navigator.pop(ctx);
              }
            },
            child: const Text('Post'),
          ),
        ],
      ),
    );
  }

  Widget _buildCreatePostCard() {
    return Card(
      color: context.cardBg,
      margin: EdgeInsets.all(12.w),
      child: Padding(
        padding: EdgeInsets.all(12.w),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundImage: AssetImage('assets/icons/Joshua.jpg'),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: GestureDetector(
                onTap: _showCreatePostDialog,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    vertical: 12.h,
                    horizontal: 12.w,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[900],
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    'Create a post',
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                ),
              ),
            ),
            SizedBox(width: 8.w),
            IconButton(
              onPressed: _showCreatePostDialog,
              icon: Icon(Icons.photo_camera, color: context.primary),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> children = [];

    children.add(_buildCreatePostCard());

    for (final p in samplePosts) {
      children.add(
        PostCard(
          userName: p.userName,
          postContent: p.postContent,
          numOfLikes: p.numOfLikes,
          date: p.date,
          imageUrl: p.hasImage ? p.imageUrl : '',
          profileImageUrl: p.profileImageAsset,
        ),
      );
    }

    children.addAll([
      PostCard(
        userName: 'Roben Juanatas',
        postContent: 'Kicking off the holiday season with ICpEP-NCR!',
        numOfLikes: 200,
        date: 'December 2',
      ),
      CarouselSlider(
        options: CarouselOptions(
          enableInfiniteScroll: false,
          height: 308.h,
          padEnds: false,
        ),
        items: carouselItems(),
      ),
      SizedBox(height: 20.h),
    ]);

    return ListView(children: children);
  }

  List<Widget> carouselItems() {
    return [
      PostCard(
        userName: 'Advertisement',
        imageUrl: 'https://picsum.photos/seed/ad1/800/400',
        postContent: '',
        date: 'Advertisement',
        adsMarket: 'Ikaw na ito!',
      ),
      PostCard(
        userName: 'Advertisement',
        imageUrl: 'https://picsum.photos/seed/ad2/800/400',
        postContent: '',
        date: 'Advertisement',
        adsMarket: 'Ikaw na ito!',
      ),
    ];
  }
}
