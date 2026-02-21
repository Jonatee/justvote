import 'package:flutter/material.dart';
import 'package:justvote/data/notifiers.dart';

class NavbarWidget extends StatelessWidget {
  const NavbarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: selectedPageNotifier,
      builder: (context, selectedPage, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
          margin: const EdgeInsets.only(bottom: 12, left: 10, right: 10),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.black87
                : Colors.white,
            border: Border.all(
              color: Colors.white30, // border color
              width: 2, // border thickness
            ),
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.07),
                blurRadius: 10,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _navItem(
                icon: Icons.home,
                index: 0,
                selected: selectedPage == 0,
                onTap: () => selectedPageNotifier.value = 0,
              ),
              _navItem(
                icon: Icons.how_to_vote,
                index: 1,
                selected: selectedPage == 1,
                onTap: () => selectedPageNotifier.value = 1,
              ),
              _navItem(
                icon: Icons.checklist,
                index: 2,
                selected: selectedPage == 2,
                onTap: () => selectedPageNotifier.value = 2,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _navItem({
    required IconData icon,
    required int index,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(
          icon,
          size: 28,
          color: selected ? Colors.black : Colors.grey,
        ),
      ),
    );
  }
}
