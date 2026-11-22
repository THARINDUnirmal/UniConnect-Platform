import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:uniconnect_platform/view/single_screens/group_screen.dart';
import 'package:uniconnect_platform/view/single_screens/jobs_screen.dart';
import 'package:uniconnect_platform/view/single_screens/events_screen.dart';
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
        page = GroupScreen();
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
            offset: Offset(-65, 13),
            child: Image.asset(
              "assets/images/uni connect text.png",
              width: MediaQuery.of(context).size.width * 0.9,
              fit: BoxFit.cover,
            ),
          ),
        ),
        Spacer(),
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

  // CATEGORY FILTERS
  Widget _buildCategories() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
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
            text: "Groups",
            iconUrl: "assets/icons/group.svg",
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
      ),
    );
  }

  // UNIVERSITY BANNER

  Widget _buildUniversityBanner() {
    return ClipRRect(
      borderRadius: BorderRadiusGeometry.circular(20),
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

  // POPULAR GROUPS

  Widget _buildPopularGroups(double cardWidth) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          groupCard(
            groupName: "Computer Science",
            imageUrl: "https://tse2.mm.bing.net/th/id/OIP.8mpvkgeRcr4ceW9IdbVPLgHaHW?r=0&pid=ImgDet&w=184&h=182&c=7&dpr=1.3&o=7&rm=3",
            memberCount: "1.5k",
            cardWidth: cardWidth,
          ),
          groupCard(
            groupName: "Flutter Developers",
            imageUrl: "https://th.bing.com/th?q=Flutter+App+Logo+Icon&w=120&h=120&c=1&rs=1&qlt=70&r=0&o=7&cb=1&dpr=1.3&pid=InlineBlock&rm=3&mkt=en-WW&cc=LK&setlang=en&adlt=moderate&t=1&mw=247",
            memberCount: "1.9k",
            cardWidth: cardWidth,
          ),
          groupCard(
            groupName: "Job Opportunities",
            imageUrl: "https://th.bing.com/th/id/OIP.davcDlBGs4gGtv9IfYAQogHaE8?w=237&h=180&c=7&r=0&o=7&dpr=1.3&pid=1.7&rm=3",
            memberCount: "1.5k",
            cardWidth: cardWidth,
          ),
        ],
      ),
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
        border: Border.all(color: const Color(0xFFE9EEE9)),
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

            final groupCardWidth = screenWidth < 500
                ? 220.0
                : screenWidth < 800
                ? 245.0
                : 265.0;

            return Center(
              child: SizedBox(
                width: contentWidth,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth < 600 ? 16 : 24,
                      vertical: 12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(),

                        _buildExploreTitle(),

                        const SizedBox(height: 22),

                        _buildCategories(),

                        const SizedBox(height: 22),

                        _buildUniversityBanner(),

                        const SizedBox(height: 28),

                        _sectionHeader(
                          title: "Popular Groups",
                          subtitle: "Find your people and join the community",
                          action: "See all",
                          onAction: () => _navigateTo(1),
                        ),

                        const SizedBox(height: 16),

                        _buildPopularGroups(groupCardWidth),

                        const SizedBox(height: 30),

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

// GROUP CARD
Widget groupCard({
  required String groupName,
  required String imageUrl,
  required String memberCount,
  required double cardWidth,
}) {
  return Container(
    width: cardWidth,
    margin: const EdgeInsets.only(right: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(21),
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
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // GROUP IMAGE
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.network(
            imageUrl,
            width: 90,
            height: 90,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: 90,
                height: 90,
                decoration: const BoxDecoration(color: Color(0xFFEAF5EC)),
                child: const Icon(
                  Icons.groups_rounded,
                  size: 35,
                  color: Color(0xFF2E7D32),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 13),

        // GROUP NAME
        SizedBox(
          height: 42,
          child: Center(
            child: Text(
              groupName,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Color(0xFF202720),
                height: 1.3,
              ),
            ),
          ),
        ),

        const SizedBox(height: 8),

        // MEMBER COUNT
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              "assets/icons/group.svg",
              width: 16,
              colorFilter: const ColorFilter.mode(
                Colors.black45,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                "$memberCount members",
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 15),

        // JOIN BUTTON
        SizedBox(
          width: double.infinity,
          height: 39,
          child: ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEAF5EC),
              foregroundColor: const Color(0xFF2E7D32),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              "Join Group",
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ],
    ),
  );
}

// CATEGORY FILTER

Widget filterWidget({
  required String text,
  required String iconUrl,
  required bool selected,
  required VoidCallback? onTap,
}) {
  return Padding(
    padding: const EdgeInsets.only(right: 9),
    child: InkWell(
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
    ),
  );
}
