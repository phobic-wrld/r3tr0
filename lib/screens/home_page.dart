import 'package:flutter/material.dart';
import 'dart:ui'; // For ImageFilter
import 'package:flutter_animate/flutter_animate.dart';
import '../widgets/product_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      setState(() {
        _scrollOffset = _scrollController.offset;
      });
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // --- DATA MOCKS ---
  final List<Map<String, String>> freshDrops = const [
    {
      'name': 'NISMO R34 JACKET',
      'price': 'KES 12,500',
      'image':
          'https://images.unsplash.com/photo-1562157873-818bc0726f68?q=80&w=800&auto=format&fit=crop',
    },
    {
      'name': 'RX-7 FD TEE',
      'price': 'KES 4,500',
      'image':
          'https://images.unsplash.com/photo-1583743814966-8936f5b7be1a?q=80&w=800&auto=format&fit=crop',
    },
    {
      'name': 'HKS BOOST GAUGE',
      'price': 'KES 8,200',
      'image':
          'https://images.unsplash.com/photo-1616422285623-13ff0162193c?q=80&w=800&auto=format&fit=crop',
    },
  ];

  final List<Map<String, String>> vhsTapes = const [
    {
      'title': 'MIDNIGHT CLUB TOKYO',
      'duration': '12:40',
      'image':
          'https://images.unsplash.com/photo-1542361345-89e58247f2d5?q=80&w=800&auto=format&fit=crop',
    },
    {
      'title': 'DRIFT BIBLE VOL. 4',
      'duration': '45:00',
      'image':
          'https://images.unsplash.com/photo-1568605117036-5fe5e7bab0b7?q=80&w=800&auto=format&fit=crop',
    },
    {
      'title': 'WANGAN RUN',
      'duration': '08:15',
      'image':
          'https://images.unsplash.com/photo-1492144534655-ae79c964c9d7?q=80&w=800&auto=format&fit=crop',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Dynamic Colors
    final primaryColor = theme.primaryColor;
    final bgColor = theme.scaffoldBackgroundColor;
    // FIX 1: Removed unused 'surfaceColor' variable

    return Scaffold(
      backgroundColor: bgColor,
      extendBodyBehindAppBar: true,
      body: CustomScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        slivers: [
          // 1. IMMERSIVE PARALLAX HERO
          SliverAppBar(
            expandedHeight: 550,
            pinned: true,
            backgroundColor: isDark ? Colors.black : Colors.white,
            elevation: 0,
            leading: const SizedBox(), // Hides back button
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: EdgeInsets.zero,
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Parallax Image
                  Positioned.fill(
                    top: -_scrollOffset * 0.5, // Parallax effect
                    bottom: _scrollOffset * 0.5,
                    child: Image.network(
                      'https://images.unsplash.com/photo-1626668893632-6f3a4466d22f?q=80&w=1600', // JDM GTR
                      fit: BoxFit.cover,
                      color: isDark
                          ? Colors.black.withValues(alpha: 0.3)
                          : Colors.white.withValues(alpha: 0.1),
                      colorBlendMode: isDark
                          ? BlendMode.darken
                          : BlendMode.lighten,
                    ),
                  ),

                  // Gradient Overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          bgColor.withValues(alpha: 0.1),
                          bgColor,
                        ],
                        stops: const [0.5, 0.8, 1.0],
                      ),
                    ),
                  ),

                  // Hero Text Content
                  Positioned(
                    bottom: 60,
                    left: 24,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // "Recording" Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.red, width: 1.5),
                            color: Colors.red.withValues(alpha: 0.1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                  )
                                  .animate(
                                    onPlay: (c) => c.repeat(reverse: true),
                                  )
                                  .fadeIn(duration: 600.ms)
                                  .fadeOut(delay: 600.ms),
                              const SizedBox(width: 6),
                              const Text(
                                "REC // LIVE",
                                style: TextStyle(
                                  color: Colors.red,
                                  fontFamily: 'Courier',
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                              "NIGHT\nRUNNERS",
                              style: TextStyle(
                                fontFamily: 'RussoOne',
                                fontSize: 56,
                                height: 0.9,
                                color: isDark ? Colors.white : Colors.black,
                                shadows: [
                                  Shadow(
                                    color: primaryColor,
                                    offset: const Offset(-2, 2),
                                  ),
                                ],
                              ),
                            )
                            .animate()
                            .slideX(begin: -0.1, duration: 600.ms)
                            .fadeIn(),
                        const SizedBox(height: 12),
                        Text(
                          "Est. 1994 // Tokyo Highway Circuit",
                          style: TextStyle(
                            fontFamily: 'Courier',
                            color: isDark ? Colors.grey[300] : Colors.grey[800],
                            fontSize: 14,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. MAIN CONTENT SCROLL
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- VHS ARCHIVES (Video) ---
                  _SectionHeader(
                    title: "VHS ARCHIVES",
                    isDark: isDark,
                    color: primaryColor,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 200,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      scrollDirection: Axis.horizontal,
                      itemCount: vhsTapes.length,
                      // FIX 2: Changed (_, __) to (context, index)
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 16),
                      itemBuilder: (context, index) {
                        return _VHSCard(
                          data: vhsTapes[index],
                          isDark: isDark,
                          primary: primaryColor,
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 50),

                  // --- THE VAULT (Locked) ---
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _SectionHeader(
                          title: "THE VAULT",
                          isDark: isDark,
                          color: primaryColor,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: primaryColor.withValues(alpha: 0.1),
                            border: Border.all(color: primaryColor),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.lock, size: 14, color: primaryColor),
                              const SizedBox(width: 6),
                              Text(
                                "MEMBERS ONLY",
                                style: TextStyle(
                                  color: primaryColor,
                                  fontFamily: 'Courier',
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Vault Grid
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 0.8,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      children: [
                        _VaultItem(
                          isDark: isDark,
                          primary: primaryColor,
                          image:
                              'https://images.unsplash.com/photo-1552346154-21d32810aba3?q=80&w=800',
                        ),
                        _VaultItem(
                          isDark: isDark,
                          primary: primaryColor,
                          image:
                              'https://images.unsplash.com/photo-1597686588663-d15321593c6f?q=80&w=800',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 50),

                  // --- FRESH DROPS (Merch) ---
                  _SectionHeader(
                    title: "GARAGE SUPPLY",
                    isDark: isDark,
                    color: primaryColor,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 280,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      scrollDirection: Axis.horizontal,
                      itemCount: freshDrops.length,
                      // FIX 3: Changed (_, __) to (context, index)
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 16),
                      itemBuilder: (context, index) {
                        return ProductCard(
                          name: freshDrops[index]['name']!,
                          price: freshDrops[index]['price']!,
                          imagePath: freshDrops[index]['image']!,
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 40),

                  // --- RETRO FOOTER WITH NEWSLETTER ---
                  _RetroFooter(isDark: isDark, primary: primaryColor),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- WIDGETS ---

class _SectionHeader extends StatelessWidget {
  final String title;
  final bool isDark;
  final Color color;

  const _SectionHeader({
    required this.title,
    required this.isDark,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Container(
            width: 5,
            height: 24,
            color: color,
            margin: const EdgeInsets.only(right: 12),
          ),
          Text(
            title,
            style: TextStyle(
              fontFamily: 'RussoOne',
              fontSize: 22,
              letterSpacing: 1.5,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}

class _VHSCard extends StatelessWidget {
  final Map<String, String> data;
  final bool isDark;
  final Color primary;

  const _VHSCard({
    required this.data,
    required this.isDark,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Image Area
          Expanded(
            flex: 3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(data['image']!, fit: BoxFit.cover),
                // Play Overlay
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      shape: BoxShape.circle,
                      border: Border.all(color: primary, width: 2),
                    ),
                    child: Icon(Icons.play_arrow, color: primary, size: 28),
                  ),
                ),
                // Timecode
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    color: Colors.black,
                    child: Text(
                      data['duration']!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontFamily: 'Courier',
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Title Area
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.centerLeft,
              child: Text(
                data['title']!,
                style: TextStyle(
                  fontFamily: 'RussoOne',
                  color: isDark ? Colors.white : Colors.black,
                  fontSize: 14,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VaultItem extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final String image;

  const _VaultItem({
    required this.isDark,
    required this.primary,
    required this.image,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Blurred Image
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Image.network(
            image,
            fit: BoxFit.cover,
            color: Colors.black.withValues(alpha: 0.5),
            colorBlendMode: BlendMode.darken,
          ),
        ),
        // Overlay Pattern
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: primary.withValues(alpha: 0.3)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [primary.withValues(alpha: 0.05), Colors.transparent],
            ),
          ),
        ),
        // Lock UI
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 32, color: primary),
            const SizedBox(height: 8),
            Text(
              "ACCESS DENIED",
              style: TextStyle(
                fontFamily: 'RussoOne',
                color: primary,
                fontSize: 12,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "TAP TO UNLOCK",
              style: TextStyle(
                fontFamily: 'Courier',
                color: Colors.white70,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// --- RETRO FOOTER WITH NEWSLETTER AND TV GLITCH EFFECT ---
class _RetroFooter extends StatefulWidget {
  final bool isDark;
  final Color primary;

  const _RetroFooter({required this.isDark, required this.primary});

  @override
  State<_RetroFooter> createState() => _RetroFooterState();
}

class _RetroFooterState extends State<_RetroFooter>
    with SingleTickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  bool _isSubscribed = false;
  late AnimationController _glitchController;

  @override
  void initState() {
    super.initState();
    _glitchController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _glitchController.dispose();
    super.dispose();
  }

  void _subscribe() {
    if (_emailController.text.isNotEmpty &&
        _emailController.text.contains('@')) {
      setState(() {
        _isSubscribed = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Welcome to Retro Motorsports Newsletter!',
            style: TextStyle(fontFamily: 'Courier'),
          ),
          backgroundColor: widget.primary,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          // TV Glitch Effect Banner
          AnimatedBuilder(
            animation: _glitchController,
            builder: (context, child) {
              final glitchValue = _glitchController.value;
              final showGlitch = glitchValue > 0.9 || glitchValue < 0.1;

              return Stack(
                children: [
                  // Main Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 30,
                      horizontal: 20,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: widget.isDark
                            ? [const Color(0xFF0a0a0a), const Color(0xFF1a1a1a)]
                            : [
                                const Color(0xFF1a1a1a),
                                const Color(0xFF2a2a2a),
                              ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: widget.primary.withValues(alpha: 0.5),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: widget.primary.withValues(alpha: 0.2),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Glitch Text Effect
                        _GlitchText(
                          text: 'RETRO MOTORSPORTS',
                          primary: widget.primary,
                          isDark: widget.isDark,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'EST. 1994 // TOKYO HIGHWAY CIRCUIT',
                          style: TextStyle(
                            fontFamily: 'Courier',
                            fontSize: 12,
                            color: widget.isDark
                                ? Colors.grey[400]
                                : Colors.grey[600],
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Glitch Overlay
                  if (showGlitch)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: widget.primary.withValues(alpha: 0.1),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(
                            'https://images.unsplash.com/photo-1568605117036-5fe5e7bab0b7?q=80&w=800',
                            fit: BoxFit.cover,
                            color: Colors.black.withValues(alpha: 0.7),
                            colorBlendMode: BlendMode.darken,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),

          const SizedBox(height: 30),

          // Newsletter Section
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: widget.isDark ? const Color(0xFF1A1A1A) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: widget.isDark ? Colors.white12 : Colors.black12,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.mail_outline, color: widget.primary, size: 24),
                    const SizedBox(width: 12),
                    Text(
                      'JOIN THE CREW',
                      style: TextStyle(
                        fontFamily: 'RussoOne',
                        fontSize: 18,
                        color: widget.isDark ? Colors.white : Colors.black,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Get exclusive drops, race event updates & vintage vibes straight to your inbox.',
                  style: TextStyle(
                    fontFamily: 'Courier',
                    fontSize: 12,
                    color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 16),
                if (_isSubscribed)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: widget.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: widget.primary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: widget.primary),
                        const SizedBox(width: 12),
                        Text(
                          'YOU\'RE IN! Stay tuned for updates.',
                          style: TextStyle(
                            fontFamily: 'Courier',
                            color: widget.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: widget.isDark
                                ? const Color(0xFF2A2A2A)
                                : Colors.grey[100],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: widget.isDark
                                  ? Colors.white12
                                  : Colors.black12,
                            ),
                          ),
                          child: TextField(
                            controller: _emailController,
                            style: TextStyle(
                              fontFamily: 'Courier',
                              color: widget.isDark
                                  ? Colors.white
                                  : Colors.black,
                            ),
                            decoration: InputDecoration(
                              hintText: 'your@email.com',
                              hintStyle: TextStyle(
                                fontFamily: 'Courier',
                                color: widget.isDark
                                    ? Colors.grey[600]
                                    : Colors.grey[400],
                              ),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        decoration: BoxDecoration(
                          color: widget.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _subscribe,
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 14,
                              ),
                              child: Text(
                                'SUBSCRIBE',
                                style: TextStyle(
                                  fontFamily: 'RussoOne',
                                  fontSize: 12,
                                  color: widget.isDark
                                      ? Colors.black
                                      : Colors.white,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Social Links
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _SocialIcon(
                icon: Icons.camera_alt,
                primary: widget.primary,
                isDark: widget.isDark,
              ),
              _SocialIcon(
                icon: Icons.chat_bubble,
                primary: widget.primary,
                isDark: widget.isDark,
              ),
              _SocialIcon(
                icon: Icons.video_library,
                primary: widget.primary,
                isDark: widget.isDark,
              ),
              _SocialIcon(
                icon: Icons.phone,
                primary: widget.primary,
                isDark: widget.isDark,
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Copyright
          Text(
            '© 1994 RETRO MOTORSPORTS // ALL RIGHTS RESERVED',
            style: TextStyle(
              fontFamily: 'Courier',
              fontSize: 10,
              color: widget.isDark ? Colors.grey[600] : Colors.grey[400],
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

// Glitch Text Widget
class _GlitchText extends StatelessWidget {
  final String text;
  final Color primary;
  final bool isDark;

  const _GlitchText({
    required this.text,
    required this.primary,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Cyan offset
        Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'RussoOne',
            fontSize: 24,
            color: Colors.cyan.withValues(alpha: 0.8),
            letterSpacing: 2,
            shadows: [Shadow(color: Colors.cyan, blurRadius: 10)],
          ),
        ),
        // Magenta offset
        Transform.translate(
          offset: const Offset(2, 0),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'RussoOne',
              fontSize: 24,
              color: const Color(0xFFFF00FF).withValues(alpha: 0.8),
              letterSpacing: 2,
              shadows: [Shadow(color: const Color(0xFFFF00FF), blurRadius: 10)],
            ),
          ),
        ),
        // Main text
        Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'RussoOne',
            fontSize: 24,
            color: isDark ? Colors.white : Colors.black,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }
}

// Social Icon Widget
class _SocialIcon extends StatelessWidget {
  final IconData icon;
  final Color primary;
  final bool isDark;

  const _SocialIcon({
    required this.icon,
    required this.primary,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.1),
        shape: BoxShape.circle,
        border: Border.all(color: primary.withValues(alpha: 0.3)),
      ),
      child: IconButton(
        icon: Icon(icon, color: primary, size: 20),
        onPressed: () {},
      ),
    );
  }
}
