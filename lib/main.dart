import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:duevia/models/deadline.dart';
import 'package:duevia/models/deadline_stats.dart';
import 'package:duevia/repositories/deadline_repository.dart';
import 'package:duevia/models/deadline_document.dart';
import 'package:duevia/services/deadline_notification_service.dart';
import 'package:duevia/widgets/dashboard_charts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:duevia/data/government_services.dart';
import 'package:duevia/models/government_service.dart';

void showDueviaError(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        showCloseIcon: true,
        content: Row(
          children: [
            const Icon(Icons.error_outline_rounded),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
}

const governmentServiceCategories = <(String, IconData)>[
  ('Education', Icons.school_rounded),
  ('Identity Documents', Icons.badge_rounded),
  ('Certificates', Icons.workspace_premium_rounded),
  ('Employment', Icons.work_rounded),
  ('Tax', Icons.account_balance_rounded),
  ('Banking', Icons.account_balance_wallet_rounded),
  ('Other Services', Icons.apps_rounded),
];

List<Deadline> filterAndSortDeadlines(
  List<Deadline> deadlines, {
  String search = '',
  String category = 'All',
  String priority = 'All',
  DeadlineStatus? status,
  required DateTime now,
}) {
  final filtered = deadlines.where((deadline) {
    final matchesSearch =
        search.isEmpty ||
        deadline.title.toLowerCase().contains(search.toLowerCase());
    final matchesCategory = category == 'All' || deadline.category == category;
    final matchesPriority = priority == 'All' || deadline.priority == priority;
    final matchesStatus = status == null || deadline.statusAt(now) == status;
    return matchesSearch && matchesCategory && matchesPriority && matchesStatus;
  }).toList();
  filtered.sort((a, b) => a.dueDate.compareTo(b.dueDate));
  return filtered;
}

final deadlineNotificationService = DeadlineNotificationService();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await deadlineNotificationService.requestPermission();
  } catch (_) {
    // The app remains usable when Android notification services are unavailable.
  }
  runApp(const MyApp());
}

class DueviaTheme {
  DueviaTheme._();

  static const blue = Color(0xFF315EE8);
  static const lavender = Color(0xFF8F7BD8);
  static const surfaceLight = Color(0xFFF7F9FF);
  static const surfaceDark = Color(0xFF171A26);

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: blue,
      brightness: Brightness.light,
      primary: blue,
      onPrimary: Colors.white,
      secondary: lavender,
      onSecondary: const Color(0xFF241C42),
      surface: Colors.white,
      onSurface: const Color(0xFF171A26),
    );

    return _baseTheme(colorScheme)
        .copyWith(scaffoldBackgroundColor: surfaceLight);
  }

  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: blue,
      brightness: Brightness.dark,
      primary: const Color(0xFF9CB3FF),
      onPrimary: const Color(0xFF12255A),
      secondary: const Color(0xFFCDBFFF),
      onSecondary: const Color(0xFF2D2450),
      surface: const Color(0xFF202433),
      onSurface: const Color(0xFFF2F3F8),
    );

    return _baseTheme(colorScheme)
        .copyWith(scaffoldBackgroundColor: surfaceDark);
  }

  static ThemeData _baseTheme(ColorScheme colorScheme) {
    final textTheme = ThemeData(colorScheme: colorScheme, useMaterial3: true)
        .textTheme
        .apply(
          bodyColor: colorScheme.onSurface,
          displayColor: colorScheme.onSurface,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme.copyWith(
        headlineLarge: textTheme.headlineLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -1.2,
          height: 1.12,
        ),
        headlineMedium: textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.8,
          height: 1.18,
        ),
        titleLarge: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          height: 1.2,
        ),
        titleMedium: textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        labelLarge: textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: 0.1,
        ),
        bodyLarge: textTheme.bodyLarge?.copyWith(height: 1.45),
        bodyMedium: textTheme.bodyMedium?.copyWith(height: 1.42),
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          color: colorScheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.error),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 76,
        elevation: 0,
        backgroundColor: colorScheme.surface,
        indicatorColor: colorScheme.secondaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? colorScheme.onSecondaryContainer
                : colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 3,
        highlightElevation: 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        iconColor: colorScheme.primary,
      ),
      dividerTheme: DividerThemeData(
        space: 1,
        thickness: 1,
        color: colorScheme.outlineVariant.withValues(alpha: 0.45),
      ),
    );
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;
  AppScreen _screen = AppScreen.splash;

  @override
  void initState() {
    super.initState();
    _loadThemePreference();
  }

  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    final theme = prefs.getString('duevia_theme') ?? 'light';
    if (!mounted) return;
    setState(() {
      _themeMode = switch (theme) {
        'dark' => ThemeMode.dark,
        'system' => ThemeMode.system,
        _ => ThemeMode.light,
      };
    });
  }

  Future<void> _setTheme(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('duevia_theme', switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    });
    if (!mounted) return;
    setState(() {
      _themeMode = mode;
    });
  }

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  void _openOnboarding() {
    setState(() {
      _screen = AppScreen.onboarding;
    });
  }

  void _openHome() {
    setState(() {
      _screen = AppScreen.home;
    });
  }

  void _openLogin() {
    setState(() {
      _screen = AppScreen.login;
    });
  }

  void _openRegistration() {
    setState(() {
      _screen = AppScreen.registration;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Duevia',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: DueviaTheme.light,
      darkTheme: DueviaTheme.dark,
      home: switch (_screen) {
        AppScreen.splash => SplashScreen(onOpenOnboarding: _openOnboarding),
        AppScreen.onboarding => OnboardingPage(onGetStarted: _openLogin),
        AppScreen.login => LoginScreen(
          onLogin: _openHome,
          onCreateAccount: _openRegistration,
        ),
        AppScreen.registration => RegistrationScreen(
          onRegister: _openHome,
          onSignIn: _openLogin,
        ),
        AppScreen.home => MyHomePage(
          title: 'Duevia',
          onToggleTheme: _toggleTheme,
          isDarkMode: _themeMode == ThemeMode.dark,
          onSetTheme: _setTheme,
          onLogout: _openLogin,
        ),
      },
    );
  }
}

enum AppScreen { splash, onboarding, login, registration, home }

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onOpenOnboarding});

  final VoidCallback onOpenOnboarding;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  late final Timer _navigationTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(
      begin: 0.92,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _navigationTimer = Timer(
      const Duration(milliseconds: 2200),
      _openOnboarding,
    );
  }

  void _openOnboarding() {
    if (!mounted) return;
    widget.onOpenOnboarding();
  }

  @override
  void dispose() {
    _navigationTimer.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              colorScheme.primaryContainer,
              colorScheme.surface,
              colorScheme.secondaryContainer,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              FadeTransition(
                opacity: _fade,
                child: ScaleTransition(
                  scale: _scale,
                  child: Column(
                    children: [
                      Container(
                        width: 104,
                        height: 104,
                        decoration: BoxDecoration(
                          color: colorScheme.surface,
                          borderRadius: BorderRadius.circular(32),
                          boxShadow: [
                            BoxShadow(
                              color: colorScheme.primary.withValues(
                                alpha: 0.18,
                              ),
                              blurRadius: 32,
                              offset: const Offset(0, 14),
                            ),
                          ],
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Icon(
                              Icons.calendar_month_rounded,
                              size: 62,
                              color: colorScheme.primary,
                            ),
                            Positioned(
                              top: 18,
                              right: 18,
                              child: Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: colorScheme.secondary,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: colorScheme.surface,
                                    width: 3,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Duevia',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Never Miss a Government Deadline',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: 160,
                child: LinearProgressIndicator(
                  borderRadius: BorderRadius.circular(999),
                  minHeight: 4,
                  color: colorScheme.primary,
                  backgroundColor: colorScheme.primary.withValues(alpha: 0.12),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, required this.onGetStarted});

  final VoidCallback onGetStarted;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  static const _pages = [
    (
      title: 'Track Government Deadlines',
      description:
          'See every filing, renewal and due date in one clear timeline.',
      icon: Icons.event_available_rounded,
    ),
    (
      title: 'Organize Important Documents',
      description: 'Keep records, receipts and government forms safely grouped and easy to find.',
      icon: Icons.folder_copy_rounded,
    ),
    (
      title: 'Stay Updated',
      description: 'Receive timely reminders so important deadlines never catch you by surprise.',
      icon: Icons.notifications_active_rounded,
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage == _pages.length - 1) {
      widget.onGetStarted();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: TextButton(
                  onPressed: widget.onGetStarted,
                  child: const Text('Skip'),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemCount: _pages.length,
                  itemBuilder: (context, index) {
                    final page = _pages[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 210,
                          height: 210,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                colorScheme.primaryContainer,
                                colorScheme.secondaryContainer,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(64),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 132,
                                height: 132,
                                decoration: BoxDecoration(
                                  color: colorScheme.surface.withValues(
                                    alpha: 0.92,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Icon(
                                page.icon,
                                size: 72,
                                color: colorScheme.primary,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 36),
                        Text(
                          page.title,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            page.description,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  height: 1.5,
                                ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_pages.length, (index) {
                  final selected = index == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: selected ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: selected
                          ? colorScheme.primary
                          : colorScheme.primary.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _nextPage,
                  child: Text(
                    _currentPage == _pages.length - 1 ? 'Get Started' : 'Next',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.onLogin,
    required this.onCreateAccount,
  });

  final VoidCallback onLogin;
  final VoidCallback onCreateAccount;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.calendar_month_rounded,
                        color: colorScheme.primary,
                        size: 34,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'Welcome back',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Sign in to keep every deadline on track.',
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 32),
                    TextFormField(
                      key: const Key('login_email'),
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        hintText: 'you@example.com',
                        prefixIcon: Icon(Icons.mail_outline_rounded),
                      ),
                      validator: _emailValidator,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('login_password'),
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          tooltip: _obscurePassword
                              ? 'Show password'
                              : 'Hide password',
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Enter your password';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 28),
                    FilledButton(
                      onPressed: () {
                        if (_formKey.currentState?.validate() ?? false) {
                          widget.onLogin();
                        }
                      },
                      child: const Text('Login'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('New to Duevia?'),
                        TextButton(
                          onPressed: widget.onCreateAccount,
                          child: const Text('Create account'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({
    super.key,
    required this.onRegister,
    required this.onSignIn,
  });

  final VoidCallback onRegister;
  final VoidCallback onSignIn;

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.person_add_alt_1_rounded,
                        color: colorScheme.onSecondaryContainer,
                        size: 34,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'Create account',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Set up your Duevia profile in a few seconds.',
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 32),
                    TextFormField(
                      key: const Key('registration_name'),
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        hintText: 'Your full name',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter your name';
                        }
                        if (value.trim().length < 2) {
                          return 'Name must be at least 2 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('registration_email'),
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        hintText: 'you@example.com',
                        prefixIcon: Icon(Icons.mail_outline_rounded),
                      ),
                      validator: _emailValidator,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('registration_password'),
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          tooltip: _obscurePassword
                              ? 'Show password'
                              : 'Hide password',
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Create a password';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 28),
                    FilledButton(
                      onPressed: () async {
                        if (_formKey.currentState?.validate() ?? false) {
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setString(
                            'duevia_name',
                            _nameController.text.trim(),
                          );
                          widget.onRegister();
                        }
                      },
                      child: const Text('Create account'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Already have an account?'),
                        TextButton(
                          onPressed: widget.onSignIn,
                          child: const Text('Sign in'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String? _emailValidator(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) {
    return 'Enter your email';
  }
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
    return 'Enter a valid email address';
  }
  return null;
}

class DeadlineDetailScreen extends StatefulWidget {
  const DeadlineDetailScreen({
    super.key,
    required this.deadline,
    required this.onEdit,
    required this.onDelete,
    this.repository,
  });

  final Deadline deadline;
  final Future<void> Function(Deadline deadline) onEdit;
  final Future<void> Function(Deadline deadline) onDelete;
  final DeadlineRepository? repository;

  @override
  State<DeadlineDetailScreen> createState() => _DeadlineDetailScreenState();
}

class _DeadlineDetailScreenState extends State<DeadlineDetailScreen> {
  List<DeadlineDocument> _documents = [];
  final _documentController = TextEditingController();
  bool _loadingDocuments = true;

  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  @override
  void dispose() {
    _documentController.dispose();
    super.dispose();
  }

  Future<void> _loadDocuments() async {
    if (widget.deadline.id == null || widget.repository == null) {
      if (mounted) setState(() => _loadingDocuments = false);
      return;
    }
    final documents = await widget.repository!.getDocuments(
      widget.deadline.id!,
    );
    if (!mounted) return;
    setState(() {
      _documents = documents;
      _loadingDocuments = false;
    });
  }

  Future<void> _addDocument() async {
    final name = _documentController.text.trim();
    if (name.isEmpty) return;
    final deadlineId = widget.deadline.id ?? 0;
    var document = DeadlineDocument(deadlineId: deadlineId, name: name);
    if (widget.repository != null && widget.deadline.id != null) {
      try {
        final id = await widget.repository!.createDocument(document);
        document = document.copyWith(id: id);
      } catch (_) {
        if (mounted) {
          showDueviaError(context, 'Could not save this document.');
        }
        return;
      }
    } else {
      final id = _documents.isEmpty ? 1 : (_documents.last.id ?? 0) + 1;
      document = document.copyWith(id: id);
    }
    if (!mounted) return;
    setState(() {
      _documents = [..._documents, document];
      _documentController.clear();
    });
  }

  Future<void> _toggleDocument(DeadlineDocument document) async {
    final updated = document.copyWith(submitted: !document.submitted);
    if (widget.repository != null) {
      try {
        await widget.repository!.updateDocument(updated);
      } catch (_) {
        if (mounted) {
          showDueviaError(context, 'Could not update this document.');
        }
        return;
      }
    }
    if (!mounted) return;
    setState(() {
      final index = _documents.indexWhere((item) => item.id == document.id);
      if (index >= 0) _documents[index] = updated;
    });
  }

  Future<void> _deleteDocument(DeadlineDocument document) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete document?'),
        content: Text('Remove "${document.name}" from this checklist?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (document.id != null && widget.repository != null) {
      try {
        await widget.repository!.deleteDocument(document.id!);
      } catch (_) {
        if (mounted) {
          showDueviaError(context, 'Could not delete this document.');
        }
        return;
      }
    }
    if (!mounted) return;
    setState(() {
      _documents.removeWhere((item) => item.id == document.id);
    });
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Not set';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final deadline = widget.deadline;
    final status = deadline.statusAt(now);
    final statusColor = status == DeadlineStatus.completed
        ? const Color(0xFF177B56)
        : status == DeadlineStatus.overdue
        ? const Color(0xFFB54737)
        : status == DeadlineStatus.dueSoon
        ? const Color(0xFFB7791F)
        : colorScheme.primary;

    return Scaffold(
      key: const Key('deadline_detail_screen'),
      appBar: AppBar(
        title: const Text('Deadline Details'),
        actions: [
          IconButton(
            key: const Key('delete_deadline_appbar'),
            tooltip: 'Delete deadline',
            onPressed: () => widget.onDelete(deadline),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          IconButton(
            tooltip: 'Edit deadline',
            onPressed: () => widget.onEdit(deadline),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        status.label,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      deadline.title,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      deadline.category,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(color: colorScheme.primary),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _DetailRow(
              icon: Icons.description_outlined,
              label: 'Description',
              value: deadline.description?.trim().isNotEmpty == true
                  ? deadline.description!
                  : 'No description',
            ),
            _DetailRow(
              icon: Icons.calendar_today_outlined,
              label: 'Application date',
              value: _formatDate(deadline.applicationDate),
            ),
            _DetailRow(
              icon: Icons.event_rounded,
              label: 'Due date',
              value: _formatDate(deadline.dueDate),
            ),
            _DetailRow(
              icon: Icons.flag_outlined,
              label: 'Priority',
              value: deadline.priority,
            ),
            _DetailRow(
              icon: Icons.sticky_note_2_outlined,
              label: 'Notes',
              value: deadline.notes?.trim().isNotEmpty == true
                  ? deadline.notes!
                  : 'No notes',
            ),
            const SizedBox(height: 6),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Document checklist',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        if (_documents.isNotEmpty)
                          Text(
                            '${_documents.where((item) => item.submitted).length}/${_documents.length}',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                      ],
                    ),
                    if (_documents.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: deadlineDocumentProgress(_documents),
                          minHeight: 8,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    if (_loadingDocuments)
                      const Center(child: CircularProgressIndicator())
                    else if (_documents.isEmpty)
                      Text(
                        'No required documents added.',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: colorScheme.onSurfaceVariant),
                      )
                    else
                      ..._documents.map(
                        (document) => CheckboxListTile(
                          key: Key('document_${document.id ?? document.name}'),
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          value: document.submitted,
                          title: Text(document.name),
                          subtitle: Text(
                            document.submitted ? 'Submitted' : 'Pending',
                          ),
                          secondary: IconButton(
                            tooltip: 'Delete document',
                            onPressed: () => _deleteDocument(document),
                            icon: const Icon(Icons.delete_outline_rounded),
                          ),
                          onChanged: (_) => _toggleDocument(document),
                        ),
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            key: const Key('document_name'),
                            controller: _documentController,
                            decoration: const InputDecoration(
                              hintText: 'Add required document',
                            ),
                            onSubmitted: (_) => _addDocument(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          key: const Key('add_document'),
                          tooltip: 'Add document',
                          onPressed: _addDocument,
                          icon: const Icon(Icons.add_rounded),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              key: const Key('delete_deadline'),
              onPressed: () => widget.onDelete(deadline),
              style: FilledButton.styleFrom(
                backgroundColor: colorScheme.errorContainer,
                foregroundColor: colorScheme.onErrorContainer,
              ),
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Delete'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: colorScheme.primary),
        title: Text(label),
        subtitle: Text(value),
      ),
    );
  }
}

class AddDeadlineScreen extends StatefulWidget {
  const AddDeadlineScreen({super.key, this.initialDeadline});

  final Deadline? initialDeadline;

  @override
  State<AddDeadlineScreen> createState() => _AddDeadlineScreenState();
}

class _AddDeadlineScreenState extends State<AddDeadlineScreen> {
  final _formKey = GlobalKey<FormState>();
  final _serviceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _notesController = TextEditingController();
  String _category = 'Tax';
  String _priority = 'Medium';
  DateTime? _applicationDate;
  DateTime? _dueDate;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    final deadline = widget.initialDeadline;
    if (deadline != null) {
      _serviceController.text = deadline.title;
      _descriptionController.text = deadline.description ?? '';
      _notesController.text = deadline.notes ?? '';
      _category =
          governmentServiceCategories.any(
            (category) => category.$1 == deadline.category,
          )
          ? deadline.category
          : 'Other Services';
      _priority = deadline.priority;
      _applicationDate = deadline.applicationDate;
      _dueDate = deadline.dueDate;
      _completed = deadline.completed;
    }
  }

  @override
  void dispose() {
    _serviceController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isApplicationDate) async {
    final now = DateTime.now();
    final initial = isApplicationDate
        ? (_applicationDate ?? now)
        : (_dueDate ?? now.add(const Duration(days: 7)));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 10),
    );
    if (picked == null) return;
    setState(() {
      if (isApplicationDate) {
        _applicationDate = picked;
      } else {
        _dueDate = picked;
      }
    });
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_applicationDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select an application date')),
      );
      return;
    }
    if (_dueDate == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Select a due date')));
      return;
    }
    if (_dueDate!.isBefore(_applicationDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Due date must be after application date'),
        ),
      );
      return;
    }

    Navigator.of(context).pop(
      Deadline(
        _serviceController.text.trim(),
        _category,
        _dueDate!,
        id: widget.initialDeadline?.id,
        applicationDate: _applicationDate,
        description: _descriptionController.text.trim(),
        priority: _priority,
        notes: _notesController.text.trim(),
        completed: widget.initialDeadline?.completed ?? _completed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initialDeadline == null ? 'Add Deadline' : 'Edit Deadline',
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                      children: [
                        TextFormField(
                          key: const Key('deadline_service'),
                          controller: _serviceController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Service name',
                            hintText: 'e.g. Income Tax Filing',
                            prefixIcon: Icon(Icons.business_center_outlined),
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? 'Enter a service name'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          key: const Key('deadline_category'),
                          initialValue: _category,
                          decoration: const InputDecoration(
                            labelText: 'Category',
                            prefixIcon: Icon(Icons.category_outlined),
                          ),
                          items: governmentServiceCategories
                              .map(
                                (category) => DropdownMenuItem(
                                  value: category.$1,
                                  child: Row(
                                    children: [
                                      Icon(
                                        category.$2,
                                        size: 20,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(category.$1),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _category = value);
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          key: const Key('deadline_description'),
                          controller: _descriptionController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Description',
                            hintText: 'What needs to be completed?',
                            alignLabelWithHint: true,
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? 'Enter a description'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          key: const Key('application_date'),
                          onPressed: () => _pickDate(true),
                          icon: const Icon(Icons.calendar_today_outlined),
                          label: Text(
                            _applicationDate == null
                                ? 'Application date'
                                : 'Application date: ${_formatDate(_applicationDate!)}',
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          key: const Key('due_date'),
                          onPressed: () => _pickDate(false),
                          icon: const Icon(Icons.event_outlined),
                          label: Text(
                            _dueDate == null
                                ? 'Due date'
                                : 'Due date: ${_formatDate(_dueDate!)}',
                          ),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          key: const Key('deadline_priority'),
                          initialValue: _priority,
                          decoration: const InputDecoration(
                            labelText: 'Priority',
                            prefixIcon: Icon(Icons.flag_outlined),
                          ),
                          items: const ['Low', 'Medium', 'High']
                              .map(
                                (priority) => DropdownMenuItem(
                                  value: priority,
                                  child: Text(priority),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _priority = value);
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          key: const Key('deadline_notes'),
                          controller: _notesController,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Notes',
                            hintText: 'Optional reminders or references',
                            alignLabelWithHint: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            key: const Key('cancel_deadline'),
                            onPressed: () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: colorScheme.primary,
                            ),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            key: const Key('save_deadline'),
                            onPressed: _save,
                            child: Text(
                              widget.initialDeadline == null
                                  ? 'Save'
                                  : 'Save Changes',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.iconColor,
    this.subtitle,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final Color iconColor;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface
                    .withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 19, color: iconColor),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class CalendarView extends StatefulWidget {
  const CalendarView({
    super.key,
    required this.deadlines,
    required this.onOpenDeadline,
  });

  final List<Deadline> deadlines;
  final void Function(BuildContext context, Deadline deadline) onOpenDeadline;

  @override
  State<CalendarView> createState() => _CalendarViewState();
}

class _CalendarViewState extends State<CalendarView> {
  late DateTime _visibleMonth;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _visibleMonth = DateTime(now.year, now.month);
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  bool _sameDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<Deadline> _deadlinesFor(DateTime date) =>
      widget.deadlines
          .where((deadline) => _sameDate(deadline.dueDate, date))
          .toList()
        ..sort((a, b) => a.priority.compareTo(b.priority));

  void _changeMonth(int offset) {
    setState(() {
      _visibleMonth = DateTime(
        _visibleMonth.year,
        _visibleMonth.month + offset,
      );
      _selectedDate = DateTime(_visibleMonth.year, _visibleMonth.month, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final firstWeekday = DateTime(
      _visibleMonth.year,
      _visibleMonth.month,
      1,
    ).weekday;
    final daysInMonth = DateTime(
      _visibleMonth.year,
      _visibleMonth.month + 1,
      0,
    ).day;
    final leadingDays = firstWeekday - 1;
    final totalCells = ((leadingDays + daysInMonth) / 7).ceil() * 7;
    const monthNames = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    final selectedDeadlines = _deadlinesFor(_selectedDate);

    return SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Calendar',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              IconButton(
                tooltip: 'Previous month',
                onPressed: () => _changeMonth(-1),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Text(
                '${monthNames[_visibleMonth.month - 1]} ${_visibleMonth.year}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              IconButton(
                tooltip: 'Next month',
                onPressed: () => _changeMonth(1),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  const Row(
                    children: [
                      Expanded(child: Center(child: Text('Mon'))),
                      Expanded(child: Center(child: Text('Tue'))),
                      Expanded(child: Center(child: Text('Wed'))),
                      Expanded(child: Center(child: Text('Thu'))),
                      Expanded(child: Center(child: Text('Fri'))),
                      Expanded(child: Center(child: Text('Sat'))),
                      Expanded(child: Center(child: Text('Sun'))),
                    ],
                  ),
                  const SizedBox(height: 8),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: totalCells,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 4,
                          crossAxisSpacing: 4,
                          childAspectRatio: 1,
                        ),
                    itemBuilder: (context, index) {
                      final dayNumber = index - leadingDays + 1;
                      if (dayNumber < 1 || dayNumber > daysInMonth) {
                        return const SizedBox();
                      }
                      final date = DateTime(
                        _visibleMonth.year,
                        _visibleMonth.month,
                        dayNumber,
                      );
                      final deadlines = _deadlinesFor(date);
                      final selected = _sameDate(date, _selectedDate);
                      final hasOverdue = deadlines.any(
                        (deadline) =>
                            !deadline.completed &&
                            _dateOnly(deadline.dueDate)
                                .isBefore(_dateOnly(DateTime.now())),
                      );
                      final hasImportant = deadlines.any(
                        (deadline) => deadline.priority == 'High',
                      );
                      final hasCompleted = deadlines.any(
                        (deadline) => deadline.completed,
                      );

                      return InkWell(
                        key: Key(
                          'calendar_day_${date.year}_${date.month}_${date.day}',
                        ),
                        onTap: () {
                          setState(() {
                            _selectedDate = date;
                          });
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          decoration: BoxDecoration(
                            color: selected
                                ? colorScheme.primaryContainer
                                : deadlines.isEmpty
                                ? null
                                : colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(12),
                            border: hasOverdue
                                ? Border.all(
                                    color: const Color(0xFFB54737),
                                    width: 1.5,
                                  )
                                : hasImportant
                                ? Border.all(
                                    color: colorScheme.primary,
                                    width: 1.5,
                                  )
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$dayNumber',
                                style: TextStyle(
                                  fontWeight: selected
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  color: hasOverdue
                                      ? const Color(0xFFB54737)
                                      : colorScheme.onSurface,
                                ),
                              ),
                              if (deadlines.isNotEmpty)
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 5,
                                      height: 5,
                                      decoration: BoxDecoration(
                                        color: hasCompleted
                                            ? const Color(0xFF177B56)
                                            : hasOverdue
                                            ? const Color(0xFFB54737)
                                            : colorScheme.primary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    if (deadlines.length > 1) ...[
                                      const SizedBox(width: 3),
                                      Text(
                                        '${deadlines.length}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall,
                                      ),
                                    ],
                                  ],
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Deadlines for ${_selectedDate.day} ${monthNames[_selectedDate.month - 1]}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          if (selectedDeadlines.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'No deadlines on this date.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            ...selectedDeadlines.map(
              (deadline) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    key: Key(
                      'calendar_deadline_${deadline.id ?? deadline.title}',
                    ),
                    onTap: () => widget.onOpenDeadline(context, deadline),
                    leading: Icon(
                      deadline.completed
                          ? Icons.check_circle_rounded
                          : Icons.event_rounded,
                      color: deadline.completed
                          ? const Color(0xFF177B56)
                          : deadline.priority == 'High'
                          ? const Color(0xFFB54737)
                          : colorScheme.primary,
                    ),
                    title: Text(deadline.title),
                    subtitle: Text(
                      '${deadline.category}  ·  ${deadline.statusAt(DateTime.now()).label}',
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GovernmentServiceSection extends StatelessWidget {
  const _GovernmentServiceSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({
    super.key,
    required this.title,
    required this.onToggleTheme,
    required this.isDarkMode,
    required this.onSetTheme,
    required this.onLogout,
    this.repository,
  });
  final String title;
  final VoidCallback onToggleTheme;
  final bool isDarkMode;
  final Future<void> Function(ThemeMode mode) onSetTheme;
  final VoidCallback onLogout;
  final DeadlineRepository? repository;
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> with WidgetsBindingObserver {
  String _name = 'there';
  List<Deadline> _deadlines = [];
  int _selectedTab = 0;
  String _searchQuery = '';
  String _categoryFilter = 'All';
  String _priorityFilter = 'All';
  DeadlineStatus? _statusFilter;
  final _searchController = TextEditingController();
  bool _deadlineNotifications = true;
  String _themeName = 'Light';
  bool _isLoadingDashboard = true;
  String? _dashboardError;
  late final DeadlineRepository _repository;
  StreamSubscription<void>? _repositorySubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _repository = widget.repository ?? DeadlineRepository();
    _repositorySubscription = _repository.onChanges.listen((_) {
      _refreshDeadlinesFromDatabase();
    });
    _loadProfileSettings();
    final now = DateTime.now();
    _deadlines = [
      Deadline(
        'Income Tax Filing',
        'Tax',
        DateTime(now.year, now.month, now.day + 2),
        applicationDate: DateTime(now.year, now.month, now.day - 10),
        description:
            'Submit annual income tax return before the filing window closes.',
        priority: 'High',
      ),
      Deadline(
        'Passport Renewal',
        'Identity Documents',
        DateTime(now.year, now.month, now.day + 7),
        applicationDate: DateTime(now.year, now.month, now.day - 5),
        description:
            'Complete Passport Seva renewal appointment and document check.',
        priority: 'High',
      ),
      Deadline(
        'Business Registration',
        'Other Services',
        DateTime(now.year, now.month, now.day - 3),
        applicationDate: DateTime(now.year, now.month, now.day - 20),
        description:
            'Renew annual municipal trade license and compliance certificate.',
        priority: 'Medium',
      ),
      Deadline(
        'Vehicle Insurance',
        'Banking',
        DateTime(now.year, now.month, now.day + 14),
        applicationDate: DateTime(now.year, now.month, now.day - 2),
        description:
            'Renew motor policy and update digital insurance copy.',
        priority: 'Low',
      ),
      Deadline(
        'Property Tax Receipt',
        'Tax',
        DateTime(now.year, now.month, now.day - 8),
        applicationDate: DateTime(now.year, now.month, now.day - 25),
        description:
            'Download and archive municipal property tax payment receipt.',
        priority: 'Medium',
        completed: true,
      ),
    ];
    _loadDashboardData();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _repositorySubscription?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshDeadlinesFromDatabase() async {
    try {
      final deadlines = await _repository.getAll();
      if (!mounted) return;
      setState(() {
        _deadlines = deadlines;
      });
    } catch (error) {
      debugPrint('Deadline refresh failed: $error');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadDashboardData();
    }
  }

  Future<void> _loadProfileSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _deadlineNotifications =
          prefs.getBool('duevia_deadline_notifications') ?? true;
      final theme = prefs.getString('duevia_theme') ?? 'light';
      _themeName = switch (theme) {
        'dark' => 'Dark',
        'system' => 'System',
        _ => 'Light',
      };
    });
  }

  Future<void> _loadDashboardData() async {
    if (!mounted) return;
    setState(() {
      _isLoadingDashboard = true;
      _dashboardError = null;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      final storedName = prefs.getString('duevia_name');
      var deadlines = await _repository.getAll();
      if (deadlines.isEmpty) {
        for (final deadline in _deadlines) {
          await _repository.create(deadline);
        }
        deadlines = await _repository.getAll();
      }
      if (!mounted) return;
      setState(() {
        _deadlines = deadlines;
        _name = storedName?.trim().isNotEmpty == true
            ? storedName!.trim().split(' ').first
            : 'there';
        _isLoadingDashboard = false;
        _dashboardError = null;
      });
      try {
        await deadlineNotificationService.reconcile(deadlines);
      } catch (error) {
        debugPrint('Deadline reminder reconciliation failed: $error');
      }
    } catch (error) {
      debugPrint('Deadline dashboard load failed: $error');
      if (!mounted) return;
      setState(() {
        _isLoadingDashboard = false;
        _dashboardError = 'We could not load your deadlines. Please try again.';
      });
    }
  }

  Future<void> _toggleDeadline(Deadline deadline) async {
    deadline.completed = !deadline.completed;
    await _repository.update(deadline);
    if (deadline.completed) {
      await deadlineNotificationService.cancelDeadline(deadline);
    } else {
      await deadlineNotificationService.scheduleDeadline(deadline);
    }
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _setDeadlineNotifications(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('duevia_deadline_notifications', value);
    if (!mounted) return;
    setState(() {
      _deadlineNotifications = value;
    });
    if (value) {
      await deadlineNotificationService.reconcile(_deadlines);
    } else {
      for (final deadline in _deadlines) {
        await deadlineNotificationService.cancelDeadline(deadline);
      }
    }
  }

  Future<void> _editProfile(BuildContext context) async {
    final nameController = TextEditingController(text: _name);
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit profile'),
        content: Form(
          key: formKey,
          child: TextFormField(
            key: const Key('profile_name'),
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Name',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Enter your name'
                : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(dialogContext).pop(true);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved != true) return;
    final name = nameController.text.trim();
    nameController.dispose();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('duevia_name', name);
    if (!mounted) return;
    setState(() {
      _name = name.split(' ').first;
    });
  }

  Future<void> _showThemePicker(BuildContext context) async {
    final selected = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Choose theme'),
        children: [
          for (final theme in const [
            ('Light', 'light'),
            ('Dark', 'dark'),
            ('System', 'system'),
          ])
            SimpleDialogOption(
              key: Key('theme_${theme.$2}'),
              onPressed: () => Navigator.of(dialogContext).pop(theme.$2),
              child: Row(
                children: [
                  Icon(
                    theme.$2 == 'dark'
                        ? Icons.dark_mode_rounded
                        : theme.$2 == 'system'
                        ? Icons.settings_brightness_rounded
                        : Icons.light_mode_rounded,
                  ),
                  const SizedBox(width: 12),
                  Text(theme.$1),
                ],
              ),
            ),
        ],
      ),
    );
    if (selected == null) return;
    await widget.onSetTheme(switch (selected) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    });
    if (!mounted) return;
    setState(() {
      _themeName = switch (selected) {
        'dark' => 'Dark',
        'system' => 'System',
        _ => 'Light',
      };
    });
  }

  Future<void> _showAppInformation(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('About Duevia'),
        content: const Text(
          'Duevia 1.0.0\n'
          'A local government deadline and document organizer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Do you want to sign out of Duevia?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('duevia_logged_in');
    if (!mounted) return;
    widget.onLogout();
  }

  Future<void> _openAddDeadline(BuildContext context) async {
    final deadline = await Navigator.of(context).push<Deadline>(
      MaterialPageRoute<Deadline>(builder: (_) => const AddDeadlineScreen()),
    );
    if (deadline == null) return;

    try {
      final id = await _repository.create(deadline);
      final saved = await _repository.getById(id) ?? deadline.copyWith(id: id);
      final deadlines = await _repository.getAll();
      if (!mounted) return;
      setState(() {
        _deadlines = [saved, ...deadlines.where((item) => item.id != saved.id)];
      });
      try {
        await deadlineNotificationService.scheduleDeadline(saved);
      } catch (error) {
        debugPrint('Deadline reminder scheduling failed: $error');
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('${saved.title} was added')));
      }
    } catch (error) {
      debugPrint('Adding deadline failed: $error');
      if (!mounted) return;
      if (context.mounted) {
        showDueviaError(
          context,
          'We could not add the deadline. Please try again.',
        );
      }
    }
  }

  Future<void> _showGovernmentService(
    BuildContext context,
    GovernmentService service,
    ColorScheme colorScheme,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.82,
        minChildSize: 0.55,
        maxChildSize: 0.94,
        builder: (_, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              service.name,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: colorScheme.tertiaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'Sample information',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
            const SizedBox(height: 18),
            _GovernmentServiceSection(
              title: 'Eligibility',
              child: Text(service.eligibility),
            ),
            _GovernmentServiceSection(
              title: 'Required documents',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: service.documents
                    .map(
                      (document) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('• '),
                            Expanded(child: Text(document)),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            _GovernmentServiceSection(
              title: 'Application steps',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: service.steps.asMap().entries.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: colorScheme.primaryContainer,
                          child: Text(
                            '${entry.key + 1}',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(entry.value)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              key: const Key('official_service_link'),
              onPressed: () async {
                await launchUrl(
                  service.website,
                  mode: LaunchMode.externalApplication,
                );
              },
              icon: const Icon(Icons.open_in_new_rounded),
              label: const Text('Visit official website'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openDeadlineDetails(
    BuildContext context,
    Deadline deadline,
  ) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => DeadlineDetailScreen(
          deadline: deadline,
          onEdit: (selected) => _editDeadline(context, selected),
          onDelete: (selected) => _deleteDeadline(context, selected),
          repository: _repository,
        ),
      ),
    );
  }

  Future<void> _editDeadline(BuildContext context, Deadline deadline) async {
    final updated = await Navigator.of(context).push<Deadline>(
      MaterialPageRoute<Deadline>(
        builder: (_) => AddDeadlineScreen(initialDeadline: deadline),
      ),
    );
    if (updated == null) return;

    await _repository.update(updated);
    final deadlines = await _repository.getAll();
    await deadlineNotificationService.scheduleDeadline(updated);
    if (!mounted) return;
    setState(() {
      _deadlines = deadlines;
    });
    if (!context.mounted) return;
    Navigator.of(context).pop();
    Navigator.of(context).pop();
  }

  Future<void> _deleteDeadline(BuildContext context, Deadline deadline) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete deadline?'),
        content: Text('This will permanently remove "${deadline.title}".'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    var deadlineId = deadline.id;
    if (deadlineId == null) {
      final records = await _repository.getAll();
      deadlineId = records
          .where(
            (record) =>
                record.title == deadline.title &&
                record.category == deadline.category &&
                record.dueDate == deadline.dueDate,
          )
          .firstOrNull
          ?.id;
    }
    if (deadlineId == null) return;

    if (context.mounted) {
      Navigator.of(context).pop();
    }
    await _repository.delete(deadlineId);
    await deadlineNotificationService.cancelDeadline(deadline);
    final deadlines = await _repository.getAll();
    if (!mounted) return;
    setState(() {
      _deadlines = deadlines;
    });
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final stats = DeadlineDashboardStats.fromDeadlines(_deadlines, now: now);
    final completed = stats.completed;
    final overdue = stats.overdue;
    final dueSoon = stats.dueSoon;
    final upcoming = stats.upcoming;
    final allDeadlines = [..._deadlines]
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.check_rounded,
                color: colorScheme.onPrimaryContainer,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Text(widget.title),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton.filledTonal(
              tooltip: widget.isDarkMode
                  ? 'Switch to light theme'
                  : 'Switch to dark theme',
              onPressed: widget.onToggleTheme,
              icon: Icon(
                widget.isDarkMode
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedTab,
        children: [
          SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_isLoadingDashboard)
                        const Padding(
                          key: Key('dashboard_loading'),
                          padding: EdgeInsets.symmetric(vertical: 80),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (_dashboardError != null)
                        Padding(
                          key: const Key('dashboard_error'),
                          padding: const EdgeInsets.symmetric(vertical: 48),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                children: [
                                  const Icon(Icons.cloud_off_rounded, size: 40),
                                  const SizedBox(height: 12),
                                  Text(
                                    _dashboardError!,
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 16),
                                  FilledButton.icon(
                                    onPressed: _loadDashboardData,
                                    icon: const Icon(Icons.refresh_rounded),
                                    label: const Text('Try again'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      else ...[
                        Text(
                          '$_greeting, $_name',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Here is your deadline overview',
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: FilledButton.icon(
                            key: const Key('home_add_deadline'),
                            onPressed: () => _openAddDeadline(context),
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('Add Deadline'),
                          ),
                        ),
                        const SizedBox(height: 20),
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 1.2,
                          children: [
                            _SummaryCard(
                              key: const Key('stat_total'),
                              title: 'Total deadlines',
                              value: '${stats.total}',
                              subtitle: '${stats.completionPercent}% completed',
                              icon: Icons.calendar_month_rounded,
                              color: colorScheme.primaryContainer,
                              iconColor: colorScheme.primary,
                            ),
                            _SummaryCard(
                              key: const Key('stat_upcoming'),
                              title: 'Upcoming',
                              value: '$upcoming',
                              subtitle:
                                  '${(stats.upcomingRate * 100).round()}% of total',
                              icon: Icons.schedule_rounded,
                              color: colorScheme.secondaryContainer,
                              iconColor: colorScheme.onSecondaryContainer,
                            ),
                            _SummaryCard(
                              key: const Key('stat_due_soon'),
                              title: 'Due Soon',
                              value: '$dueSoon',
                              subtitle:
                                  '${(stats.dueSoonRate * 100).round()}% of total',
                              icon: Icons.notification_important_rounded,
                              color: isDark
                                  ? DueviaStatusColors.dueSoonDarkBg
                                  : DueviaStatusColors.dueSoonLightBg,
                              iconColor: DueviaStatusColors.dueSoon,
                            ),
                            _SummaryCard(
                              key: const Key('stat_completed'),
                              title: 'Completed',
                              value: '$completed',
                              subtitle:
                                  '${(stats.completionRate * 100).round()}% of total',
                              icon: Icons.check_circle_rounded,
                              color: isDark
                                  ? DueviaStatusColors.completedDarkBg
                                  : DueviaStatusColors.completedLightBg,
                              iconColor: DueviaStatusColors.completed,
                            ),
                            _SummaryCard(
                              key: const Key('stat_overdue'),
                              title: 'Overdue',
                              value: '$overdue',
                              subtitle:
                                  '${(stats.overdueRate * 100).round()}% of total',
                              icon: Icons.warning_rounded,
                              color: isDark
                                  ? DueviaStatusColors.overdueDarkBg
                                  : DueviaStatusColors.overdueLightBg,
                              iconColor: DueviaStatusColors.overdue,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        DeadlineProgressCard(stats: stats),
                        const SizedBox(height: 14),
                        StatusDonutChartCard(stats: stats),
                        const SizedBox(height: 14),
                        CategoryBarChartCard(stats: stats),
                        const SizedBox(height: 24),
                        Text(
                          'All deadlines',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        if (allDeadlines.isEmpty)
                          const Card(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: Text(
                                'No deadlines have been added yet.',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ...allDeadlines.map(
                          (deadline) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Card(
                              child: ListTile(
                                onTap: () =>
                                    _openDeadlineDetails(context, deadline),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                leading: Icon(
                                  deadline.completed
                                      ? Icons.check_circle_rounded
                                      : Icons.event_rounded,
                                  color: deadline.completed
                                      ? const Color(0xFF177B56)
                                      : colorScheme.primary,
                                ),
                                title: Text(deadline.title),
                                subtitle: Text(
                                  '${deadline.category}  ·  ${_formatDate(deadline.dueDate)}  ·  ${deadline.statusAt(DateTime.now()).label}',
                                ),
                                trailing: Checkbox(
                                  value: deadline.completed,
                                  onChanged: (_) => _toggleDeadline(deadline),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          _buildDeadlinesTab(context, colorScheme),
          CalendarView(
            deadlines: _deadlines,
            onOpenDeadline: _openDeadlineDetails,
          ),
          _buildExploreTab(context, colorScheme),
          _buildProfileTab(context, colorScheme),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_note_outlined),
            selectedIcon: Icon(Icons.event_note_rounded),
            label: 'My Deadlines',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Calendar',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Explore Services',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildDeadlinesTab(BuildContext context, ColorScheme colorScheme) {
    final now = DateTime.now();
    final sorted = filterAndSortDeadlines(
      _deadlines,
      search: _searchQuery,
      category: _categoryFilter,
      priority: _priorityFilter,
      status: _statusFilter,
      now: now,
    );
    return SafeArea(
      top: false,
      child: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            children: [
              Text(
                'My Deadlines',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('deadline_search'),
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search by service name',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchQuery.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                            });
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        key: const Key('category_filter'),
                        value: _categoryFilter,
                        items:
                            [
                                  'All',
                                  ...governmentServiceCategories.map(
                                    (item) => item.$1,
                                  ),
                                ]
                                .map(
                                  (value) => DropdownMenuItem(
                                    value: value,
                                    child: Text(value),
                                  ),
                                )
                                .toList(),
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() {
                            _categoryFilter = value;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        key: const Key('priority_filter'),
                        value: _priorityFilter,
                        items: ['All', 'Low', 'Medium', 'High']
                            .map(
                              (value) => DropdownMenuItem(
                                value: value,
                                child: Text(value),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() {
                            _priorityFilter = value;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        key: const Key('status_filter'),
                        value: _statusFilter?.label ?? 'All',
                        items:
                            [
                                  'All',
                                  'Upcoming',
                                  'Due Soon',
                                  'Overdue',
                                  'Completed',
                                ]
                                .map(
                                  (value) => DropdownMenuItem(
                                    value: value,
                                    child: Text(value),
                                  ),
                                )
                                .toList(),
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() {
                            _statusFilter = switch (value) {
                              'Upcoming' => DeadlineStatus.upcoming,
                              'Due Soon' => DeadlineStatus.dueSoon,
                              'Overdue' => DeadlineStatus.overdue,
                              'Completed' => DeadlineStatus.completed,
                              _ => null,
                            };
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (sorted.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'No deadlines match your search.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ...sorted.map(
                (deadline) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      onTap: () => _openDeadlineDetails(context, deadline),
                      leading: Icon(
                        deadline.completed
                            ? Icons.check_circle_rounded
                            : Icons.event_rounded,
                        color: deadline.completed
                            ? const Color(0xFF177B56)
                            : colorScheme.primary,
                      ),
                      title: Text(deadline.title),
                      subtitle: Text(
                        '${deadline.category}  ·  ${_formatDate(deadline.dueDate)}  ·  ${deadline.statusAt(DateTime.now()).label}',
                      ),
                      trailing: Checkbox(
                        value: deadline.completed,
                        onChanged: (_) => _toggleDeadline(deadline),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            right: 20,
            bottom: 20,
            child: FloatingActionButton.extended(
              key: const Key('add_deadline'),
              onPressed: () => _openAddDeadline(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Deadline'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExploreTab(BuildContext context, ColorScheme colorScheme) {
    final grouped = governmentServiceCategories
        .map((category) {
          final services = governmentServices
              .where((service) => service.category == category.$1)
              .toList();
          return (category: category.$1, icon: category.$2, services: services);
        })
        .where((group) => group.services.isNotEmpty)
        .toList();

    return SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        children: [
          Text(
            'Explore Services',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Sample guidance from official Indian government portals. Information and procedures may change.',
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.tertiaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'Sample information only: not legal advice and no official deadline or procedure is guaranteed.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colorScheme.onTertiaryContainer),
            ),
          ),
          const SizedBox(height: 18),
          ...grouped.map(
            (group) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(group.icon, color: colorScheme.primary),
                    const SizedBox(width: 8),
                    Text(
                      group.category,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...group.services.map(
                  (service) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: ListTile(
                        key: Key('service_${service.name}'),
                        onTap: () => _showGovernmentService(
                          context,
                          service,
                          colorScheme,
                        ),
                        title: Text(service.name),
                        subtitle: Text(
                          'Official portal: ${service.website.host}',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileTab(BuildContext context, ColorScheme colorScheme) {
    return SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        children: [
          Text('Profile', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: colorScheme.primaryContainer,
                    child: Text(
                      _name.isEmpty ? 'D' : _name[0].toUpperCase(),
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _name == 'there' ? 'Duevia member' : _name,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Deadline tracker',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: const Key('edit_profile'),
                    tooltip: 'Edit profile',
                    onPressed: () => _editProfile(context),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Settings', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  key: const Key('deadline_notifications'),
                  secondary: const Icon(Icons.notifications_outlined),
                  title: const Text('Deadline notifications'),
                  subtitle: const Text('7, 3 and 1 day reminders'),
                  value: _deadlineNotifications,
                  onChanged: (value) => _setDeadlineNotifications(value),
                ),
                const Divider(height: 1),
                ListTile(
                  key: const Key('theme_settings'),
                  leading: const Icon(Icons.palette_outlined),
                  title: const Text('Theme'),
                  subtitle: Text(_themeName),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showThemePicker(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text('App information'),
                  subtitle: const Text('Duevia 1.0.0'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showAppInformation(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            key: const Key('logout_button'),
            onPressed: () => _confirmLogout(context),
            style: OutlinedButton.styleFrom(foregroundColor: colorScheme.error),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
