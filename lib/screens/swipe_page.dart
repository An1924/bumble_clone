// lib/screens/swipe_page.dart
import 'package:flutter/material.dart';
import '../models/profile.dart';
import '../services/firestore_service.dart';
import 'widgets/bottom_nav.dart';
import 'popup.dart';
import 'hide_report_popup.dart';

class SwipePage extends StatefulWidget {
  const SwipePage({super.key});

  @override
  State<SwipePage> createState() => _SwipePageState();
}

class _SwipePageState extends State<SwipePage> with SingleTickerProviderStateMixin {
  final FirestoreService _service = FirestoreService();

  List<Profile> profiles = [];
  bool loading = true;
  int currentIndex = 0;

  bool isAnimating = false;
  double profileOffsetY = 0; // Hide/Show animation

  late AnimationController _controller;
  late Animation<Offset> _swipeAnimation;
  bool swipingLeft = false;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _swipeAnimation = Tween<Offset>(begin: Offset.zero, end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _controller.reset();
        _nextProfile();
        isAnimating = false;
      }
    });

    _loadProfiles();
  }

  void _loadProfiles() async {
    profiles = await _service.getProfiles();
    setState(() => loading = false);
  }

  void _nextProfile({bool resetScroll = true}) {
    if (currentIndex < profiles.length - 1) {
      setState(() => currentIndex++);
      if (resetScroll) {
        _scrollController.jumpTo(0);
      }
    }
  }

  void _swipeProfile({required bool left}) {
    if (isAnimating || currentIndex >= profiles.length) return;
    isAnimating = true;
    swipingLeft = left;

    _swipeAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: Offset(left ? -3 : 3, 0),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();
  }

  void _hideProfile() {
    if (isAnimating) return;
    isAnimating = true;
    setState(() => profileOffsetY = -1);
    Future.delayed(const Duration(milliseconds: 400), () {
      setState(() {
        profileOffsetY = 0;
        _nextProfile();
        isAnimating = false;
      });
    });
  }

  void _reportProfile(String reason) {
    _hideProfile();
    _showThankYouPopup(reason);
  }

  void _showThankYouPopup(String reason) {
    final overlay = Overlay.of(context);
    if (overlay == null) return;

    final entry = OverlayEntry(
      builder: (_) => Positioned(
        top: 50,
        left: MediaQuery.of(context).size.width * 0.05,
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color.fromARGB(221, 103, 103, 103),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Report sent",
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(
                  "Thank you! We will review the profile. Reason: $reason",
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    overlay.insert(entry);
    Future.delayed(const Duration(seconds: 3), () {
      entry.remove();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (profiles.isEmpty) return const Scaffold(body: Center(child: Text("No profiles found.")));

    final profile = profiles[currentIndex];

    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                children: [
                  AnimatedSlide(
                    offset: Offset(0, profileOffsetY),
                    duration: const Duration(milliseconds: 400),
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: _swipeAnimation.value * MediaQuery.of(context).size.width / 4,
                          child: child,
                        );
                      },
                      child: _buildMainPhoto(profile),
                    ),
                  ),
                  const SizedBox(height: 65),
                  _buildSectionTitle("My bio"),
                  _buildText(profile.bio),
                  const SizedBox(height: 20),
                  _buildComplimentButton(),
                  const SizedBox(height: 25),
                  _buildTagSection("About me", profile.aboutMe),
                  const SizedBox(height: 25),
                  _buildLookingFor(),
                  const SizedBox(height: 25),
                  _buildTagSection("My interests", profile.interests),
                  const SizedBox(height: 25),
                  if (profile.photos.length > 1) _buildMiddlePhoto(profile.photos[1]),
                  const SizedBox(height: 25),
                  _buildTagSection("My communities", profile.communities),
                  const SizedBox(height: 25),
                  if (profile.photos.length > 2) _buildMiddlePhoto(profile.photos[2]),
                  const SizedBox(height: 25),
                  _buildTagSection("Personal values", profile.values),
                  const SizedBox(height: 25),
                  if (profile.photos.length > 3) _buildMiddlePhoto(profile.photos[3]),
                  const SizedBox(height: 40),
                  _buildBottomActions(profile),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
          const BottomNav(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            SizedBox(width: 28),
            Text(
              "Twinkle",
              style: TextStyle(fontSize: 30, color: Colors.blue, fontWeight: FontWeight.bold),
            ),
            Icon(Icons.tune, color: Colors.white, size: 28),
          ],
        ),
      ),
    );
  }

  Widget _buildMainPhoto(Profile profile) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 420,
          margin: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            image: DecorationImage(
              image: NetworkImage(
                profile.photos.isNotEmpty ? profile.photos[0] : profile.avatarUrl,
              ),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
              ),
            ),
          ),
        ),
        Positioned(left: 40, bottom: 40, child: _buildPhotoInfo(profile)),
        _buildSwipeButtons(),
      ],
    );
  }

  Widget _buildPhotoInfo(Profile profile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (profile.isNew)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.blue.shade400,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Text(
              "New here",
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        if (profile.isNew) const SizedBox(height: 7),
        Text(
          "${profile.name}, ${profile.age}",
          style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(Icons.location_on, color: Colors.white, size: 14),
            const SizedBox(width: 5),
            Text(
              profile.location.isNotEmpty ? profile.location : "Unknown",
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          "📍${profile.distance.toStringAsFixed(0)} km away",
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildSwipeButtons() {
    return Positioned(
      bottom: -40,
      left: 0,
      right: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _actionBtn(
            icon: Icons.close,
            size: 50,
            bgColor: Colors.white,
            iconColor: Colors.pinkAccent.shade200,
            onTap: () => _swipeProfile(left: true),
          ),
          const SizedBox(width: 25),
          _actionBtn(
            icon: Icons.star,
            size: 70,
            gradient: const LinearGradient(colors: [Color(0xFFFF4081), Color(0xFFFF80AB)]),
            iconColor: Colors.white,
            onTap: () {},
          ),
          const SizedBox(width: 25),
          _actionBtn(
            icon: Icons.favorite,
            size: 50,
            bgColor: Colors.white,
            iconColor: Colors.pinkAccent,
            onTap: () => _swipeProfile(left: false),
          ),
        ],
      ),
    );
  }

  Widget _actionBtn({
    required IconData icon,
    required VoidCallback onTap,
    double size = 60,
    Gradient? gradient,
    Color? bgColor,
    Color iconColor = Colors.white,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: gradient,
          color: gradient == null ? bgColor : null,
        ),
        child: Center(
          child: Icon(icon,
              size: icon == Icons.star ? size * 0.5 : size * 0.45,
              color: iconColor),
        ),
      ),
    );
  }

  Widget _buildMiddlePhoto(String img) {
    return Container(
      height: 360,
      margin: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        image: DecorationImage(image: NetworkImage(img), fit: BoxFit.cover),
      ),
    );
  }

  Widget _buildSectionTitle(String t) => Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: Text(t,
            style: const TextStyle(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
      );

  Widget _buildText(String t) => Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: Text(
          t,
          style: const TextStyle(color: Colors.white70, fontSize: 15),
        ),
      );

  Widget _tag(String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        margin: const EdgeInsets.only(right: 8, bottom: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF1F1F1F),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white12),
        ),
        child: Text(t, style: const TextStyle(color: Colors.white, fontSize: 13)),
      );

  Widget _buildTagSection(String title, List<String> tags) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(title),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Wrap(children: tags.map(_tag).toList()),
          )
        ],
      );

  Widget _buildLookingFor() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle("I'm looking for"),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: _tag("A long-term relationship"),
          )
        ],
      );

  Widget _buildComplimentButton() => Container(
        height: 45,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        alignment: Alignment.centerLeft,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          ),
          onPressed: () {},
          child: const Text("Send a compliment", style: TextStyle(color: Colors.white)),
        ),
      );

  Widget _buildBottomActions(Profile profile) => Column(
        children: [
          GestureDetector(
            onTap: () {
              HideAndReportPopup.showHidePopup(
                context,
                _hideProfile,
                () {
                  HideAndReportPopup.showReportPopup(context, _reportProfile);
                },
              );
            },
            child: Container(
              width: 260,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: Colors.grey.shade700,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Center(
                child: Text("Hide and Report", style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              SharePopup.showShareWithPopup(context, profile.avatarUrl);
            },
            child: Container(
              width: 260,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Center(
                child: Text("Recommend to a friend", style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
          ),
        ],
      );
}
