import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/services/auth_service.dart';
import '../home/home_screen.dart';
import 'login_screen.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() => _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  final AuthService _auth = AuthService();
  Timer? _pollTimer;
  Timer? _cooldownTimer;
  bool _checking = false;
  bool _resending = false;
  int _resendCooldown = 0;

  @override
  void initState() {
    super.initState();
    _startAutoPoll();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  void _startAutoPoll() {
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      final verified = await _auth.reloadAndCheckVerified();
      if (verified && mounted) {
        _pollTimer?.cancel();
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
          (_) => false,
        );
      }
    });
  }

  Future<void> _checkManually() async {
    setState(() => _checking = true);
    final verified = await _auth.reloadAndCheckVerified();
    if (!mounted) return;
    setState(() => _checking = false);

    if (verified) {
      _pollTimer?.cancel();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (_) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Email not verified yet. Please check your inbox and spam folder."),
        ),
      );
    }
  }

  Future<void> _resendEmail() async {
    if (_resendCooldown > 0 || _resending) return;
    setState(() => _resending = true);
    final error = await _auth.sendEmailVerification();
    if (!mounted) return;
    setState(() => _resending = false);

    if (error == null) {
      setState(() => _resendCooldown = 30);
      _cooldownTimer?.cancel();
      _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted || _resendCooldown <= 1) {
          timer.cancel();
          if (mounted) setState(() => _resendCooldown = 0);
        } else {
          setState(() => _resendCooldown--);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Verification email sent. Check your inbox.")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppTheme.alertRed),
      );
    }
  }

  Future<void> _signOut() async {
    _pollTimer?.cancel();
    await _auth.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final email = _auth.currentUser?.email ?? 'your email';

    return Scaffold(
      backgroundColor: AppTheme.softGrey,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),

              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  gradient: AppTheme.heroGradient,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryTeal.withValues(alpha: 0.25),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.mark_email_unread_rounded,
                  color: Colors.white,
                  size: 40,
                ),
              ).animate().fadeIn(duration: 350.ms).scale(begin: const Offset(0.9, 0.9)),

              const SizedBox(height: 24),

              const Text(
                "Verify Your Email",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.darkNavy,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "We sent a verification link to",
                style: const TextStyle(fontSize: 14, color: AppTheme.mutedText),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.tealSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.primaryTeal.withValues(alpha: 0.2)),
                ),
                child: Text(
                  email,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryTealDark,
                  ),
                ),
              ),

              const SizedBox(height: 28),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppTheme.borderLight),
                ),
                child: Column(
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.security_rounded, color: AppTheme.primaryTeal, size: 20),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Open the link in your email to unlock DilProtek. This page updates automatically once verified.",
                            style: TextStyle(
                              fontSize: 13,
                              color: AppTheme.slateText,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _checking ? null : _checkManually,
                        child: _checking
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.2,
                                ),
                              )
                            : const Text("I've Verified — Continue"),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton(
                        onPressed: (_resendCooldown > 0 || _resending) ? null : _resendEmail,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppTheme.borderLight),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          foregroundColor: AppTheme.darkNavy,
                        ),
                        child: Text(
                          _resendCooldown > 0
                              ? "Resend email in ${_resendCooldown}s"
                              : (_resending ? "Sending..." : "Resend Verification Email"),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              TextButton.icon(
                onPressed: _signOut,
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text("Use a different account"),
                style: TextButton.styleFrom(foregroundColor: AppTheme.mutedText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
