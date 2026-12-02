import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import 'home_screen.dart';
import 'signup_screen.dart';

// ---------------------------------------------------------------------------
// Theme colors
// ---------------------------------------------------------------------------
class _PizzaColors {
  static const tomato = Color(0xFFD9381E);
  static const tomatoDark = Color(0xFFA82410);
  static const orange = Color(0xFFFF8A00);
  static const cheese = Color(0xFFFFC94D);
  static const crust = Color(0xFFE0A458);
  static const cream = Color(0xFFFFF4E8);
  static const basil = Color(0xFF2E7D32);
  static const text = Color(0xFF3B1F14);
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _rememberMe = false;

  late final AnimationController _entranceController;
  late final AnimationController _loopController;

  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  late final Animation<double> _heroScale;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _loopController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();

    _fade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.25, 1, curve: Curves.easeOut),
    );

    _slide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.25, 1, curve: Curves.easeOutCubic),
      ),
    );

    _heroScale = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0, 0.6, curve: Curves.elasticOut),
    );

    _entranceController.forward();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    _entranceController.dispose();
    _loopController.dispose();
    super.dispose();
  }

  Future<void> login() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final auth = context.read<AuthProvider>();

    final success = await auth.login(
      emailController.text.trim(),
      passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, __, ___) => const HomeScreen(),
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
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
                child: Text(auth.errorMessage ?? 'Login failed'),
              ),
            ],
          ),
        ),
      );
    }
  }

  void _comingSoon(String label) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        content: Text('$label is coming soon'),
      ),
    );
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
      resizeToAvoidBottomInset: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFF6A3D),
              _PizzaColors.tomato,
              Color(0xFF8E1B0C),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Floating background decorations
            ..._buildFloatingToppings(),

            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildHero(),
                        const SizedBox(height: 22),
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

  // -------------------------------------------------------------------------
  // Hero: rotating pizza + brand title
  // -------------------------------------------------------------------------
  Widget _buildHero() {
    return ScaleTransition(
      scale: _heroScale,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _PizzaColors.orange.withOpacity(0.55),
                  blurRadius: 50,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: AnimatedBuilder(
              animation: _loopController,
              builder: (context, _) {
                return Transform.rotate(
                  angle: _loopController.value * 2 * math.pi,
                  child: const SizedBox(
                    width: 130,
                    height: 130,
                    child: CustomPaint(painter: _PizzaPainter()),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Slice & Co.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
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
            'Hot, fresh & delivered to your door',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Login card
  // -------------------------------------------------------------------------
  Widget _buildCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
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
                const Text(
                  'Welcome Back! 🍕',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: _PizzaColors.text,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Log in and order your favourite slice',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _PizzaColors.text.withOpacity(0.6),
                  ),
                ),
                const SizedBox(height: 28),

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

                    final emailRegex =
                        RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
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
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  onFieldSubmitted: (_) => auth.isLoading ? null : login(),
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
                    if (value == null || value.isEmpty) {
                      return 'Enter your password';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 8),

                // Remember me + forgot password
                Row(
                  children: [
                    SizedBox(
                      height: 32,
                      width: 32,
                      child: Checkbox(
                        value: _rememberMe,
                        activeColor: _PizzaColors.tomato,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        onChanged: (v) {
                          setState(() => _rememberMe = v ?? false);
                        },
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'Remember me',
                      style: TextStyle(color: _PizzaColors.text),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => _comingSoon('Password reset'),
                      child: const Text(
                        'Forgot password?',
                        style: TextStyle(
                          color: _PizzaColors.tomato,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                _buildLoginButton(auth),

                const SizedBox(height: 22),

                // Divider
                Row(
                  children: [
                    Expanded(
                      child: Divider(color: Colors.grey.shade300),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'or continue with',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Divider(color: Colors.grey.shade300),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                Row(
                  children: [
                    Expanded(
                      child: _socialButton(
                        icon: Icons.g_mobiledata_rounded,
                        label: 'Google',
                        onTap: () => _comingSoon('Google sign-in'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _socialButton(
                        icon: Icons.apple,
                        label: 'Apple',
                        onTap: () => _comingSoon('Apple sign-in'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // Sign up
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "New to Slice & Co.?",
                      style: TextStyle(
                        color: _PizzaColors.text.withOpacity(0.7),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SignupScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        'Sign up',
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

  Widget _buildLoginButton(AuthProvider auth) {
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
            onTap: disabled ? null : login,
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
                            Icon(Icons.local_pizza_rounded,
                                color: Colors.white),
                            SizedBox(width: 10),
                            Text(
                              'Login',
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

  Widget _socialButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 26, color: _PizzaColors.text),
      label: Text(
        label,
        style: const TextStyle(
          color: _PizzaColors.text,
          fontWeight: FontWeight.w600,
        ),
      ),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12),
        side: BorderSide(color: Colors.grey.shade300, width: 1.4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Floating background toppings
  // -------------------------------------------------------------------------
  List<Widget> _buildFloatingToppings() {
    final items = <_Topping>[
      _Topping(0.06, 0.08, Icons.local_pizza_rounded, 46, 0.0),
      _Topping(0.82, 0.06, Icons.eco_rounded, 34, 1.2),
      _Topping(0.88, 0.30, Icons.local_pizza_rounded, 30, 2.4),
      _Topping(0.04, 0.38, Icons.circle, 22, 3.1),
      _Topping(0.90, 0.62, Icons.eco_rounded, 28, 4.0),
      _Topping(0.08, 0.70, Icons.local_pizza_rounded, 38, 5.0),
      _Topping(0.76, 0.88, Icons.circle, 26, 0.7),
      _Topping(0.20, 0.92, Icons.eco_rounded, 30, 2.0),
    ];

    return items.map((t) {
      return AnimatedBuilder(
        animation: _loopController,
        builder: (context, _) {
          final size = MediaQuery.of(context).size;
          final phase = _loopController.value * 2 * math.pi * 6 + t.phase;
          final dy = math.sin(phase) * 10;
          final dx = math.cos(phase) * 6;

          return Positioned(
            left: size.width * t.x + dx,
            top: size.height * t.y + dy,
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

// ---------------------------------------------------------------------------
// Custom painted pizza
// ---------------------------------------------------------------------------
class _PizzaPainter extends CustomPainter {
  const _PizzaPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;

    // Drop shadow
    canvas.drawCircle(
      center.translate(0, 4),
      r,
      Paint()
        ..color = Colors.black.withOpacity(0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // Crust
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFF2BE72), _PizzaColors.crust, Color(0xFFB9772E)],
          stops: [0.6, 0.85, 1],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );

    // Sauce
    canvas.drawCircle(
      center,
      r * 0.88,
      Paint()..color = const Color(0xFFC62E17),
    );

    // Cheese
    canvas.drawCircle(
      center,
      r * 0.82,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFFFE08A), _PizzaColors.cheese, Color(0xFFF2A93B)],
        ).createShader(Rect.fromCircle(center: center, radius: r * 0.82)),
    );

    // Slice lines
    final slicePaint = Paint()
      ..color = const Color(0xFFB9772E).withOpacity(0.45)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      canvas.drawLine(
        center,
        center + Offset(math.cos(a), math.sin(a)) * (r * 0.84),
        slicePaint,
      );
    }

    // Pepperoni
    void pepperoni(Offset c, double radius) {
      canvas.drawCircle(c, radius, Paint()..color = const Color(0xFFB3261E));
      canvas.drawCircle(
        c,
        radius * 0.7,
        Paint()..color = const Color(0xFFD04A36),
      );
      canvas.drawCircle(
        c.translate(-radius * 0.25, -radius * 0.25),
        radius * 0.18,
        Paint()..color = Colors.white.withOpacity(0.25),
      );
    }

    for (int i = 0; i < 8; i++) {
      final a = i * math.pi / 4 + math.pi / 8;
      pepperoni(
        center + Offset(math.cos(a), math.sin(a)) * (r * 0.55),
        r * 0.11,
      );
    }

    for (int i = 0; i < 3; i++) {
      final a = i * 2 * math.pi / 3;
      pepperoni(
        center + Offset(math.cos(a), math.sin(a)) * (r * 0.2),
        r * 0.1,
      );
    }

    // Basil leaves
    final basilPaint = Paint()..color = _PizzaColors.basil;
    for (int i = 0; i < 8; i++) {
      final a = i * math.pi / 4 + math.pi / 4.4;
      final c = center + Offset(math.cos(a), math.sin(a)) * (r * 0.38);
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(a);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: r * 0.16,
          height: r * 0.08,
        ),
        basilPaint,
      );
      canvas.restore();
    }

    // Olives
    final olivePaint = Paint()..color = const Color(0xFF2B2B2B);
    for (int i = 0; i < 6; i++) {
      final a = i * math.pi / 3 + 0.2;
      final c = center + Offset(math.cos(a), math.sin(a)) * (r * 0.7);
      canvas.drawCircle(c, r * 0.045, olivePaint);
      canvas.drawCircle(c, r * 0.02, Paint()..color = _PizzaColors.cheese);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}