import 'package:flutter/material.dart';
import 'package:justvote/data/storage.dart';
import 'package:justvote/pages/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

Future<void> logout(BuildContext context) async {
  await TokenService.deleteToken(); // Remove token from storage

  // Navigate back to login screen
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => const LoginScreen()),
    (route) => false,
  );
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : Colors.black,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          "Profile",
          style: theme.textTheme.titleLarge!.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF101622)
          : const Color(0xFFF6F6F8),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // ─────────────────────────── Profile Header
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          // Profile Image
                          Container(
                            height: 85,
                            width: 85,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              image: const DecorationImage(
                                image: NetworkImage(
                                  "https://lh3.googleusercontent.com/aida-public/AB6AXuD1PEkw0P6U9gqIWWPnb7SO_O4a5OOzceo3cwZMHKnboonOqZPqHC_KfAtppG6JeQyrSUnalM02gBQvGqI2cFM0ckEiMqUTuUAbDzbY_f9o1GKq-WwHGbpWf54n0pPyr-osvdj9gBZIqXkmctd7gVSKnLvk7owMeuTFXsvYCdTkbxD3OVxSNIwPVUnv4rqJgH3tvFzq2-1nIEuTAnRj-Hoj4pAWgln1CG8aml-_J0ZHm8xZSRYkSODUKoLsHO6CJCCxUsVMjnMiNg",
                                ),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),

                          const SizedBox(width: 16),

                          // Profile Name & Email
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Alex Thompson",
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color:
                                      Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? Colors.white
                                      : Colors.black,
                                ),
                              ),
                              Text(
                                "alex.t@email.com",
                                style: TextStyle(
                                  fontSize: 15,
                                  color:
                                      Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? Colors.grey.shade400
                                      : Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // ─────────────────────────── Section: Account
                    _sectionTitle("Account"),
                    _settingsCard([
                      _item(icon: Icons.person, title: "Edit Profile"),
                      _divider(),
                      _item(icon: Icons.lock, title: "Change Password"),
                      _divider(),
                      _item(icon: Icons.history, title: "Voting History"),
                    ]),

                    // ─────────────────────────── Section: Settings
                    _sectionTitle("Settings"),
                    _settingsCard([
                      _itemToggle(
                        icon: Icons.notifications,
                        title: "Push Notifications",
                        value: true,
                        onChanged: (v) {},
                      ),
                      _divider(),
                      _item(icon: Icons.privacy_tip, title: "Privacy Settings"),
                    ]),

                    const SizedBox(height: 24),

                    // ─────────────────────────── Logout Button
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => logout(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.withOpacity(
                              0.15,
                            ), // bg-red-100/50
                            foregroundColor: Colors.red.shade600,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            "Log Out",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────── BUILDERS
  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.grey,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _settingsCard(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(children: children),
    );
  }

  Widget _item({required IconData icon, required String title}) {
    return InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: Colors.blue, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _itemToggle({
    required IconData icon,
    required String title,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue, size: 28),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
          Switch(value: value, onChanged: onChanged, activeThumbColor: Colors.blue),
        ],
      ),
    );
  }

  Widget _divider() {
    return Divider(color: Colors.grey.shade200, height: 1, thickness: 1);
  }
}
