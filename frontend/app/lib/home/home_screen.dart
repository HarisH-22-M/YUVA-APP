import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'meeting/drawer.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'meeting/meetup.dart';
import 'community/communities_page.dart';
import 'community/chatbot_page.dart';
import 'community/funds_page.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Lottie.asset("assets/Global.json"),
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'fundsFab',
            backgroundColor: Colors.green,
            icon: const Icon(Icons.attach_money, color: Colors.white),
            label: const Text('Funds', style: TextStyle(color: Colors.white)),
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const FundsPage(apiBaseUrl: 'http://172.16.45.245:5000'),
              ));
            },
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'assistantFab',
            tooltip: 'Assistant',
            backgroundColor: const Color(0xFF42A5F5),
            child: const Icon(Icons.smart_toy, color: Colors.white),
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const ChatBotPage(apiBaseUrl: 'http://172.16.45.245:5000'),
              ));
            },
          ),
        ],
      ),
    );
  }
}

class PlaceholderScreen extends StatelessWidget {
  final String label;
  final IconData icon;
  const PlaceholderScreen({super.key, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: const Color(0xFF42A5F5)),
            const SizedBox(height: 16),
            Text(
              label,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  int _selectedIndex = 1;

  final _advancedDrawerController = AdvancedDrawerController();

  late final List<Widget> _pages = [
    const CommunitiesPage(apiBaseUrl: 'http://172.16.45.245:5000'),
    const HomeScreen(),
    const MeetupPage(),
  ];

  @override
  void initState() {
    super.initState();
    // Keep system overlays visible so bottom nav and drawer affordances are obvious
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdvancedDrawer(
      drawer: mydrawer(context),
      backdrop: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.blueGrey.shade700, Colors.blueGrey.withOpacity(0.2)],
          ),
        ),
      ),
      controller: _advancedDrawerController,
      animationCurve: Curves.easeInOut,
      animationDuration: const Duration(milliseconds: 300),
      animateChildDecoration: true,
      rtlOpening: false,
      childDecoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      disabledGestures: false,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0.5,
          title: const Text(
            'A4P',
            style: TextStyle(color: Colors.black87),
          ),
          centerTitle: true,
          leadingWidth: 56,
          leading: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blueGrey.withOpacity(0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              onPressed: () => _advancedDrawerController.showDrawer(),
              icon: ValueListenableBuilder<AdvancedDrawerValue>(
                valueListenable: _advancedDrawerController,
                builder: (_, value, __) {
                  return AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Icon(
                      value.visible ? Icons.clear : Icons.menu,
                      key: ValueKey<bool>(value.visible),
                      color: Colors.black87,
                    ),
                  );
                },
              ),
              tooltip: 'Menu',
            ),
          ),
        ),
        // Do not extend behind AppBar to keep controls readable
        extendBodyBehindAppBar: false,
        body: IndexedStack(
          index: _selectedIndex,
          children: _pages,
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 12)],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10),
              child: GNav(
                selectedIndex: _selectedIndex,
                onTabChange: (index) => setState(() => _selectedIndex = index),
                rippleColor: Colors.blueGrey.withOpacity(0.15),
                hoverColor: Colors.blueGrey.withOpacity(0.10),
                haptic: true,
                tabBorderRadius: 30,
                tabActiveBorder: Border.all(color: Colors.transparent),
                tabBorder: Border.all(color: Colors.grey.shade300, width: 1),
                tabShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
                curve: Curves.easeInOut,
                duration: const Duration(milliseconds: 300),
                gap: 10,
                color: Colors.grey[700],
                activeColor: Colors.white,
                iconSize: 20,
                tabBackgroundColor: const Color(0xFF42A5F5),
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                tabs: const [
                  GButton(icon: FontAwesomeIcons.peopleGroup, text: 'Community'),
                  GButton(icon: FontAwesomeIcons.house, text: 'Home'),
                  GButton(icon: FontAwesomeIcons.meetup, text: 'Meet'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}