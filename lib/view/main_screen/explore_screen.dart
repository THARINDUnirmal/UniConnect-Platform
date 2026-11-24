import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:uniconnect_platform/view/event/events_screen.dart';
import 'package:uniconnect_platform/view/message/chat_list_screen.dart';
import 'package:uniconnect_platform/view/single_screens/jobs_screen.dart';
import 'package:uniconnect_platform/view/game/uniconnect_learn_play.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  int index = 0;

  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color darkGreen = Color(0xFF17652A);
  static const Color lightGreen = Color(0xFFEAF5EC);
  static const Color backgroundColor = Color(0xFFF7F9F7);

  void _navigateTo(int selectedIndex) {
    setState(() {
      index = selectedIndex;
    });

    Widget? page;

    switch (selectedIndex) {
      case 1:
        page = ChatListScreen();
        break;
      case 2:
        page = JobsScreen();
        break;
      case 3:
        page = const GameHubScreen();
        break;
      case 4:
        page = EventsScreen();
        break;
    }

    if (page != null) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => page!));
    }
  }

  // HEADER
  Widget _buildHeader() {
    return Row(
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.65,
          height: MediaQuery.of(context).size.height * 0.1,
          child: Transform.translate(
            offset: const Offset(-65, 13),
            child: Image.asset(
              "assets/images/uni connect text.png",
              width: MediaQuery.of(context).size.width * 0.9,
              fit: BoxFit.cover,
            ),
          ),
        ),
        const Spacer(),
        _headerButton(icon: Icons.notifications_none_rounded, onTap: () {}),
        const SizedBox(width: 8),
        _headerButton(icon: Icons.search_rounded, onTap: () {}),
      ],
    );
  }

  Widget _headerButton({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        width: 43,
        height: 43,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFFE8EEE8)),
        ),
        child: Icon(icon, size: 21, color: Colors.black87),
      ),
    );
  }

  // EXPLORE TITLE
  Widget _buildExploreTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 18),
        const Text(
          "Explore",
          style: TextStyle(
            fontSize: 29,
            fontWeight: FontWeight.w800,
            color: Color(0xFF202720),
            letterSpacing: -0.7,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          "Discover people, groups, opportunities\nand more around your university.",
          style: TextStyle(
            fontSize: 13.5,
            height: 1.6,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  // CATEGORY FILTERS - NO HORIZONTAL SCROLL
  Widget _buildCategories() {
    return Wrap(
      spacing: 9,
      runSpacing: 10,
      children: [
        filterWidget(
          onTap: () {
            setState(() => index = 0);
          },
          selected: index == 0,
          text: "All",
          iconUrl: "assets/icons/compass.svg",
        ),
        filterWidget(
          onTap: () => _navigateTo(1),
          selected: index == 1,
          text: "Chats",
          iconUrl: "assets/icons/message-circle.svg",
        ),
        filterWidget(
          onTap: () => _navigateTo(2),
          selected: index == 2,
          text: "Jobs",
          iconUrl: "assets/icons/briefcase-business.svg",
        ),
        filterWidget(
          onTap: () => _navigateTo(3),
          selected: index == 3,
          text: "Games",
          iconUrl: "assets/icons/gamepad.svg",
        ),
        filterWidget(
          onTap: () => _navigateTo(4),
          selected: index == 4,
          text: "Events",
          iconUrl: "assets/icons/calendar-days.svg",
        ),
      ],
    );
  }

  // UNIVERSITY BANNER
  Widget _buildUniversityBanner() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Image.asset("assets/images/university.png", fit: BoxFit.cover),
    );
  }

  // SECTION HEADER
  Widget _sectionHeader({
    required String title,
    required String subtitle,
    String? action,
    VoidCallback? onAction,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF202720),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
        if (action != null)
          TextButton(
            onPressed: onAction,
            child: Text(
              action,
              style: const TextStyle(
                color: primaryGreen,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }

  // POPULAR GAMES
  Widget _buildPopularGames(double cardWidth) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        gameCard(
          gameName: "Bug Hunter",
          description: "Find bugs and test your coding skills.",
          icon: Icons.bug_report_rounded,
          cardWidth: cardWidth,
          gradientColors: const [Color(0xFF144D35), Color(0xFF2E7D32)],
          onTap: () => _navigateTo(3),
        ),
        gameCard(
          gameName: "Logic Maze",
          description: "Solve puzzles and find your way out.",
          icon: Icons.psychology_alt_rounded,
          cardWidth: cardWidth,
          gradientColors: const [Color(0xFF174E70), Color(0xFF258BB3)],
          onTap: () => _navigateTo(3),
        ),
        gameCard(
          gameName: "Binary Blitz",
          description: "Challenge yourself with binary numbers.",
          icon: Icons.memory_rounded,
          cardWidth: cardWidth,
          gradientColors: const [Color(0xFF53328B), Color(0xFF8863D9)],
          onTap: () => _navigateTo(3),
        ),
        gameCard(
          gameName: "Code Clash",
          description: "Put your programming knowledge to the test.",
          icon: Icons.code_rounded,
          cardWidth: cardWidth,
          gradientColors: const [Color(0xFF9B4A20), Color(0xFFDF853C)],
          onTap: () => _navigateTo(3),
        ),
      ],
    );
  }

  // TRENDING PLACEHOLDER
  Widget _buildTrendingPlaceholder() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Color(0xFFE9EEE9)),
      ),
      child: Column(
        children: [
          Container(
            width: 65,
            height: 65,
            decoration: BoxDecoration(
              color: lightGreen,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.trending_up_rounded,
              color: primaryGreen,
              size: 32,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            "Discover what's trending",
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          const SizedBox(height: 6),
          Text(
            "Popular discussions and posts from your community.",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // RESPONSIVE MAIN UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;

            final contentWidth = screenWidth > 900 ? 850.0 : screenWidth;

            final horizontalPadding = screenWidth < 600 ? 16.0 : 24.0;

            final availableWidth = contentWidth - (horizontalPadding * 2);

            final gameCardWidth = screenWidth < 500
                ? (availableWidth - 12) / 2
                : screenWidth < 800
                ? (availableWidth - 12) / 2
                : (availableWidth - 24) / 3;

            return Center(
              child: SizedBox(
                width: contentWidth,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: 12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(),

                        _buildExploreTitle(),

                        const SizedBox(height: 22),

                        // CATEGORY FILTERS
                        _buildCategories(),

                        const SizedBox(height: 22),

                        // UNIVERSITY BANNER
                        _buildUniversityBanner(),

                        const SizedBox(height: 28),

                        // POPULAR GAMES SECTION
                        _sectionHeader(
                          title: "Popular Games",
                          subtitle: "Play, learn and challenge yourself",
                          action: "See all",
                          onAction: () => _navigateTo(3),
                        ),

                        const SizedBox(height: 16),

                        _buildPopularGames(gameCardWidth),

                        const SizedBox(height: 30),

                        // TRENDING POSTS
                        _sectionHeader(
                          title: "Trending Posts",
                          subtitle: "Discover what's happening around you",
                        ),

                        const SizedBox(height: 16),

                        _buildTrendingPlaceholder(),

                        const SizedBox(height: 25),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// GAME CARD
Widget gameCard({
  required String gameName,
  required String description,
  required IconData icon,
  required double cardWidth,
  required List<Color> gradientColors,
  required VoidCallback onTap,
}) {
  return SizedBox(
    width: cardWidth,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 218,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE9EEE9)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.025),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // GAME ICON
              Container(
                width: double.infinity,
                height: 92,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: gradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -12,
                      top: -12,
                      child: Icon(
                        Icons.circle,
                        size: 75,
                        color: Colors.white.withOpacity(0.06),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      bottom: 0,
                      child: Icon(icon, size: 42, color: Colors.white),
                    ),
                    Positioned(
                      right: 9,
                      bottom: 8,
                      child: Icon(
                        Icons.play_circle_fill_rounded,
                        size: 21,
                        color: Colors.white.withOpacity(0.85),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // GAME NAME
              Text(
                gameName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF202720),
                ),
              ),

              const SizedBox(height: 5),

              // DESCRIPTION
              Expanded(
                child: Text(
                  description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.4,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),

              // PLAY BUTTON
              Row(
                children: [
                  const Text(
                    "Play now",
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 14,
                    color: Color(0xFF2E7D32),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

// CATEGORY FILTER CHIP
Widget filterWidget({
  required String text,
  required String iconUrl,
  required bool selected,
  required VoidCallback? onTap,
}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(30),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 17),
      height: 43,
      decoration: BoxDecoration(
        color: selected ? const Color(0xFF2E7D32) : const Color(0xFFEAF5EC),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: selected ? Colors.transparent : const Color(0xFFDCEBDD),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            iconUrl,
            width: 17,
            colorFilter: ColorFilter.mode(
              selected ? Colors.white : const Color(0xFF2E7D32),
              BlendMode.srcIn,
            ),
          ),
          const SizedBox(width: 7),
          Text(
            text,
            style: TextStyle(
              fontSize: 12.5,
              color: selected ? Colors.white : const Color(0xFF2E7D32),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}
