import '../providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../constants.dart';
import '../services/user_service.dart';
import '../widgets/custom_font.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isDarkMode = true;
  bool _notificationsEnabled = true;
  bool _isSigningOut = false;

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.cardBg,
        title: const Text(
          'Sign Out',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to sign out?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: context.primary),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Sign Out', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isSigningOut = true);
    await UserService.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final user = UserService.currentUser;
    final displayName = UserService.displayName();

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.darkPrimary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.settings, color: context.primary, size: 22),
            SizedBox(width: ScreenUtil().setWidth(8)),
            CustomFont(
              text: 'Settings',
              fontSize: ScreenUtil().setSp(20),
              color: context.textWhite,
            ),
          ],
        ),
      ),
      body: _isSigningOut
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(context.primary),
              ),
            )
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Account Header Card ──────────────────────────────────
                  Container(
                    margin: EdgeInsets.all(ScreenUtil().setWidth(16)),
                    padding: EdgeInsets.all(ScreenUtil().setWidth(16)),
                    decoration: BoxDecoration(
                      color: context.cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: context.primary.withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: context.primary.withValues(alpha: 0.15),
                          backgroundImage: (user?.profileImage.isNotEmpty ?? false)
                              ? NetworkImage(user!.profileImage)
                              : null,
                          child: (user?.profileImage.isEmpty ?? true)
                              ? Icon(
                                  Icons.person,
                                  size: 34,
                                  color: context.primary,
                                )
                              : null,
                        ),
                        SizedBox(width: ScreenUtil().setWidth(14)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                style: TextStyle(
                                  fontSize: ScreenUtil().setSp(17),
                                  fontWeight: FontWeight.bold,
                                  color: context.textWhite,
                                ),
                              ),
                              if (user?.username.isNotEmpty ?? false)
                                Text(
                                  '@${user!.username}',
                                  style: TextStyle(
                                    fontSize: ScreenUtil().setSp(13),
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              if (user?.email.isNotEmpty ?? false)
                                Text(
                                  user!.email,
                                  style: TextStyle(
                                    fontSize: ScreenUtil().setSp(12),
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── Section: Account ─────────────────────────────────────
                  _sectionHeader('Account'),
                  _settingsTile(
                    icon: Icons.person_outline,
                    title: 'Username',
                    trailing: Text(
                      user?.username ?? UserService.userName,
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: ScreenUtil().setSp(13),
                      ),
                    ),
                  ),
                  _settingsTile(
                    icon: Icons.email_outlined,
                    title: 'Email',
                    trailing: Text(
                      user?.email.isNotEmpty == true
                          ? user!.email
                          : 'Not available',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: ScreenUtil().setSp(13),
                      ),
                    ),
                  ),
                  _settingsTile(
                    icon: Icons.badge_outlined,
                    title: 'User ID',
                    trailing: Text(
                      user?.id.isNotEmpty == true ? '#${user!.id}' : '—',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: ScreenUtil().setSp(13),
                      ),
                    ),
                  ),

                  SizedBox(height: ScreenUtil().setHeight(8)),

                  // ── Section: Preferences ─────────────────────────────────
                  _sectionHeader('Preferences'),
                  _settingsTile(
                    icon: Icons.dark_mode_outlined,
                    title: 'Dark Mode',
                    trailing: Switch(
                      value: _isDarkMode,
                      activeThumbColor: context.primary,
                      onChanged: (val) => setState(() => _isDarkMode = val),
                    ),
                  ),
                  _settingsTile(
                    icon: Icons.notifications_outlined,
                    title: 'Notifications',
                    trailing: Switch(
                      value: _notificationsEnabled,
                      activeThumbColor: context.primary,
                      onChanged: (val) =>
                          setState(() => _notificationsEnabled = val),
                    ),
                  ),

                  SizedBox(height: ScreenUtil().setHeight(8)),

                  // ── Section: About ───────────────────────────────────────
                  _sectionHeader('About'),
                  _settingsTile(
                    icon: Icons.info_outline,
                    title: 'App Version',
                    trailing: Text(
                      'v0.1.0',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: ScreenUtil().setSp(13),
                      ),
                    ),
                  ),
                  _settingsTile(
                    icon: Icons.code,
                    title: 'Powered by',
                    trailing: Text(
                      'DummyJSON API',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: ScreenUtil().setSp(13),
                      ),
                    ),
                  ),

                  SizedBox(height: ScreenUtil().setHeight(24)),

                  // ── Sign Out Button ───────────────────────────────────────
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: ScreenUtil().setWidth(16),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _signOut,
                        icon: const Icon(Icons.logout, color: Colors.white),
                        label: Text(
                          'Sign Out',
                          style: TextStyle(
                            fontSize: ScreenUtil().setSp(16),
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade700,
                          padding: EdgeInsets.symmetric(
                            vertical: ScreenUtil().setHeight(14),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 4,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: ScreenUtil().setHeight(40)),
                ],
              ),
            ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        ScreenUtil().setWidth(16),
        ScreenUtil().setHeight(12),
        0,
        ScreenUtil().setHeight(4),
      ),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: ScreenUtil().setSp(11),
          fontWeight: FontWeight.bold,
          color: context.primary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required String title,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: ScreenUtil().setWidth(16),
          vertical: ScreenUtil().setHeight(3),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: ScreenUtil().setWidth(14),
          vertical: ScreenUtil().setHeight(12),
        ),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, color: context.primary, size: 22),
            SizedBox(width: ScreenUtil().setWidth(14)),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: ScreenUtil().setSp(15),
                  color: context.textWhite,
                ),
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }
}