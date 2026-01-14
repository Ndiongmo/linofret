import 'package:flutter/material.dart';

class TopMenu extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  const TopMenu({super.key, required this.title});

  void _navigateTo(BuildContext context, String route) {
    Navigator.pushNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 4,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.green.shade50,
      shadowColor: Colors.grey.withAlpha((0.2 * 255).round()),
      titleSpacing: 0,
      automaticallyImplyLeading: false,

      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const SizedBox(width: 12),
              Image.asset('assets/logo.png', height: 36),
              const SizedBox(width: 8),
              Text(
                "Linofret",
                style: TextStyle(
                  color: Colors.blue.shade700,
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                ),
              ),
              const SizedBox(width: 8),
              Text(title),
            ],
          ),

          // ⋮ Menu utilisateur à droite
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.black87),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            onSelected: (value) {
              // 💡 GESTION DIRECTE DE LA NAVIGATION VIA LES ROUTES
              // On utilise le contexte pour naviguer vers la route correspondant à la 'value'
              _navigateTo(context, '/$value');
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'profile',
                child: Row(
                  children: const [
                    Icon(Icons.person_outline, color: Colors.green),
                    SizedBox(width: 8),
                    Text("Profil"),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem<String>(
                value: 'destinataires',
                child: Row(
                  children: const [
                    Icon(Icons.people, color: Colors.blue),
                    SizedBox(width: 8),
                    Text("Destinataires"),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: const [
                    Icon(Icons.logout, color: Colors.redAccent),
                    SizedBox(width: 8),
                    Text("Déconnexion"),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
