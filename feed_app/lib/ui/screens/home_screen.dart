import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../blocs/feed/feed_bloc.dart';
import '../../blocs/location/location_bloc.dart';
import '../widgets/post_card.dart';
import '../widgets/shimmer_loader.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  late TabController _tabController;
  int _selectedNavIndex = 0;

  final List<String> _tabs = ['Post', 'Nova', 'News', 'Article'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<FeedBloc>().add(LoadMoreFeed());
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildFeedTab(),
                _buildPlaceholderTab('Nova'),
                _buildPlaceholderTab('News'),
                _buildPlaceholderTab('Article'),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BottomNavBar(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      surfaceTintColor: Colors.white,
      leadingWidth: 48,
      leading: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: IconButton(
          icon: const Icon(Icons.menu, color: Colors.black87, size: 24),
          onPressed: () {},
          splashRadius: 22,
        ),
      ),
      title: Text(
        'BHARATNOVA',
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.w800,
          fontSize: 18,
          color: Colors.black,
          letterSpacing: 1.5,
        ),
      ),
      centerTitle: true,
      actions: [
        BlocBuilder<LocationBloc, LocationState>(
          builder: (context, state) {
            String city = 'Loading ...';
            if (state is LocationLoaded) city = state.city;
            return Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: () {},
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on,
                      color: Color(0xFF1565C0),
                      size: 16,
                    ),
                    const SizedBox(width: 3),
                    SizedBox(
                      width: 80,
                      child: Text(
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        city,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(0.5),
        child: Container(height: 0.5, color: Colors.grey[200]),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        tabs: _tabs.map((t) => Tab(text: t)).toList(),
        labelStyle: GoogleFonts.poppins(
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
        unselectedLabelStyle: GoogleFonts.poppins(
          fontWeight: FontWeight.w400,
          fontSize: 14,
        ),
        labelColor: Colors.black,
        unselectedLabelColor: Colors.grey[500],
        indicatorColor: Colors.black,
        indicatorWeight: 2.5,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: Colors.grey[200],
        splashFactory: NoSplash.splashFactory,
        overlayColor: WidgetStateProperty.all(Colors.transparent),
      ),
    );
  }

  Widget _buildFeedTab() {
    return RefreshIndicator(
      color: const Color(0xFF1565C0),
      onRefresh: () async {
        context.read<FeedBloc>().add(FetchFeed(isRefresh: true));
        context.read<LocationBloc>().add(FetchLocation());
      },
      child: BlocBuilder<FeedBloc, FeedState>(
        builder: (context, state) {
          if (state is FeedInitial ||
              (state is FeedLoading && state is! FeedLoaded)) {
            return const ShimmerLoader();
          }

          if (state is FeedError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    state.message,
                    style: GoogleFonts.poppins(color: Colors.black54),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1565C0),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () {
                      context.read<FeedBloc>().add(FetchFeed());
                    },
                    child: Text(
                      'Retry',
                      style: GoogleFonts.poppins(fontSize: 13),
                    ),
                  ),
                ],
              ),
            );
          }

          if (state is FeedLoaded) {
            return ListView.builder(
              controller: _scrollController,
              padding: EdgeInsets.zero,
              itemCount: state.posts.length + 1,
              itemBuilder: (context, index) {
                if (index >= state.posts.length) {
                  return state.hasReachedMax
                      ? const SizedBox(height: 16)
                      : const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF1565C0),
                            ),
                          ),
                        );
                }
                return PostCard(post: state.posts[index]);
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildPlaceholderTab(String label) {
    return Center(
      child: Text(
        '$label coming soon',
        style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[400]),
      ),
    );
  }
}

class _BottomNavBar extends StatefulWidget {
  @override
  State<_BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<_BottomNavBar> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[200]!, width: 0.8)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 50,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _NavItem(
                          icon: Icons.home_rounded,
                          index: 0,
                          selectedIndex: _selectedIndex,
                          onTap: (i) => setState(() => _selectedIndex = i),
                        ),
                        _NavItem(
                          icon: Icons.search,
                          index: 1,
                          selectedIndex: _selectedIndex,
                          onTap: (i) => setState(() => _selectedIndex = i),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 60),

                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _NavItem(
                          icon: Icons.notifications_none_rounded,
                          index: 4,
                          selectedIndex: _selectedIndex,
                          onTap: (i) => setState(() => _selectedIndex = i),
                        ),
                        _NavItem(
                          isAvatar: true,
                          index: 5,
                          selectedIndex: _selectedIndex,
                          onTap: (i) => setState(() => _selectedIndex = i),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Positioned(
                top: -24,
                child: GestureDetector(
                  onTap: () => setState(() => _selectedIndex = 2),
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF1A1F5E),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x331A1F5E),
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Radial line decoration
                        CustomPaint(
                          size: const Size(56, 56),
                          painter: _RadialLinesPainter(),
                        ),
                        const Icon(Icons.add, color: Colors.white, size: 26),
                      ],
                    ),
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

class _NavItem extends StatelessWidget {
  final IconData? icon;
  final int index;
  final int selectedIndex;
  final void Function(int) onTap;
  final double width;
  final bool isAvatar;

  const _NavItem({
    required this.index,
    required this.selectedIndex,
    required this.onTap,
    this.icon,
    this.width = 48,
    this.isAvatar = false,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = selectedIndex == index;

    if (icon == null && !isAvatar) return SizedBox(width: width); // FAB spacer

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onTap(index),
      child: SizedBox(
        width: width,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isAvatar)
              CircleAvatar(
                radius: 14,
                backgroundImage: const NetworkImage(
                  'https://i.pravatar.cc/100',
                ),
              )
            else
              Icon(
                icon,
                size: 24,
                color: isSelected ? Colors.black : Colors.grey[400],
              ),
            if (isSelected && !isAvatar) ...[
              const SizedBox(height: 4),
              Container(
                width: 5,
                height: 5,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Draws the subtle radial lines on the FAB
class _RadialLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.15)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    const lineCount = 20;
    const radius = 26.0;

    for (int i = 0; i < lineCount; i++) {
      final angle = (i / lineCount) * 2 * 3.14159;
      canvas.drawLine(
        center,
        Offset(
          center.dx + radius * cos(angle),
          center.dy + radius * sin(angle),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_) => false;
}
