import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/themes/app_theme.dart';
import '../../widgets/app_widgets.dart';

class AccountProfileScreen extends StatefulWidget {
  const AccountProfileScreen({super.key});

  @override
  State<AccountProfileScreen> createState() => _AccountProfileScreenState();
}

class _AccountProfileScreenState extends State<AccountProfileScreen> {
  final _emailController = TextEditingController();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    _emailController.text = user?.email ?? '';
  }

  Future<void> _save() async {
    final isPasswordValid =
        _currentPasswordController.text.isNotEmpty &&
        _newPasswordController.text.isNotEmpty &&
        _confirmPasswordController.text.isNotEmpty &&
        _newPasswordController.text == _confirmPasswordController.text;

    if (!isPasswordValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete and confirm your new password.'),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
      return;
    }

    if (_newPasswordController.text.trim().length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('New password must be at least 6 characters.'),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No active account found. Please sign in again.'),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: _currentPasswordController.text.trim(),
      );

      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(_newPasswordController.text.trim());

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account password updated successfully.')),
      );

      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
      setState(() {});
    } on FirebaseAuthException catch (error) {
      if (!mounted) {
        return;
      }

      String message;
      if (error.code == 'wrong-password' ||
          error.code == 'invalid-credential') {
        message = 'Current password is incorrect.';
      } else if (error.code == 'weak-password') {
        message = 'New password is too weak.';
      } else if (error.code == 'requires-recent-login') {
        message = 'Please log out and sign in again before changing password.';
      } else {
        message = error.message ?? 'Failed to update password.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: [
            const CompactDetailHeader(title: 'Account Profile'),
            PageScrollBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ACCOUNT ID (EMAIL)',
                    style: AppTextStyles.subtitle.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.9,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 8),
                  CustomTextField(
                    hintText: 'Business Email',
                    controller: _emailController,
                    readOnly: true,
                    suffixIcon: Icons.verified_user_outlined,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'PASSWORD CHANGE',
                    style: AppTextStyles.subtitle.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.9,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                    decoration: AppComponentStyles.elevatedCardDecoration(
                      radius: 16,
                    ),
                    child: Column(
                      children: [
                        CustomTextField(
                          hintText: 'Current Password',
                          prefixIcon: Icons.lock_outline_rounded,
                          obscureText: true,
                          controller: _currentPasswordController,
                        ),
                        const SizedBox(height: 10),
                        CustomTextField(
                          hintText: 'New Password',
                          prefixIcon: Icons.lock_outline_rounded,
                          obscureText: true,
                          controller: _newPasswordController,
                        ),
                        const SizedBox(height: 10),
                        CustomTextField(
                          hintText: 'Confirm New Password',
                          prefixIcon: Icons.lock_outline_rounded,
                          obscureText: true,
                          controller: _confirmPasswordController,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    text: _isSaving ? 'Saving...' : 'Save Changes',
                    onPressed: _isSaving ? () {} : _save,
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
