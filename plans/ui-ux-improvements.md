# UI/UX Improvements Plan - Kashmir Student Housing Marketplace

## Overview

This document outlines the UI/UX improvements for the Kashmir Student Housing Marketplace. The goal is to create a polished, accessible, and delightful user experience that matches modern mobile app standards.

---

## Current State Analysis

### What's Working
- ✅ Material Design 3 theme implemented
- ✅ Basic color scheme and typography
- ✅ Responsive layouts
- ✅ Loading states and error handling
- ✅ Form validation feedback

### What Needs Improvement
- ⚠️ No dark mode support
- ⚠️ Limited animations and transitions
- ⚠️ Basic iconography
- ⚠️ No custom illustrations
- ⚠️ Limited accessibility features
- ⚠️ No tablet optimization
- ⚠️ No onboarding flow
- ⚠️ Basic empty states

---

## Design System Enhancement

### 1. Color Palette

#### Current
```dart
// lib/core/theme/app_colors.dart
static const Color primary = Color(0xFF2196F3);
static const Color secondary = Color(0xFF03DAC6);
static const Color error = Color(0xFFB00020);
```

#### Enhanced
```dart
// Primary colors
static const Color primary = Color(0xFF1565C0); // Deep blue
static const Color primaryLight = Color(0xFF5E92F3);
static const Color primaryDark = Color(0xFF003C8F);

// Secondary colors
static const Color secondary = Color(0xFF00897B); // Teal
static const Color secondaryLight = Color(0xFF4EBAAA);
static const Color secondaryDark = Color(0xFF005B4F);

// Accent colors
static const Color accent = Color(0xFFFF7043); // Deep orange
static const Color accentLight = Color(0xFFFFA270);
static const Color accentDark = Color(0xFFC63F17);

// Neutral colors
static const Color background = Color(0xFFFAFAFA);
static const Color surface = Color(0xFFFFFFFF);
static const Color surfaceVariant = Color(0xFFF5F5F5);
static const Color onSurface = Color(0xFF212121);
static const Color onSurfaceVariant = Color(0xFF757575);

// Status colors
static const Color success = Color(0xFF4CAF50);
static const Color warning = Color(0xFFFFC107);
static const Color info = Color(0xFF2196F3);
```

### 2. Typography

#### Current
```dart
// lib/core/theme/app_text_styles.dart
static const TextStyle headline1 = TextStyle(fontSize: 24, fontWeight: FontWeight.bold);
static const TextStyle headline2 = TextStyle(fontSize: 20, fontWeight: FontWeight.w600);
```

#### Enhanced
```dart
// Use Google Fonts for better typography
static const TextStyle displayLarge = TextStyle(
  fontFamily: 'Poppins',
  fontSize: 32,
  fontWeight: FontWeight.w700,
  letterSpacing: -0.5,
);

static const TextStyle displayMedium = TextStyle(
  fontFamily: 'Poppins',
  fontSize: 28,
  fontWeight: FontWeight.w600,
  letterSpacing: -0.25,
);

static const TextStyle headlineLarge = TextStyle(
  fontFamily: 'Poppins',
  fontSize: 24,
  fontWeight: FontWeight.w600,
);

static const TextStyle headlineMedium = TextStyle(
  fontFamily: 'Poppins',
  fontSize: 20,
  fontWeight: FontWeight.w600,
);

static const TextStyle titleLarge = TextStyle(
  fontFamily: 'Inter',
  fontSize: 18,
  fontWeight: FontWeight.w600,
);

static const TextStyle bodyLarge = TextStyle(
  fontFamily: 'Inter',
  fontSize: 16,
  fontWeight: FontWeight.normal,
  height: 1.5,
);

static const TextStyle bodyMedium = TextStyle(
  fontFamily: 'Inter',
  fontSize: 14,
  fontWeight: FontWeight.normal,
  height: 1.4,
);

static const TextStyle labelLarge = TextStyle(
  fontFamily: 'Inter',
  fontSize: 14,
  fontWeight: FontWeight.w600,
  letterSpacing: 0.1,
);
```

### 3. Spacing System

```dart
// lib/core/theme/app_spacing.dart
class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
  
  // Padding presets
  static const EdgeInsets screenPadding = EdgeInsets.all(md);
  static const EdgeInsets cardPadding = EdgeInsets.all(md);
  static const EdgeInsets listItemPadding = EdgeInsets.symmetric(
    horizontal: md,
    vertical: sm,
  );
}
```

### 4. Border Radius

```dart
// lib/core/theme/app_radius.dart
class AppRadius {
  static const double sm = 4.0;
  static const double md = 8.0;
  static const double lg = 12.0;
  static const double xl = 16.0;
  static const double xxl = 24.0;
  static const double full = 999.0;
  
  // Presets
  static const BorderRadius card = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius button = BorderRadius.all(Radius.circular(md));
  static const BorderRadius chip = BorderRadius.all(Radius.circular(full));
}
```

---

## Dark Mode Support

### Implementation

```dart
// lib/core/theme/app_theme.dart
class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.surface,
        background: AppColors.background,
        error: AppColors.error,
      ),
      // ... other theme properties
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: AppColors.primaryLight,
        secondary: AppColors.secondaryLight,
        surface: AppColors.surfaceDark,
        background: AppColors.backgroundDark,
        error: AppColors.errorLight,
      ),
      // ... other theme properties
    );
  }
}
```

### Theme Provider

```dart
// lib/providers/theme_provider.dart
@riverpod
class ThemeMode extends _$ThemeMode {
  @override
  ThemeMode build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final saved = prefs.getString('theme_mode');
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == saved,
      orElse: () => ThemeMode.system,
    );
  }

  void setThemeMode(ThemeMode mode) {
    state = mode;
    ref.read(sharedPreferencesProvider).setString('theme_mode', mode.name);
  }
}
```

### Theme Toggle Widget

```dart
// lib/core/widgets/theme_toggle.dart
class ThemeToggle extends ConsumerWidget {
  const ThemeToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    
    return IconButton(
      icon: Icon(
        themeMode == ThemeMode.dark
            ? Icons.light_mode
            : themeMode == ThemeMode.light
                ? Icons.dark_mode
                : Icons.brightness_auto,
      ),
      onPressed: () {
        final newMode = themeMode == ThemeMode.dark
            ? ThemeMode.light
            : themeMode == ThemeMode.light
                ? ThemeMode.system
                : ThemeMode.dark;
        ref.read(themeModeProvider.notifier).setThemeMode(newMode);
      },
    );
  }
}
```

---

## Animations & Transitions

### 1. Page Transitions

```dart
// lib/core/animations/page_transitions.dart
class FadePageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;
  
  FadePageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 300),
        );
}

class SlidePageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;
  final Offset beginOffset;
  
  SlidePageRoute({
    required this.page,
    this.beginOffset = const Offset(1.0, 0.0),
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: beginOffset,
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 400),
        );
}
```

### 2. Micro-interactions

```dart
// lib/core/animations/micro_interactions.dart
class ScaleOnTap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  
  const ScaleOnTap({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.95,
  });

  @override
  State<ScaleOnTap> createState() => _ScaleOnTapState();
}

class _ScaleOnTapState extends State<ScaleOnTap>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _animation = Tween<double>(begin: 1.0, end: widget.scale).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap?.call();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _animation,
        child: widget.child,
      ),
    );
  }
}
```

### 3. Loading Animations

```dart
// lib/core/widgets/animated_loading.dart
class AnimatedLoading extends StatefulWidget {
  final double size;
  final Color? color;
  
  const AnimatedLoading({
    super.key,
    this.size = 40.0,
    this.color,
  });

  @override
  State<AnimatedLoading> createState() => _AnimatedLoadingState();
}

class _AnimatedLoadingState extends State<AnimatedLoading>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat();
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: CircularProgressIndicator(
            strokeWidth: 3.0,
            valueColor: AlwaysStoppedAnimation<Color>(
              widget.color ?? Theme.of(context).primaryColor,
            ),
          ),
        );
      },
    );
  }
}
```

---

## Enhanced Widgets

### 1. Property Card Enhancement

```dart
// lib/features/home/widgets/property_card.dart
class PropertyCard extends StatelessWidget {
  final PropertyModel property;
  
  const PropertyCard({super.key, required this.property});

  @override
  Widget build(BuildContext context) {
    return ScaleOnTap(
      onTap: () => context.push('/property/${property.id}'),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with gradient overlay
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadius.lg),
                  ),
                  child: CachedNetworkImage(
                    imageUrl: property.imageUrls.first,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => const ShimmerLoading(),
                    errorWidget: (context, url, error) => const Icon(Icons.error),
                  ),
                ),
                // Featured badge
                if (property.featuredUntil != null)
                  Positioned(
                    top: AppSpacing.sm,
                    left: AppSpacing.sm,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: AppRadius.chip,
                      ),
                      child: const Text(
                        'FEATURED',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                // Wishlist button
                Positioned(
                  top: AppSpacing.sm,
                  right: AppSpacing.sm,
                  child: Consumer(
                    builder: (context, ref, child) {
                      final isWishlisted = ref.watch(
                        isPropertyWishlistedProvider(property.id),
                      );
                      return IconButton(
                        icon: Icon(
                          isWishlisted ? Icons.favorite : Icons.favorite_border,
                          color: isWishlisted ? Colors.red : Colors.white,
                        ),
                        onPressed: () => ref
                            .read(wishlistControllerProvider.notifier)
                            .toggle(property.id),
                      );
                    },
                  ),
                ),
              ],
            ),
            // Property details
            Padding(
              padding: AppSpacing.cardPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    property.title,
                    style: Theme.of(context).textTheme.titleLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${Formatters.inr(property.price)}/month',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          property.address,
                          style: Theme.of(context).textTheme.bodyMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  // Amenities chips
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: property.amenities.take(3).map((amenity) {
                      return Chip(
                        label: Text(
                          amenity.toUpperCase(),
                          style: const TextStyle(fontSize: 10),
                        ),
                        backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
                        padding: EdgeInsets.zero,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      );
                    }).toList(),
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
```

### 2. Empty State Enhancement

```dart
// lib/core/widgets/empty_state.dart
class EmptyState extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final String? illustration;
  final VoidCallback? onAction;
  final String? actionLabel;
  
  const EmptyState({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.illustration,
    this.onAction,
    this.actionLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: AppSpacing.screenPadding,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (illustration != null)
              SvgPicture.asset(
                illustration!,
                height: 200,
                width: 200,
              )
            else if (icon != null)
              Icon(
                icon,
                size: 80,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
            if (onAction != null && actionLabel != null) ...[
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
```

### 3. Skeleton Loading

```dart
// lib/core/widgets/skeleton_loading.dart
class SkeletonLoading extends StatefulWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;
  
  const SkeletonLoading({
    super.key,
    this.width = double.infinity,
    this.height = 20.0,
    this.borderRadius,
  });

  @override
  State<SkeletonLoading> createState() => _SkeletonLoadingState();
}

class _SkeletonLoadingState extends State<SkeletonLoading>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius ?? AppRadius.md,
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Theme.of(context).colorScheme.surfaceVariant,
                Theme.of(context).colorScheme.surface,
                Theme.of(context).colorScheme.surfaceVariant,
              ],
              stops: [
                _animation.value - 0.3,
                _animation.value,
                _animation.value + 0.3,
              ],
            ),
          ),
        );
      },
    );
  }
}

class PropertyCardSkeleton extends StatelessWidget {
  const PropertyCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonLoading(height: 180),
          Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonLoading(width: 200, height: 20),
                const SizedBox(height: AppSpacing.sm),
                const SkeletonLoading(width: 100, height: 16),
                const SizedBox(height: AppSpacing.sm),
                const SkeletonLoading(width: 150, height: 14),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: const [
                    SkeletonLoading(width: 60, height: 24),
                    SizedBox(width: AppSpacing.xs),
                    SkeletonLoading(width: 60, height: 24),
                    SizedBox(width: AppSpacing.xs),
                    SkeletonLoading(width: 60, height: 24),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

---

## Onboarding Flow

### 1. Onboarding Screens

```dart
// lib/features/onboarding/screens/onboarding_screen.dart
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingItem> _items = [
    OnboardingItem(
      title: 'Find Your Perfect Home',
      description: 'Browse thousands of student housing options near your university',
      illustration: 'assets/illustrations/search.svg',
    ),
    OnboardingItem(
      title: 'Connect with Owners',
      description: 'Send inquiries and get responses directly from property owners',
      illustration: 'assets/illustrations/chat.svg',
    ),
    OnboardingItem(
      title: 'Safe & Verified',
      description: 'All properties are verified by our team for your safety',
      illustration: 'assets/illustrations/safety.svg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _items.length,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) {
                  return OnboardingPage(item: _items[index]);
                },
              ),
            ),
            // Page indicators
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _items.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 8,
                  width: _currentPage == index ? 24 : 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? Theme.of(context).primaryColor
                        : Theme.of(context).colorScheme.surfaceVariant,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            // Navigation buttons
            Padding(
              padding: AppSpacing.screenPadding,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentPage > 0)
                    TextButton(
                      onPressed: () {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                      child: const Text('Back'),
                    )
                  else
                    const SizedBox(width: 80),
                  ElevatedButton(
                    onPressed: () {
                      if (_currentPage < _items.length - 1) {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      } else {
                        _completeOnboarding();
                      }
                    },
                    child: Text(
                      _currentPage < _items.length - 1 ? 'Next' : 'Get Started',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  void _completeOnboarding() {
    // Mark onboarding as complete
    ref.read(sharedPreferencesProvider).setBool('onboarding_complete', true);
    context.go('/login');
  }
}
```

---

## Accessibility Improvements

### 1. Semantic Labels

```dart
// Add semantic labels to all interactive elements
IconButton(
  icon: const Icon(Icons.favorite),
  onPressed: () {},
  tooltip: 'Add to wishlist',
  semanticLabel: 'Add property to wishlist',
)

// Add semantic labels to images
Semantics(
  label: 'Property image: ${property.title}',
  child: CachedNetworkImage(
    imageUrl: property.imageUrls.first,
    // ...
  ),
)
```

### 2. Focus Management

```dart
// Ensure proper focus order
Focus(
  child: TextFormField(
    // ...
  ),
)

// Add focus indicators
InputDecoration(
  focusedBorder: OutlineInputBorder(
    borderSide: BorderSide(
      color: Theme.of(context).primaryColor,
      width: 2.0,
    ),
  ),
)
```

### 3. Screen Reader Support

```dart
// Add live regions for dynamic content
Semantics(
  liveRegion: true,
  child: Text(
    '${properties.length} properties found',
    style: Theme.of(context).textTheme.bodyMedium,
  ),
)

// Add hints for complex interactions
Semantics(
  hint: 'Double-tap to view property details',
  child: PropertyCard(property: property),
)
```

---

## Responsive Design

### 1. Tablet Layout

```dart
// lib/core/widgets/responsive_layout.dart
class ResponsiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;
  
  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 1200) {
          return desktop ?? tablet ?? mobile;
        } else if (constraints.maxWidth >= 600) {
          return tablet ?? mobile;
        } else {
          return mobile;
        }
      },
    );
  }
}

// Usage
ResponsiveLayout(
  mobile: PropertyListMobile(properties: properties),
  tablet: PropertyListTablet(properties: properties),
)
```

### 2. Adaptive Grid

```dart
// lib/core/widgets/adaptive_grid.dart
class AdaptiveGrid extends StatelessWidget {
  final List<Widget> children;
  final double spacing;
  
  const AdaptiveGrid({
    super.key,
    required this.children,
    this.spacing = 16.0,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 1200
            ? 4
            : constraints.maxWidth > 800
                ? 3
                : constraints.maxWidth > 600
                    ? 2
                    : 1;
        
        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            childAspectRatio: 0.75,
          ),
          itemCount: children.length,
          itemBuilder: (context, index) => children[index],
        );
      },
    );
  }
}
```

---

## Custom Illustrations

### Required Illustrations

1. **Onboarding**
   - Search illustration
   - Chat illustration
   - Safety illustration

2. **Empty States**
   - No properties found
   - No inquiries
   - No wishlist items
   - No internet connection

3. **Error States**
   - Generic error
   - Network error
   - Server error

### Illustration Style
- Flat design with subtle gradients
- Consistent color palette
- Simple, recognizable shapes
- Accessible contrast ratios

---

## Implementation Priority

### Phase 1 (Week 1-2)
- [ ] Enhanced color palette
- [ ] Typography system
- [ ] Spacing system
- [ ] Border radius system

### Phase 2 (Week 3-4)
- [ ] Dark mode support
- [ ] Theme toggle
- [ ] Basic animations

### Phase 3 (Week 5-6)
- [ ] Enhanced property card
- [ ] Skeleton loading
- [ ] Empty states

### Phase 4 (Week 7-8)
- [ ] Onboarding flow
- [ ] Accessibility improvements
- [ ] Responsive design

---

## Success Metrics

### User Experience
- App store rating > 4.5
- User satisfaction score > 80%
- Task completion rate > 90%

### Performance
- First contentful paint < 1.5s
- Time to interactive < 3.5s
- Smooth 60fps animations

### Accessibility
- WCAG 2.1 AA compliance
- Screen reader compatibility
- Keyboard navigation support

---

## Conclusion

These UI/UX improvements will transform the Kashmir Student Housing Marketplace from a functional MVP into a polished, professional application that delights users and stands out in the market. The focus on design system, animations, accessibility, and responsive design will create a cohesive and enjoyable user experience.

## Overview

This document outlines the UI/UX improvements for the Kashmir Student Housing Marketplace. The goal is to create a polished, accessible, and delightful user experience that matches modern mobile app standards.

---

## Current State Analysis

### What's Working
- ✅ Material Design 3 theme implemented
- ✅ Basic color scheme and typography
- ✅ Responsive layouts
- ✅ Loading states and error handling
- ✅ Form validation feedback

### What Needs Improvement
- ⚠️ No dark mode support
- ⚠️ Limited animations and transitions
- ⚠️ Basic iconography
- ⚠️ No custom illustrations
- ⚠️ Limited accessibility features
- ⚠️ No tablet optimization
- ⚠️ No onboarding flow
- ⚠️ Basic empty states

---

## Design System Enhancement

### 1. Color Palette

#### Current
```dart
// lib/core/theme/app_colors.dart
static const Color primary = Color(0xFF2196F3);
static const Color secondary = Color(0xFF03DAC6);
static const Color error = Color(0xFFB00020);
```

#### Enhanced
```dart
// Primary colors
static const Color primary = Color(0xFF1565C0); // Deep blue
static const Color primaryLight = Color(0xFF5E92F3);
static const Color primaryDark = Color(0xFF003C8F);

// Secondary colors
static const Color secondary = Color(0xFF00897B); // Teal
static const Color secondaryLight = Color(0xFF4EBAAA);
static const Color secondaryDark = Color(0xFF005B4F);

// Accent colors
static const Color accent = Color(0xFFFF7043); // Deep orange
static const Color accentLight = Color(0xFFFFA270);
static const Color accentDark = Color(0xFFC63F17);

// Neutral colors
static const Color background = Color(0xFFFAFAFA);
static const Color surface = Color(0xFFFFFFFF);
static const Color surfaceVariant = Color(0xFFF5F5F5);
static const Color onSurface = Color(0xFF212121);
static const Color onSurfaceVariant = Color(0xFF757575);

// Status colors
static const Color success = Color(0xFF4CAF50);
static const Color warning = Color(0xFFFFC107);
static const Color info = Color(0xFF2196F3);
```

### 2. Typography

#### Current
```dart
// lib/core/theme/app_text_styles.dart
static const TextStyle headline1 = TextStyle(fontSize: 24, fontWeight: FontWeight.bold);
static const TextStyle headline2 = TextStyle(fontSize: 20, fontWeight: FontWeight.w600);
```

#### Enhanced
```dart
// Use Google Fonts for better typography
static const TextStyle displayLarge = TextStyle(
  fontFamily: 'Poppins',
  fontSize: 32,
  fontWeight: FontWeight.w700,
  letterSpacing: -0.5,
);

static const TextStyle displayMedium = TextStyle(
  fontFamily: 'Poppins',
  fontSize: 28,
  fontWeight: FontWeight.w600,
  letterSpacing: -0.25,
);

static const TextStyle headlineLarge = TextStyle(
  fontFamily: 'Poppins',
  fontSize: 24,
  fontWeight: FontWeight.w600,
);

static const TextStyle headlineMedium = TextStyle(
  fontFamily: 'Poppins',
  fontSize: 20,
  fontWeight: FontWeight.w600,
);

static const TextStyle titleLarge = TextStyle(
  fontFamily: 'Inter',
  fontSize: 18,
  fontWeight: FontWeight.w600,
);

static const TextStyle bodyLarge = TextStyle(
  fontFamily: 'Inter',
  fontSize: 16,
  fontWeight: FontWeight.normal,
  height: 1.5,
);

static const TextStyle bodyMedium = TextStyle(
  fontFamily: 'Inter',
  fontSize: 14,
  fontWeight: FontWeight.normal,
  height: 1.4,
);

static const TextStyle labelLarge = TextStyle(
  fontFamily: 'Inter',
  fontSize: 14,
  fontWeight: FontWeight.w600,
  letterSpacing: 0.1,
);
```

### 3. Spacing System

```dart
// lib/core/theme/app_spacing.dart
class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
  
  // Padding presets
  static const EdgeInsets screenPadding = EdgeInsets.all(md);
  static const EdgeInsets cardPadding = EdgeInsets.all(md);
  static const EdgeInsets listItemPadding = EdgeInsets.symmetric(
    horizontal: md,
    vertical: sm,
  );
}
```

### 4. Border Radius

```dart
// lib/core/theme/app_radius.dart
class AppRadius {
  static const double sm = 4.0;
  static const double md = 8.0;
  static const double lg = 12.0;
  static const double xl = 16.0;
  static const double xxl = 24.0;
  static const double full = 999.0;
  
  // Presets
  static const BorderRadius card = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius button = BorderRadius.all(Radius.circular(md));
  static const BorderRadius chip = BorderRadius.all(Radius.circular(full));
}
```

---

## Dark Mode Support

### Implementation

```dart
// lib/core/theme/app_theme.dart
class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.surface,
        background: AppColors.background,
        error: AppColors.error,
      ),
      // ... other theme properties
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: AppColors.primaryLight,
        secondary: AppColors.secondaryLight,
        surface: AppColors.surfaceDark,
        background: AppColors.backgroundDark,
        error: AppColors.errorLight,
      ),
      // ... other theme properties
    );
  }
}
```

### Theme Provider

```dart
// lib/providers/theme_provider.dart
@riverpod
class ThemeMode extends _$ThemeMode {
  @override
  ThemeMode build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final saved = prefs.getString('theme_mode');
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == saved,
      orElse: () => ThemeMode.system,
    );
  }

  void setThemeMode(ThemeMode mode) {
    state = mode;
    ref.read(sharedPreferencesProvider).setString('theme_mode', mode.name);
  }
}
```

### Theme Toggle Widget

```dart
// lib/core/widgets/theme_toggle.dart
class ThemeToggle extends ConsumerWidget {
  const ThemeToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    
    return IconButton(
      icon: Icon(
        themeMode == ThemeMode.dark
            ? Icons.light_mode
            : themeMode == ThemeMode.light
                ? Icons.dark_mode
                : Icons.brightness_auto,
      ),
      onPressed: () {
        final newMode = themeMode == ThemeMode.dark
            ? ThemeMode.light
            : themeMode == ThemeMode.light
                ? ThemeMode.system
                : ThemeMode.dark;
        ref.read(themeModeProvider.notifier).setThemeMode(newMode);
      },
    );
  }
}
```

---

## Animations & Transitions

### 1. Page Transitions

```dart
// lib/core/animations/page_transitions.dart
class FadePageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;
  
  FadePageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 300),
        );
}

class SlidePageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;
  final Offset beginOffset;
  
  SlidePageRoute({
    required this.page,
    this.beginOffset = const Offset(1.0, 0.0),
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: beginOffset,
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 400),
        );
}
```

### 2. Micro-interactions

```dart
// lib/core/animations/micro_interactions.dart
class ScaleOnTap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  
  const ScaleOnTap({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.95,
  });

  @override
  State<ScaleOnTap> createState() => _ScaleOnTapState();
}

class _ScaleOnTapState extends State<ScaleOnTap>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _animation = Tween<double>(begin: 1.0, end: widget.scale).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap?.call();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _animation,
        child: widget.child,
      ),
    );
  }
}
```

### 3. Loading Animations

```dart
// lib/core/widgets/animated_loading.dart
class AnimatedLoading extends StatefulWidget {
  final double size;
  final Color? color;
  
  const AnimatedLoading({
    super.key,
    this.size = 40.0,
    this.color,
  });

  @override
  State<AnimatedLoading> createState() => _AnimatedLoadingState();
}

class _AnimatedLoadingState extends State<AnimatedLoading>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat();
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: CircularProgressIndicator(
            strokeWidth: 3.0,
            valueColor: AlwaysStoppedAnimation<Color>(
              widget.color ?? Theme.of(context).primaryColor,
            ),
          ),
        );
      },
    );
  }
}
```

---

## Enhanced Widgets

### 1. Property Card Enhancement

```dart
// lib/features/home/widgets/property_card.dart
class PropertyCard extends StatelessWidget {
  final PropertyModel property;
  
  const PropertyCard({super.key, required this.property});

  @override
  Widget build(BuildContext context) {
    return ScaleOnTap(
      onTap: () => context.push('/property/${property.id}'),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with gradient overlay
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadius.lg),
                  ),
                  child: CachedNetworkImage(
                    imageUrl: property.imageUrls.first,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => const ShimmerLoading(),
                    errorWidget: (context, url, error) => const Icon(Icons.error),
                  ),
                ),
                // Featured badge
                if (property.featuredUntil != null)
                  Positioned(
                    top: AppSpacing.sm,
                    left: AppSpacing.sm,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: AppRadius.chip,
                      ),
                      child: const Text(
                        'FEATURED',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                // Wishlist button
                Positioned(
                  top: AppSpacing.sm,
                  right: AppSpacing.sm,
                  child: Consumer(
                    builder: (context, ref, child) {
                      final isWishlisted = ref.watch(
                        isPropertyWishlistedProvider(property.id),
                      );
                      return IconButton(
                        icon: Icon(
                          isWishlisted ? Icons.favorite : Icons.favorite_border,
                          color: isWishlisted ? Colors.red : Colors.white,
                        ),
                        onPressed: () => ref
                            .read(wishlistControllerProvider.notifier)
                            .toggle(property.id),
                      );
                    },
                  ),
                ),
              ],
            ),
            // Property details
            Padding(
              padding: AppSpacing.cardPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    property.title,
                    style: Theme.of(context).textTheme.titleLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${Formatters.inr(property.price)}/month',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          property.address,
                          style: Theme.of(context).textTheme.bodyMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  // Amenities chips
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: property.amenities.take(3).map((amenity) {
                      return Chip(
                        label: Text(
                          amenity.toUpperCase(),
                          style: const TextStyle(fontSize: 10),
                        ),
                        backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
                        padding: EdgeInsets.zero,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      );
                    }).toList(),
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
```

### 2. Empty State Enhancement

```dart
// lib/core/widgets/empty_state.dart
class EmptyState extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final String? illustration;
  final VoidCallback? onAction;
  final String? actionLabel;
  
  const EmptyState({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.illustration,
    this.onAction,
    this.actionLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: AppSpacing.screenPadding,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (illustration != null)
              SvgPicture.asset(
                illustration!,
                height: 200,
                width: 200,
              )
            else if (icon != null)
              Icon(
                icon,
                size: 80,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
            if (onAction != null && actionLabel != null) ...[
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
```

### 3. Skeleton Loading

```dart
// lib/core/widgets/skeleton_loading.dart
class SkeletonLoading extends StatefulWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;
  
  const SkeletonLoading({
    super.key,
    this.width = double.infinity,
    this.height = 20.0,
    this.borderRadius,
  });

  @override
  State<SkeletonLoading> createState() => _SkeletonLoadingState();
}

class _SkeletonLoadingState extends State<SkeletonLoading>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius ?? AppRadius.md,
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Theme.of(context).colorScheme.surfaceVariant,
                Theme.of(context).colorScheme.surface,
                Theme.of(context).colorScheme.surfaceVariant,
              ],
              stops: [
                _animation.value - 0.3,
                _animation.value,
                _animation.value + 0.3,
              ],
            ),
          ),
        );
      },
    );
  }
}

class PropertyCardSkeleton extends StatelessWidget {
  const PropertyCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonLoading(height: 180),
          Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonLoading(width: 200, height: 20),
                const SizedBox(height: AppSpacing.sm),
                const SkeletonLoading(width: 100, height: 16),
                const SizedBox(height: AppSpacing.sm),
                const SkeletonLoading(width: 150, height: 14),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: const [
                    SkeletonLoading(width: 60, height: 24),
                    SizedBox(width: AppSpacing.xs),
                    SkeletonLoading(width: 60, height: 24),
                    SizedBox(width: AppSpacing.xs),
                    SkeletonLoading(width: 60, height: 24),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

---

## Onboarding Flow

### 1. Onboarding Screens

```dart
// lib/features/onboarding/screens/onboarding_screen.dart
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingItem> _items = [
    OnboardingItem(
      title: 'Find Your Perfect Home',
      description: 'Browse thousands of student housing options near your university',
      illustration: 'assets/illustrations/search.svg',
    ),
    OnboardingItem(
      title: 'Connect with Owners',
      description: 'Send inquiries and get responses directly from property owners',
      illustration: 'assets/illustrations/chat.svg',
    ),
    OnboardingItem(
      title: 'Safe & Verified',
      description: 'All properties are verified by our team for your safety',
      illustration: 'assets/illustrations/safety.svg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _items.length,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) {
                  return OnboardingPage(item: _items[index]);
                },
              ),
            ),
            // Page indicators
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _items.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 8,
                  width: _currentPage == index ? 24 : 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? Theme.of(context).primaryColor
                        : Theme.of(context).colorScheme.surfaceVariant,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            // Navigation buttons
            Padding(
              padding: AppSpacing.screenPadding,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentPage > 0)
                    TextButton(
                      onPressed: () {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                      child: const Text('Back'),
                    )
                  else
                    const SizedBox(width: 80),
                  ElevatedButton(
                    onPressed: () {
                      if (_currentPage < _items.length - 1) {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      } else {
                        _completeOnboarding();
                      }
                    },
                    child: Text(
                      _currentPage < _items.length - 1 ? 'Next' : 'Get Started',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  void _completeOnboarding() {
    // Mark onboarding as complete
    ref.read(sharedPreferencesProvider).setBool('onboarding_complete', true);
    context.go('/login');
  }
}
```

---

## Accessibility Improvements

### 1. Semantic Labels

```dart
// Add semantic labels to all interactive elements
IconButton(
  icon: const Icon(Icons.favorite),
  onPressed: () {},
  tooltip: 'Add to wishlist',
  semanticLabel: 'Add property to wishlist',
)

// Add semantic labels to images
Semantics(
  label: 'Property image: ${property.title}',
  child: CachedNetworkImage(
    imageUrl: property.imageUrls.first,
    // ...
  ),
)
```

### 2. Focus Management

```dart
// Ensure proper focus order
Focus(
  child: TextFormField(
    // ...
  ),
)

// Add focus indicators
InputDecoration(
  focusedBorder: OutlineInputBorder(
    borderSide: BorderSide(
      color: Theme.of(context).primaryColor,
      width: 2.0,
    ),
  ),
)
```

### 3. Screen Reader Support

```dart
// Add live regions for dynamic content
Semantics(
  liveRegion: true,
  child: Text(
    '${properties.length} properties found',
    style: Theme.of(context).textTheme.bodyMedium,
  ),
)

// Add hints for complex interactions
Semantics(
  hint: 'Double-tap to view property details',
  child: PropertyCard(property: property),
)
```

---

## Responsive Design

### 1. Tablet Layout

```dart
// lib/core/widgets/responsive_layout.dart
class ResponsiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;
  
  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 1200) {
          return desktop ?? tablet ?? mobile;
        } else if (constraints.maxWidth >= 600) {
          return tablet ?? mobile;
        } else {
          return mobile;
        }
      },
    );
  }
}

// Usage
ResponsiveLayout(
  mobile: PropertyListMobile(properties: properties),
  tablet: PropertyListTablet(properties: properties),
)
```

### 2. Adaptive Grid

```dart
// lib/core/widgets/adaptive_grid.dart
class AdaptiveGrid extends StatelessWidget {
  final List<Widget> children;
  final double spacing;
  
  const AdaptiveGrid({
    super.key,
    required this.children,
    this.spacing = 16.0,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 1200
            ? 4
            : constraints.maxWidth > 800
                ? 3
                : constraints.maxWidth > 600
                    ? 2
                    : 1;
        
        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            childAspectRatio: 0.75,
          ),
          itemCount: children.length,
          itemBuilder: (context, index) => children[index],
        );
      },
    );
  }
}
```

---

## Custom Illustrations

### Required Illustrations

1. **Onboarding**
   - Search illustration
   - Chat illustration
   - Safety illustration

2. **Empty States**
   - No properties found
   - No inquiries
   - No wishlist items
   - No internet connection

3. **Error States**
   - Generic error
   - Network error
   - Server error

### Illustration Style
- Flat design with subtle gradients
- Consistent color palette
- Simple, recognizable shapes
- Accessible contrast ratios

---

## Implementation Priority

### Phase 1 (Week 1-2)
- [ ] Enhanced color palette
- [ ] Typography system
- [ ] Spacing system
- [ ] Border radius system

### Phase 2 (Week 3-4)
- [ ] Dark mode support
- [ ] Theme toggle
- [ ] Basic animations

### Phase 3 (Week 5-6)
- [ ] Enhanced property card
- [ ] Skeleton loading
- [ ] Empty states

### Phase 4 (Week 7-8)
- [ ] Onboarding flow
- [ ] Accessibility improvements
- [ ] Responsive design

---

## Success Metrics

### User Experience
- App store rating > 4.5
- User satisfaction score > 80%
- Task completion rate > 90%

### Performance
- First contentful paint < 1.5s
- Time to interactive < 3.5s
- Smooth 60fps animations

### Accessibility
- WCAG 2.1 AA compliance
- Screen reader compatibility
- Keyboard navigation support

---

## Conclusion

These UI/UX improvements will transform the Kashmir Student Housing Marketplace from a functional MVP into a polished, professional application that delights users and stands out in the market. The focus on design system, animations, accessibility, and responsive design will create a cohesive and enjoyable user experience.

