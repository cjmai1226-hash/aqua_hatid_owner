import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/themes/app_theme.dart';
import '../widgets/app_widgets.dart';
import '../widgets/wave_header.dart';
import '../navigation_layout_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.initialMessage});

  final String? initialMessage;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSigningIn = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final message = widget.initialMessage?.trim();
      if (!mounted || message == null || message.isEmpty) {
        return;
      }
      _showMessage(message);
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showMessage('Please enter your email and password.');
      return;
    }

    setState(() => _isSigningIn = true);

    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = credential.user!.uid;
      final snapshot = await FirebaseFirestore.instance
          .collection('station_applications')
          .doc(uid)
          .get(const GetOptions(source: Source.server));

      if (!snapshot.exists) {
        await FirebaseAuth.instance.signOut();
        if (!mounted) {
          return;
        }
        _showMessage('This account is not registered as a station owner.');
        return;
      }

      final role = snapshot.data()?['role'] as String?;
      final status = snapshot.data()?['status'] as String?;

      final normalizedRole = role?.trim().toLowerCase();
      final normalizedStatus = status?.trim().toLowerCase();

      if (normalizedRole == 'customer' || normalizedRole == 'user') {
        await FirebaseAuth.instance.signOut();
        if (!mounted) {
          return;
        }
        _showMessage(
          'This is a customer account. Please use the customer app.',
        );
        return;
      }

      if (normalizedRole != 'owner') {
        await FirebaseAuth.instance.signOut();
        if (!mounted) {
          return;
        }
        _showMessage('This app is for station owner accounts only.');
        return;
      }

      if (normalizedStatus != 'approved') {
        await FirebaseAuth.instance.signOut();
        if (!mounted) {
          return;
        }
        _showMessage('Your application is still in review.');
        return;
      }

      if (!mounted) {
        return;
      }

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const NavigationLayoutScreen()),
      );
    } on FirebaseAuthException catch (error) {
      _showMessage(error.message ?? 'Sign in failed.');
    } catch (_) {
      _showMessage('Something went wrong. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _isSigningIn = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WaveHeader(
                height: 260,
                useWave: true,
                child: Padding(
                  padding: const EdgeInsets.only(top: 70),
                  child: Column(
                    children: [
                      Center(
                        child: Text(
                          'AquaHatid',
                          style: AppTextStyles.headerTitle.copyWith(
                            fontSize: 52,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Center(
                        child: Text(
                          'OWNER PORTAL',
                          style: AppTextStyles.headerSubtitle.copyWith(
                            fontSize: 18,
                            letterSpacing: 2.4,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(34, 32, 34, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Business Login',
                      style: AppTextStyles.title.copyWith(
                        fontSize: 24,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Manage your water station',
                      style: AppTextStyles.subtitle,
                    ),
                    const SizedBox(height: 30),
                    CustomTextField(
                      hintText: 'Business Email',
                      prefixIcon: Icons.email,
                      keyboardType: TextInputType.emailAddress,
                      controller: _emailController,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      hintText: 'Password',
                      prefixIcon: Icons.lock,
                      obscureText: true,
                      controller: _passwordController,
                    ),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      text: _isSigningIn
                          ? 'Signing In...'
                          : 'Sign In to Portal',
                      onPressed: _isSigningIn ? () {} : _handleSignIn,
                    ),
                    const SizedBox(height: 30),
                    Center(
                      child: Wrap(
                        children: [
                          Text(
                            'Want to partner with us? ',
                            style: AppTextStyles.subtitle.copyWith(
                              fontSize: 16,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const RegisterScreen(),
                                ),
                              );
                            },
                            child: Text(
                              'Register Station',
                              style: AppTextStyles.linkText.copyWith(
                                color: AppColors.primaryBlue,
                                fontSize: 16,
                                decorationColor: AppColors.primaryBlue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
