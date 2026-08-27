import '../providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../constants.dart';
import '../widgets/custom_font.dart';
import '../widgets/custom_button.dart';
import '../widgets/fullscreen_image_viewer.dart';
import '../widgets/loading_animation.dart';
import '../services/user_service.dart';
import '../widgets/post_card.dart';
import '../services/post_service.dart';
import '../models/post.dart';
import '../screens/settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _profileImage = 'assets/icons/Joshua.jpg';
  List<Post> _userPosts = [];
  bool _postsLoading = false;
  // ignore: unused_field
  String? _postsError;

  final Map<String, String> _aboutFields = {
    'Bio': 'kapag ang kape mainit, aba, nakakapaso yon.',
    'Current city': 'Lives in Manila, Philippines',
    'born': 'March 08, 2005',
    'Hobbies': 'Gaming, Playing Basketball, Watching Anime',
    'Senior High School': 'St. John The Baptist Catholic School',
    'College': 'BS Information Technology',
  };

  final List<String> _profilePhotos = List.generate(
    12,
    (i) => 'https://picsum.photos/seed/profile${i + 1}/400/400',
  );

  @override
  void initState() {
    super.initState();
    _initProfile();
  }

  void _initProfile() {
    // Use the real user's profile image if available
    final user = UserService.currentUser;
    if (user != null && user.profileImage.isNotEmpty) {
      _profileImage = user.profileImage;
    }
    _fetchUserPosts();
  }

  Future<void> _fetchUserPosts() async {
    final user = UserService.currentUser;
    if (user == null || user.id.isEmpty) {
      // No logged-in user — fall back to sample posts
      setState(() {
        _userPosts = List.from(samplePosts);
        _postsLoading = false;
      });
      return;
    }

    final userId = int.tryParse(user.id);
    if (userId == null) {
      setState(() {
        _userPosts = List.from(samplePosts);
        _postsLoading = false;
      });
      return;
    }

    setState(() {
      _postsLoading = true;
      _postsError = null;
    });

    try {
      final posts = await PostService().getPostsByUserId(userId);
      if (!mounted) return;
      setState(() {
        _userPosts = posts;
        _postsLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _postsError = 'Could not load posts. Check your connection.';
        _postsLoading = false;
        _userPosts = List.from(samplePosts);
      });
    }
  }

  void _showChangeAvatarSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        final icons = [
          'assets/icons/Joshua.jpg',
          'assets/icons/LouisRiego.jpg',
          'assets/icons/MishaMhae.jpg',
          'assets/icons/ChristopherNaval.jpg',
          'assets/icons/MarkRosagaran.jpg',
          'assets/images/owl.jpg',
        ];
        String urlInput = '';
        return StatefulBuilder(
          builder: (context, setInnerState) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Choose avatar',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: context.textWhite,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 96,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: icons.length,
                      itemBuilder: (ctx, i) {
                        final icon = icons[i];
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _profileImage = icon;
                            });
                            Navigator.of(context).pop();
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(6.0),
                            child: CircleAvatar(
                              radius: 36,
                              backgroundImage: AssetImage(icon),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Or use image URL',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: context.textWhite,
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          style: TextStyle(color: context.textWhite),
                          decoration: InputDecoration(
                            hintText: 'https://...',
                            hintStyle: TextStyle(color: Colors.grey.shade600),
                          ),
                          onChanged: (v) => urlInput = v,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.check, color: context.primary),
                        onPressed: () {
                          if (urlInput.isNotEmpty) {
                            setState(() {
                              _profileImage = urlInput.trim();
                            });
                            Navigator.of(context).pop();
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _profileImage = '';
                      });
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.delete_forever, color: Colors.red),
                    label: const Text(
                      'Remove avatar',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showEditAboutDialog() {
    final controllers = <String, TextEditingController>{};
    _aboutFields.forEach(
      (k, v) => controllers[k] = TextEditingController(text: v),
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: context.cardBg,
          title: const Text('Edit About', style: TextStyle(color: Colors.white)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: _aboutFields.keys.map((k) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                  child: TextField(
                    controller: controllers[k],
                    style: TextStyle(color: context.textWhite),
                    decoration: InputDecoration(
                      labelText: k,
                      labelStyle: TextStyle(color: Colors.grey.shade400),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: context.primary),
              onPressed: () {
                setState(() {
                  controllers.forEach((k, c) {
                    _aboutFields[k] = c.text.trim();
                  });
                });
                Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showAddPostDialog() {
    final textCtrl = TextEditingController();
    final imageCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.cardBg,
        title: const Text('Create Post', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: textCtrl,
              style: TextStyle(color: context.textWhite),
              decoration: const InputDecoration(
                hintText: 'Write something...',
                hintStyle: TextStyle(color: Colors.grey),
              ),
            ),
            TextField(
              controller: imageCtrl,
              style: TextStyle(color: context.textWhite),
              decoration: const InputDecoration(
                hintText: 'Optional image URL',
                hintStyle: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () {
              final content = textCtrl.text.trim();
              final imageUrl = imageCtrl.text.trim();
              if (content.isNotEmpty) {
                final user = UserService.currentUser;
                final newPost = Post(
                  userName: user?.name ?? UserService.displayName(),
                  profileImageAsset: _profileImage.isNotEmpty
                      ? _profileImage
                      : 'assets/icons/Joshua.jpg',
                  postContent: content,
                  date: 'Just now',
                  numOfLikes: 0,
                  hasImage: imageUrl.isNotEmpty,
                  imageUrl: imageUrl,
                );
                setState(() {
                  _userPosts.insert(0, newPost);
                  if (imageUrl.isNotEmpty) {
                    _profilePhotos.insert(0, imageUrl);
                  }
                });
                Navigator.pop(ctx);
              }
            },
            child: Text('Post', style: TextStyle(color: context.primary)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = UserService.currentUser;
    final displayName = UserService.displayName();

    return DefaultTabController(
      length: 3,
      child: Container(
        color: context.bg,
        child: Column(
          children: [
            // Profile Header Section (Scrollable)
            SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Header Stack (Cover Photo and Profile Avatar)
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Cover Photo Container
                      Container(
                        height: 200,
                        decoration: BoxDecoration(
                          color: Colors.grey[900],
                          image: DecorationImage(
                            image: CachedNetworkImageProvider(
                              "https://picsum.photos/412/200?random=1",
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),

                      // Settings button on cover
                      Positioned(
                        top: 10,
                        right: 10,
                        child: GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SettingsScreen(),
                            ),
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(
                              Icons.settings,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),

                      // Profile Avatar Positioned
                      Positioned(
                        bottom: -50,
                        left: ScreenUtil().setWidth(20),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            GestureDetector(
                              onTap: _showChangeAvatarSheet,
                              child: CircleAvatar(
                                radius: 50,
                                backgroundColor: Colors.grey[800],
                                backgroundImage: _profileImage.isNotEmpty
                                    ? (_profileImage.startsWith('http')
                                          ? CachedNetworkImageProvider(
                                              _profileImage,
                                            )
                                          : AssetImage(_profileImage)
                                                as ImageProvider)
                                    : null,
                                child: _profileImage.isEmpty
                                    ? const Icon(
                                        Icons.person,
                                        size: 42,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 8,
                              child: GestureDetector(
                                onTap: _showChangeAvatarSheet,
                                child: CircleAvatar(
                                  radius: 15,
                                  backgroundColor: Colors.grey[800],
                                  child: const Icon(
                                    Icons.camera_alt,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // 2. Profile Details
                  SizedBox(height: ScreenUtil().setHeight(55)),

                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: ScreenUtil().setWidth(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // User Name from API
                        CustomFont(
                          text: displayName,
                          fontWeight: FontWeight.bold,
                          fontSize: ScreenUtil().setSp(20),
                          color: context.textWhite,
                        ),

                        if (user?.email.isNotEmpty ?? false) ...[
                          SizedBox(height: ScreenUtil().setHeight(2)),
                          Text(
                            user!.email,
                            style: TextStyle(
                              fontSize: ScreenUtil().setSp(12),
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],

                        SizedBox(height: ScreenUtil().setHeight(5)),

                        // Followers and Following Row
                        Row(
                          children: [
                            CustomFont(
                              text: '1M',
                              fontSize: ScreenUtil().setSp(15),
                              color: context.textWhite,
                              fontWeight: FontWeight.bold,
                            ),
                            SizedBox(width: ScreenUtil().setWidth(10)),
                            CustomFont(
                              text: 'Followers',
                              fontSize: ScreenUtil().setSp(15),
                              color: Colors.grey.shade100,
                              fontWeight: FontWeight.w100,
                            ),
                            SizedBox(width: ScreenUtil().setWidth(5)),
                            Icon(
                              Icons.circle,
                              size: ScreenUtil().setSp(5),
                              color: Colors.grey,
                            ),
                            SizedBox(width: ScreenUtil().setWidth(5)),
                            CustomFont(
                              text: '1',
                              fontSize: ScreenUtil().setSp(15),
                              color: context.textWhite,
                              fontWeight: FontWeight.bold,
                            ),
                            SizedBox(width: ScreenUtil().setWidth(10)),
                            CustomFont(
                              text: 'Following',
                              fontSize: ScreenUtil().setSp(15),
                              color: Colors.grey,
                              fontWeight: FontWeight.w100,
                            ),
                          ],
                        ),

                        SizedBox(height: ScreenUtil().setHeight(10)),

                        // Action Buttons Row
                        Row(
                          children: [
                            CustomButton(
                              buttonName: 'Edit Profile',
                              onPressed: _showChangeAvatarSheet,
                            ),
                            SizedBox(width: ScreenUtil().setWidth(10)),
                            CustomButton(
                              buttonName: 'Add Post',
                              onPressed: _showAddPostDialog,
                              buttonType: 'outlined',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: ScreenUtil().setHeight(10)),
                ],
              ),
            ),

            // 3. TabBar
            TabBar(
              indicatorColor: context.darkPrimary,
              tabs: [
                Tab(
                  child: CustomFont(
                    text: 'Posts',
                    fontSize: 15,
                    color: context.textWhite,
                  ),
                ),
                Tab(
                  child: CustomFont(
                    text: 'About',
                    fontSize: 15,
                    color: context.textWhite,
                  ),
                ),
                Tab(
                  child: CustomFont(
                    text: 'Photos',
                    fontSize: 15,
                    color: context.textWhite,
                  ),
                ),
              ],
            ),

            // 4. TabBarView
            Expanded(
              child: TabBarView(
                children: [
                  // ── Posts Tab ────────────────────────────────────────────
                  _postsLoading
                      ? Center(
                          child: CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation<Color>(context.primary),
                          ),
                        )
                      : _userPosts.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.article_outlined,
                                size: 48,
                                color: Colors.grey.shade600,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No posts yet',
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          color: context.primary,
                          onRefresh: _fetchUserPosts,
                          child: ListView.builder(
                            itemCount: _userPosts.length,
                            itemBuilder: (ctx, i) {
                              final p = _userPosts[i];
                              return PostCard(
                                postId: p.id,
                                userName: p.userName.isNotEmpty
                                    ? p.userName
                                    : displayName,
                                postContent: p.body.isNotEmpty
                                    ? p.body
                                    : p.postContent,
                                numOfLikes: p.likes > 0
                                    ? p.likes
                                    : p.numOfLikes,
                                date: p.createdAt.isNotEmpty
                                    ? p.createdAt
                                    : p.date,
                                imageUrl: p.hasImage ? p.imageUrl : '',
                                profileImageUrl: _profileImage.isNotEmpty
                                    ? _profileImage
                                    : p.profileImageAsset,
                              );
                            },
                          ),
                        ),

                  // ── About Tab ────────────────────────────────────────────
                  Padding(
                    padding: EdgeInsets.all(ScreenUtil().setSp(16)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: CustomFont(
                                text: 'About',
                                fontSize: ScreenUtil().setSp(18),
                                fontWeight: FontWeight.bold,
                                color: context.textWhite,
                              ),
                            ),
                            ElevatedButton(
                              onPressed: _showEditAboutDialog,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: context.primary,
                              ),
                              child: const Text('Edit'),
                            ),
                          ],
                        ),
                        SizedBox(height: ScreenUtil().setHeight(12)),
                        ..._aboutFields.entries.map(
                          (e) => Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: ScreenUtil().setSp(6),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: ScreenUtil().setWidth(100),
                                  child: CustomFont(
                                    text: '${e.key}:',
                                    fontSize: ScreenUtil().setSp(14),
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey[500]!,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: CustomFont(
                                    text: e.value.isNotEmpty ? e.value : '—',
                                    fontSize: ScreenUtil().setSp(14),
                                    color: context.textWhite,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── Photos Tab ───────────────────────────────────────────
                  GridView.builder(
                    padding: EdgeInsets.all(ScreenUtil().setSp(8)),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 4,
                          mainAxisSpacing: 4,
                        ),
                    itemCount: _profilePhotos.length,
                    itemBuilder: (context, index) {
                      final url = _profilePhotos[index];
                      return GestureDetector(
                        onTap: () {
                          if (url.isNotEmpty) {
                            showDialog(
                              context: context,
                              builder: (_) =>
                                  FullscreenImageViewer(imageUrl: url),
                            );
                          }
                        },
                        child: url.startsWith('http')
                            ? CachedNetworkImage(
                                imageUrl: url,
                                fit: BoxFit.cover,
                                progressIndicatorBuilder: (c, s, dp) =>
                                    Container(
                                      color: Colors.grey[900],
                                      child: Center(
                                        child: CustomLoadingAnimation(size: 28),
                                      ),
                                    ),
                                errorWidget: (c, s, e) => Container(
                                  color: Colors.grey[900],
                                  child: Icon(
                                    Icons.error,
                                    color: context.primary,
                                  ),
                                ),
                              )
                            : Image.asset(url, fit: BoxFit.cover),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}