import '../providers/theme_provider.dart';
import 'package:braza_advmobprog_longexam1/constants.dart';
import 'package:braza_advmobprog_longexam1/services/user_service.dart';
import 'package:braza_advmobprog_longexam1/widgets/custom_dialogs.dart';
import 'package:braza_advmobprog_longexam1/widgets/custom_font.dart';
import 'package:braza_advmobprog_longexam1/widgets/custom_inkwell_button.dart';
import 'package:braza_advmobprog_longexam1/widgets/custom_textformfield.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final usernameController = TextEditingController(text: 'Joshua');
  final passwordController = TextEditingController(text: 'Joshua123');
  final formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  Future<void> _signIn() async {
    final username = usernameController.text.trim();
    final password = passwordController.text;

    if (username.isEmpty) {
      customDialog(
        context,
        title: 'Missing field',
        content: 'Please enter your username or email.',
      );
      return;
    }
    if (password.isEmpty) {
      customDialog(
        context,
        title: 'Missing field',
        content: 'Please enter your password.',
      );
      return;
    }
    if (password.length < 8) {
      customDialog(
        context,
        title: 'Weak password',
        content: 'Password must be at least 8 characters.',
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await UserService.login(username, password);
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      if (!mounted) return;
      String message = e.toString().replaceFirst('Exception: ', '');
      customDialog(
        context,
        title: 'Sign In Failed',
        content: message.isNotEmpty
            ? message
            : 'Invalid username or password. Please try again.',
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: ScreenUtil().setWidth(24)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.pets, size: 72, color: context.primary),
              SizedBox(height: ScreenUtil().setHeight(12)),
              CustomFont(
                text: 'Joshua Book',
                fontSize: ScreenUtil().setSp(28),
                color: context.textWhite,
                fontWeight: FontWeight.bold,
              ),
              SizedBox(height: ScreenUtil().setHeight(6)),
              Text(
                'Log in with your DummyJSON account',
                style: TextStyle(
                  fontSize: ScreenUtil().setSp(12),
                  color: Colors.grey.shade500,
                ),
              ),
              SizedBox(height: ScreenUtil().setHeight(20)),
              Card(
                color: context.cardBg,
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: EdgeInsets.all(ScreenUtil().setWidth(16)),
                  child: Form(
                    key: formKey,
                    child: Column(
                      children: [
                        CustomTextFormField(
                          height: ScreenUtil().setHeight(12),
                          width: ScreenUtil().setWidth(12),
                          controller: usernameController,
                          validator: (value) =>
                              value!.isEmpty ? 'Enter your username' : null,
                          onSaved: (value) =>
                              usernameController.text = value ?? '',
                          fontSize: ScreenUtil().setSp(15),
                          fontColor: context.textWhite,
                          hintTextSize: ScreenUtil().setSp(15),
                          hintText: 'Username (e.g. emilys)',
                        ),
                        SizedBox(height: ScreenUtil().setHeight(12)),
                        CustomTextFormField(
                          height: ScreenUtil().setHeight(12),
                          width: ScreenUtil().setWidth(12),
                          controller: passwordController,
                          isObscure: true,
                          validator: (value) =>
                              value!.isEmpty ? 'Enter your password' : null,
                          onSaved: (value) =>
                              passwordController.text = value ?? '',
                          fontSize: ScreenUtil().setSp(15),
                          fontColor: context.textWhite,
                          hintTextSize: ScreenUtil().setSp(15),
                          hintText: 'Password',
                        ),
                        SizedBox(height: ScreenUtil().setHeight(12)),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {},
                            child: const Text(
                              'Forgot password?',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ),
                        ),
                        SizedBox(height: ScreenUtil().setHeight(8)),
                        _isLoading
                            ? Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: ScreenUtil().setHeight(12),
                                ),
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    context.primary,
                                  ),
                                ),
                              )
                            : CustomInkwellButton(
                                onTap: _signIn,
                                height: ScreenUtil().setHeight(46),
                                width: double.infinity,
                                buttonName: 'Log In',
                                fontSize: ScreenUtil().setSp(16),
                                bgColor: context.primary,
                              ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: ScreenUtil().setHeight(14)),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, '/register'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.primary,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(
                      vertical: ScreenUtil().setHeight(14),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Create New Account',
                    style: TextStyle(
                      fontSize: ScreenUtil().setSp(16),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              SizedBox(height: ScreenUtil().setHeight(12)),
              Text(
                'Tip: Try username "Joshua" password "Joshua123"',
                style: TextStyle(
                  fontSize: ScreenUtil().setSp(11),
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final firstnameController = TextEditingController();
  final lastnameController = TextEditingController();
  final mobilenumController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmpasswordController = TextEditingController();

  void register() {
    if (firstnameController.text.isEmpty ||
        lastnameController.text.isEmpty ||
        mobilenumController.text.isEmpty ||
        usernameController.text.isEmpty ||
        passwordController.text.isEmpty ||
        confirmpasswordController.text.isEmpty) {
      customDialog(
        context,
        title: 'Error',
        content: 'Please fill in all fields.',
      );
      return;
    }

    if (usernameController.text.trim().isEmpty) {
      customDialog(
        context,
        title: 'Invalid username',
        content: 'Please enter a username or email.',
      );
      return;
    }

    if (passwordController.text != confirmpasswordController.text) {
      customDialog(
        context,
        title: 'Password Mismatch',
        content: 'The passwords you entered do not match.',
      );
      return;
    }

    final password = passwordController.text;
    final passwordRegex = RegExp(
      r'^(?=.*[A-Za-z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,}$',
    );
    if (!passwordRegex.hasMatch(password)) {
      customDialog(
        context,
        title: 'Weak password',
        content:
            'Password must be at least 8 characters and include letters, numbers, and a special character.',
      );
      return;
    }

    UserService.setUserName(usernameController.text.trim());
    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: ScreenUtil().setWidth(24)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.pets, size: 72, color: context.primary),
              SizedBox(height: ScreenUtil().setHeight(12)),
              CustomFont(
                text: 'Create Account',
                fontSize: ScreenUtil().setSp(26),
                color: context.textWhite,
                fontWeight: FontWeight.bold,
              ),
              SizedBox(height: ScreenUtil().setHeight(18)),
              Card(
                color: context.cardBg,
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: EdgeInsets.all(ScreenUtil().setWidth(16)),
                  child: Column(
                    children: [
                      _registerField(
                        firstnameController,
                        'First name',
                        'Enter first name',
                      ),
                      SizedBox(height: ScreenUtil().setHeight(10)),
                      _registerField(
                        lastnameController,
                        'Last name',
                        'Enter last name',
                      ),
                      SizedBox(height: ScreenUtil().setHeight(10)),
                      _registerField(
                        mobilenumController,
                        'Mobile Num',
                        'Enter mobile num',
                        maxLength: 11,
                        keyboardType: TextInputType.number,
                      ),
                      SizedBox(height: ScreenUtil().setHeight(10)),
                      _registerField(
                        usernameController,
                        'Username or Email',
                        'Enter username or email',
                      ),
                      SizedBox(height: ScreenUtil().setHeight(10)),
                      _registerField(
                        passwordController,
                        'Password',
                        'Enter password',
                        isObscure: true,
                      ),
                      SizedBox(height: ScreenUtil().setHeight(10)),
                      _registerField(
                        confirmpasswordController,
                        'Confirm Password',
                        'Confirm password',
                        isObscure: true,
                      ),
                      SizedBox(height: ScreenUtil().setHeight(12)),
                      Text(
                        '(Password should be 8 characters, a mixture of letter and numbers consisting of at least one special character with Uppercase and Lowercase letters.)',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: ScreenUtil().setSp(10),
                        ),
                      ),
                      SizedBox(height: ScreenUtil().setHeight(14)),
                      CustomInkwellButton(
                        onTap: register,
                        height: ScreenUtil().setHeight(46),
                        width: double.infinity,
                        fontSize: ScreenUtil().setSp(15),
                        fontWeight: FontWeight.bold,
                        buttonName: 'Create Account',
                        bgColor: context.primary,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: ScreenUtil().setHeight(14)),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Have an account?',
                    style: TextStyle(color: Colors.white70),
                  ),
                  TextButton(
                    onPressed: () =>
                        Navigator.popAndPushNamed(context, '/login'),
                    child: Text(
                      'Log in',
                      style: TextStyle(color: fbLightPrimary),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _registerField(
    TextEditingController controller,
    String hintText,
    String errorText, {
    bool isObscure = false,
    int maxLength = 200,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return CustomTextFormField(
      maxLength: maxLength,
      keyboardType: keyboardType,
      height: ScreenUtil().setHeight(12),
      width: ScreenUtil().setWidth(12),
      onSaved: null,
      fontColor: context.textWhite,
      hintText: hintText,
      validator: (value) => value!.isEmpty ? errorText : null,
      hintTextSize: ScreenUtil().setSp(15),
      fontSize: ScreenUtil().setSp(15),
      controller: controller,
      isObscure: isObscure,
    );
  }
}
