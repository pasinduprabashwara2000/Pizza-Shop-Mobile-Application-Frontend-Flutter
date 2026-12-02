import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import 'home_screen.dart';

class _PizzaColors {
  static const tomato = Color(0xFFD9381E);
  static const tomatoDark = Color(0xFFA82410);
  static const orange = Color(0xFFFF8A00);
  static const cheese = Color(0xFFFFC94D);
  static const cream = Color(0xFFFFF4E8);
  static const basil = Color(0xFF2E7D32);
  static const text = Color(0xFF3B1F14);
}

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _acceptTerms = false;
  bool _termsError = false;

  double _strength = 0;

  late final AnimationController _entranceController;
  late final AnimationController _loopController;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  late final Animation<double> _badgeScale;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _loopController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();

    _fade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.2, 1, curve: Curves.easeOut),
    );

    _slide = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.2, 1, curve: Curves.easeOutCubic),
      ),
    );

    _badgeScale = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0, 0.6, curve: Curves.elasticOut),
    );

    passwordController.addListener(_updateStrength);
    _entranceController.forward();
  }

  @override
  void dispose() {
    passwordController.removeListener(_updateStrength);
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    _entranceController.dispose();
    _loopController.dispose();
    super.dispose();
  }

  void _updateStrength() {
    final p = passwordController.text;
    double score = 0;

    if (p.length >= 8) score += 0.25;
    if (p.length >= 12) score += 0.15;
    if (RegExp(r'[A-Z]').hasMatch(p) && RegExp(r'[a-z]').hasMatch(p)) {
      score += 0.2;
    }
    if (RegExp(r'\d').hasMatch(p)) score += 0.2;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(p)) score += 0.2;

    setState(() => _strength = score.clamp(0.0, 1.0));
  }

  Color get _strengthColor {
    if (_strength < 0.4) return _PizzaColors.tomato;
    if (_strength < 0.75) return _PizzaColors.orange;
    return _PizzaColors.basil;
  }

  String get _strengthLabel {
    if (passwordController.text.isEmpty) return 'Use 8+ characters';
    if (_strength < 0.4) return 'Weak - needs more toppings';
    if (_strength < 0.75) return 'Getting tasty';
    return 'Strong - perfectly baked';
  }

  Future<void> signup() async {
    FocusScope.of(context).unfocus();

    final formValid = _formKey.currentState!.validate();

    if (!_acceptTerms) {
      setState(() => _termsError = true);
    }

    if (!formValid || !_acceptTerms) {
      return;
    }

    final auth = context.read<AuthProvider>();

    final success = await auth.signup(
      nameController.text.trim(),
      emailController.text.trim(),
      passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      Navigator.pushAndRemoveUntil(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, __, ___) => const HomeScreen(),
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: _PizzaColors.tomatoDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text(auth.errorMessage ?? 'Signup failed'),
              ),
            ],
          ),
        ),
      );
    }
  }

  InputDecoration _fieldDecoration({
    required String label,
    required IconData icon,
    Widget? suffix,
  }) {
    OutlineInputBorder border(Color color, [double width = 1.4]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: _PizzaColors.text.withOpacity(0.6)),
      floatingLabelStyle: const TextStyle(
        color: _PizzaColors.tomato,
        fontWeight: FontWeight.w600,
      ),
      prefixIcon: Icon(icon, color: _PizzaColors.tomato),
      suffixIcon: suffix,
      filled: true,
      fillColor: _PizzaColors.cream,
      contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      border: border(Colors.transparent),
      enabledBorder: border(Colors.transparent),
      focusedBorder: border(_PizzaColors.tomato, 1.8),
      errorBorder: border(_PizzaColors.tomatoDark),
      focusedErrorBorder: border(_PizzaColors.tomatoDark, 1.8),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'Create Account',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.5),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              Color(0xFFFF8A3D),
              _PizzaColors.tomato,
              Color(0xFF8E1B0C),
            ],
          ),
        ),
        child: Stack(
          children: [
            ..._buildFloatingToppings(),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 20),
                        FadeTransition(
                          opacity: _fade,
                          child: SlideTransition(
                            position: _slide,
                            child: _buildCard(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return ScaleTransition(
      scale: _badgeScale,
      child: Column(
        children: [
          Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFE08A), _PizzaColors.cheese],
              ),
              boxShadow: [
                BoxShadow(
                  color: _PizzaColors.orange.withOpacity(0.55),
                  blurRadius: 40,
                  spreadRadius: 3,
                ),
              ],
            ),
            child: AnimatedBuilder(
              animation: _loopController,
              builder: (context, child) {
                return Transform.rotate(
                  angle: math.sin(_loopController.value * 2 * math.pi * 12) *
                      0.12,
                  child: child,
                );
              },
              child: const Icon(
                Icons.local_pizza_rounded,
                size: 56,
                color: _PizzaColors.tomato,
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Join the Pizza Party!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
              shadows: [
                Shadow(
                  color: Colors.black38,
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Create an account for exclusive deals & fast checkout',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 13.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Consumer<AuthProvider>(
        builder: (context, auth, child) {
          return Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Name
                TextFormField(
                  controller: nameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  decoration: _fieldDecoration(
                    label: 'Full Name',
                    icon: Icons.person_outline,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length < 2) {
                      return 'Enter your name';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Email
                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  decoration: _fieldDecoration(
                    label: 'Email',
                    icon: Icons.email_outlined,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter your email';
                    }

                    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                    if (!emailRegex.hasMatch(value.trim())) {
                      return 'Enter a valid email';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Password
                TextFormField(
                  controller: passwordController,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newPassword],
                  decoration: _fieldDecoration(
                    label: 'Password',
                    icon: Icons.lock_outline,
                    suffix: IconButton(
                      onPressed: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: _PizzaColors.text.withOpacity(0.5),
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.length < 8) {
                      return 'Password must be at least 8 characters';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 10),

                _buildStrengthMeter(),

                const SizedBox(height: 16),

                // Confirm password
                TextFormField(
                  controller: confirmController,
                  obscureText: _obscureConfirm,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => auth.isLoading ? null : signup(),
                  decoration: _fieldDecoration(
                    label: 'Confirm Password',
                    icon: Icons.verified_user_outlined,
                    suffix: IconButton(
                      onPressed: () {
                        setState(() => _obscureConfirm = !_obscureConfirm);
                      },
                      icon: Icon(
                        _obscureConfirm
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: _PizzaColors.text.withOpacity(0.5),
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Confirm your password';
                    }

                    if (value != passwordController.text) {
                      return 'Passwords do not match';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 14),

                // Terms
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () {
                    setState(() {
                      _acceptTerms = !_acceptTerms;
                      if (_acceptTerms) _termsError = false;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 28,
                          width: 28,
                          child: Checkbox(
                            value: _acceptTerms,
                            activeColor: _PizzaColors.tomato,
                            side: BorderSide(
                              color: _termsError
                                  ? _PizzaColors.tomatoDark
                                  : Colors.grey.shade500,
                              width: 1.6,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            onChanged: (v) {
                              setState(() {
                                _acceptTerms = v ?? false;
                                if (_acceptTerms) _termsError = false;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              _termsError
                                  ? 'Please accept the Terms & Privacy Policy to continue'
                                  : 'I agree to the Terms of Service and Privacy Policy',
                              style: TextStyle(
                                fontSize: 13,
                                color: _termsError
                                    ? _PizzaColors.tomatoDark
                                    : _PizzaColors.text.withOpacity(0.75),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                _buildSignupButton(auth),

                const SizedBox(height: 10),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already have an account?',
                      style: TextStyle(
                        color: _PizzaColors.text.withOpacity(0.7),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Login',
                        style: TextStyle(
                          color: _PizzaColors.tomato,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStrengthMeter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: _strength),
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            builder: (context, value, _) {
              return LinearProgressIndicator(
                value: value,
                minHeight: 7,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation(_strengthColor),
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _strengthLabel,
          style: TextStyle(
            fontSize: 12,
            color: passwordController.text.isEmpty
                ? Colors.grey.shade600
                : _strengthColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildSignupButton(AuthProvider auth) {
    final disabled = auth.isLoading;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: disabled ? 0.8 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [_PizzaColors.orange, _PizzaColors.tomato],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: _PizzaColors.tomato.withOpacity(0.45),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: disabled ? null : signup,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: disabled
                      ? const SizedBox(
                          key: ValueKey('loading'),
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: Colors.white,
                          ),
                        )
                      : const Row(
                          key: ValueKey('label'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.restaurant_menu_rounded,
                                color: Colors.white),
                            SizedBox(width: 10),
                            Text(
                              'Create Account',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFloatingToppings() {
    final items = <_Topping>[
      _Topping(0.85, 0.10, Icons.local_pizza_rounded, 44, 0.0),
      _Topping(0.05, 0.14, Icons.eco_rounded, 32, 1.4),
      _Topping(0.06, 0.45, Icons.local_pizza_rounded, 34, 2.5),
      _Topping(0.90, 0.48, Icons.circle, 22, 3.3),
      _Topping(0.10, 0.78, Icons.eco_rounded, 30, 4.1),
      _Topping(0.84, 0.82, Icons.local_pizza_rounded, 40, 5.2),
      _Topping(0.45, 0.95, Icons.circle, 24, 0.9),
    ];

    return items.map((t) {
      return AnimatedBuilder(
        animation: _loopController,
        builder: (context, _) {
          final size = MediaQuery.of(context).size;
          final phase = _loopController.value * 2 * math.pi * 6 + t.phase;

          return Positioned(
            left: size.width * t.x + math.cos(phase) * 6,
            top: size.height * t.y + math.sin(phase) * 10,
            child: Transform.rotate(
              angle: phase * 0.25,
              child: Icon(
                t.icon,
                size: t.size,
                color: Colors.white.withOpacity(0.13),
              ),
            ),
          );
        },
      );
    }).toList();
  }
}

class _Topping {
  final double x;
  final double y;
  final IconData icon;
  final double size;
  final double phase;

  _Topping(this.x, this.y, this.icon, this.size, this.phase);
}