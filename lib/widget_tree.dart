import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:justvote/pages/home_screen.dart';
import 'package:justvote/pages/profile_screen.dart';
import 'package:justvote/data/notifiers.dart';
import 'package:justvote/pages/result_screen.dart';
import 'package:justvote/pages/vote_screen.dart';
import 'package:justvote/widgets/navbar_widget.dart';

List<Widget> pages = [
  const HomeScreen(),
  const VoteScreen(),
  const ResultScreen(),
];

class WidgetTree extends StatefulWidget {
  const WidgetTree({super.key});

  @override
  State<WidgetTree> createState() => _WidgetTreeState();
}

class _WidgetTreeState extends State<WidgetTree> {
  final ScrollController _scrollController = ScrollController();
  bool _isNavVisible = true;

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(() {
      if (_scrollController.position.userScrollDirection ==
          ScrollDirection.reverse) {
        if (_isNavVisible) setState(() => _isNavVisible = false);
      } else if (_scrollController.position.userScrollDirection ==
          ScrollDirection.forward) {
        if (!_isNavVisible) setState(() => _isNavVisible = true);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        title: const Text(
          'Just Vote',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              Icons.person,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : Colors.black,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),

      // attach scroll controller to body
      body: ValueListenableBuilder(
        valueListenable: selectedPageNotifier,
        builder: (context, selectedPage, child) {
          return NotificationListener<UserScrollNotification>(
            onNotification: (notification) {
              if (notification.direction == ScrollDirection.reverse &&
                  _isNavVisible) {
                setState(() => _isNavVisible = false);
              } else if (notification.direction == ScrollDirection.forward &&
                  !_isNavVisible) {
                setState(() => _isNavVisible = true);
              }
              return false;
            },
            child: pages.elementAt(selectedPage),
          );
        },
      ),

      // hide bottom nav on scroll
      bottomNavigationBar: AnimatedSlide(
        duration: const Duration(milliseconds: 250),
        offset: _isNavVisible ? Offset.zero : const Offset(0, 1.5),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 250),
          opacity: _isNavVisible ? 1 : 0,
          child: const NavbarWidget(),
        ),
      ),
    );
  }
}
