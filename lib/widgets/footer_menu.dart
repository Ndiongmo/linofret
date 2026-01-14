import 'package:flutter/material.dart';

class FooterMenu extends StatefulWidget {
  final int currentIndex;
  const FooterMenu({super.key, required this.currentIndex});

  @override
  State<FooterMenu> createState() => _FooterMenuState();
}

// Helper class to map menu items to their corresponding routes
class _BottomItem {
  final String title;
  final String route;
  final IconData icon;
  final IconData selectedIcon;

  _BottomItem({
    required this.title,
    required this.route,
    required this.icon,
    required this.selectedIcon,
  });
}

class _FooterMenuState extends State<FooterMenu> {
  // 1. Define all menu items and their associated routes
  final List<_BottomItem> bottomItems = [
    _BottomItem(
      title: 'Home',
      route: '/home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
    ),
    _BottomItem(
      title: 'Envoi Colis',
      route: '/prise_en_charges',
      icon: Icons.inventory_2_outlined,
      selectedIcon: Icons.inventory_2,
    ),
    _BottomItem(
      title: 'Suivi Colis',
      route: '/colis', // Assuming you have a '/suivi' route for this function
      icon: Icons.local_shipping_outlined,
      selectedIcon: Icons.local_shipping,
    ),
  ];

  // 2. Determine the current index based on the route PREFIX
  /*int _getCurrentIndex(BuildContext context) {
    // Get the name of the current route (e.g., '/destinataires/add')
    final currentRoute = ModalRoute.of(context)?.settings.name;

    if (currentRoute == null) {
      return 0; // Fallback
    }

    // Iterate through the menu items in reverse to prioritize longer matches (though usually unnecessary here)
    for (int i = 0; i < bottomItems.length; i++) {
      final itemRoute = bottomItems[i].route;

      // 💡 CRITICAL: Check if the current route starts with the menu item's route.
      // This makes '/destinataires/add' match the '/destinataires' route.
      if (currentRoute.startsWith(itemRoute)) {
        // Add a check to prevent partial matching (e.g., /collides matching /colis)
        // It must either be an exact match, or the next character must be a slash '/'.
        if (currentRoute == itemRoute ||
            (currentRoute.length > itemRoute.length &&
                currentRoute[itemRoute.length] == '/')) {
          return i;
        }
      }
    }

    return 0; // Default to the first item (Home) if no match is found
  }*/

  // 3. Handle navigation when a tab is selected
  void _onDestinationSelected(int index) {
    final selectedRoute = bottomItems[index].route;

    // Navigate to the selected route defined in main.dart
    // pushNamed is used here to potentially allow the user to navigate back,
    // though often a replacement push (pushReplacementNamed) is preferred for tabs
    // to prevent the back button from cycling through tabs.
    Navigator.pushNamed(context, selectedRoute);
  }

  @override
  Widget build(BuildContext context) {
    // Get the index every time the widget is built (i.e., when the route changes)
    //final currentIndex = (this.currentIndex) ? _getCurrentIndex(context) : 0;

    return NavigationBar(
      backgroundColor: Colors.white,
      indicatorColor: Colors.blue.shade100,
      elevation: 8,
      height: 65,
      selectedIndex:
          widget.currentIndex, // Use the index provided by the parent
      onDestinationSelected: _onDestinationSelected, // Handles navigation
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,

      // Map the defined items to NavigationDestinations
      destinations: bottomItems.map((item) {
        // Check if the current item's route matches the active route to apply the color
        final isSelected = item.route == ModalRoute.of(context)?.settings.name;

        return NavigationDestination(
          icon: Icon(item.icon, color: isSelected ? Colors.blue : Colors.grey),
          selectedIcon: Icon(item.selectedIcon, color: Colors.blue),
          label: item.title,
        );
      }).toList(),
    );
  }
}
