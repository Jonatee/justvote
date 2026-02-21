import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:justvote/data/storage.dart';
import 'package:justvote/pages/election_result_screen.dart';
import 'package:justvote/pages/private_vote_code.dart';
import 'package:justvote/pages/vote_selection_screen.dart';
// TODO: Import your candidate selection screen
// import 'package:justvote/pages/candidate_selection_screen.dart';

class Election {
  final String id;
  final String title;
  final String description;
  final DateTime expiresAt;
  final String imageUrl;

  Election({
    required this.id,
    required this.title,
    required this.description,
    required this.expiresAt,
    required this.imageUrl,
  });

  factory Election.fromJson(Map<String, dynamic> json) {
    return Election(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      expiresAt: DateTime.parse(json['expiresAt']),
      imageUrl: json['imageUrl'] ?? "",
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Election>> electionsFuture;
  late Future<String?> nameFuture;
  String selectedTab = 'Ongoing';

  @override
  void initState() {
    super.initState();
    electionsFuture = fetchElections();
    nameFuture = TokenService.getName();
  }
  Future<List<Election>> fetchElections() async {
    const String apiUrl =
        "https://miguel-unparted-darren.ngrok-free.dev/api/voting/public";
    final uri = Uri.parse(apiUrl);

    final response = await http.get(
      uri,
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = json.decode(response.body);
      final List<dynamic> data = jsonResponse['data'];
      return data.map((json) => Election.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load elections');
    }
  }

  String _formatTimeLeft(DateTime expiresAt) {
    final now = DateTime.now();
    final difference = expiresAt.difference(now);

    if (difference.isNegative) return 'Expired';

    final days = difference.inDays;
    final hours = difference.inHours % 24;

    if (days > 0) {
      return 'Ends in ${days}d ${hours}h';
    } else if (hours > 0) {
      return 'Ends in ${hours}h';
    } else {
      return 'Ends soon';
    }
  }

  void _navigateToVoting(Election election) {
    // Navigate to CandidateSelectionScreen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CandidateSelectionScreen(
          electionId: election.id,
          electionTitle: election.title,
        ),
      ),
    ).then((voted) {
      // Refresh elections list if vote was cast successfully
      if (voted == true) {
        setState(() {
          electionsFuture = fetchElections();
        });
      }
    });
  }

  void _navigateToResult(Election election) {
    // Navigate to CandidateSelectionScreen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ElectionResultsScreen(electionId: election.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    

    return Scaffold(
      backgroundColor: colors.surface,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Greeting Section
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
              child: FutureBuilder<String?>(
                future: nameFuture,
                builder: (context, snapshot) {
                  final name = snapshot.data ?? "User";
                  return Text(
                    'Hello, $name!',
                    style: theme.textTheme.headlineMedium!.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.onSurface,
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Text(
                'Here are the elections you can participate in.',
                style: theme.textTheme.bodyLarge!.copyWith(
                  color: colors.onSurface.withOpacity(0.7),
                ),
              ),
            ),

            // Private Vote Code Button
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: ElevatedButton(
                onPressed: () {
                  // Navigate to Private Vote Code Screen
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const JoinPrivateVoteScreen(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 4,
                  shadowColor: colors.primary.withOpacity(0.3),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.vpn_key, size: 20, color: colors.onPrimary),
                    const SizedBox(width: 8),
                    Text(
                      'Enter a Private Vote Code',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: colors.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Tab Selector
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _TabButton(
                        label: 'Ongoing',
                        isSelected: selectedTab == 'Ongoing',
                        onTap: () => setState(() => selectedTab = 'Ongoing'),
                      ),
                    ),
                    Expanded(
                      child: _TabButton(
                        label: 'Upcoming',
                        isSelected: selectedTab == 'Upcoming',
                        onTap: () => setState(() => selectedTab = 'Upcoming'),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Election Cards - FutureBuilder
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: FutureBuilder<List<Election>>(
                future: electionsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32.0),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 48,
                              color: colors.error,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Failed to load elections',
                              style: TextStyle(color: colors.error),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final elections = snapshot.data ?? [];

                  if (elections.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Text(
                          'No elections available',
                          style: TextStyle(
                            color: colors.onSurface.withOpacity(0.6),
                          ),
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: elections
                        .map(
                          (election) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _ElectionCard(
                              election: election,
                              timeLeft: _formatTimeLeft(election.expiresAt),
                              onVotePressed: () => _navigateToVoting(election),
                              onResultPressed: () =>
                                  _navigateToResult(election),
                            ),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
            ),

            // Recent Results Section
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
              child: Text(
                'Recent Results',
                style: theme.textTheme.headlineSmall!.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),
            ),

            // Results Cards
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
              child: Column(
                children: [
                  _ResultCard(
                    title: 'Campus Green Initiative',
                    concluded: 'Concluded: 2 days ago',
                  ),
                  const SizedBox(height: 12),
                  _ResultCard(
                    title: 'Library Hour Extension',
                    concluded: 'Concluded: 1 week ago',
                  ),
                  const SizedBox(height: 12),
                  _ResultCard(
                    title: 'Student Union Board',
                    concluded: 'Concluded: 2 weeks ago',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? colors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: isSelected
                ? colors.primary
                : colors.onSurface.withOpacity(0.6),
          ),
        ),
      ),
    );
  }
}

class _ElectionCard extends StatelessWidget {
  final Election election;
  final String timeLeft;
  final VoidCallback onVotePressed;
  final VoidCallback onResultPressed;

  const _ElectionCard({
    required this.election,
    required this.timeLeft,
    required this.onVotePressed,
    required this.onResultPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(12),
        boxShadow: theme.brightness == Brightness.light
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            election.title,
            style: theme.textTheme.titleLarge!.copyWith(
              fontWeight: FontWeight.bold,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            election.description,
            style: theme.textTheme.bodyMedium!.copyWith(
              color: colors.onSurface.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.timer, size: 16, color: colors.secondary),
              const SizedBox(width: 6),
              Text(
                timeLeft,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: colors.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onVotePressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 4,
                shadowColor: colors.primary.withOpacity(0.3),
              ),
              child: Text(
                'Vote Now',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: colors.onPrimary,
                ),
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onResultPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 4,
                shadowColor: colors.primary.withOpacity(0.3),
              ),
              child: Text(
                'Check Results',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: colors.onPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final String title;
  final String concluded;

  const _ResultCard({required this.title, required this.concluded});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(12),
        boxShadow: theme.brightness == Brightness.light
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : [],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium!.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  concluded,
                  style: theme.textTheme.bodyMedium!.copyWith(
                    color: colors.onSurface.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF28A745),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 4,
              shadowColor: const Color(0xFF28A745).withOpacity(0.3),
            ),
            child: const Text(
              'View Results',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

// // TODO: Add this placeholder or import the actual screen
// class CandidateSelectionScreen extends StatelessWidget {
//   final String electionId;
//   final String electionTitle;

//   const CandidateSelectionScreen({
//     super.key,
//     required this.electionId,
//     required this.electionTitle,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text(electionTitle)),
//       body: Center(child: Text('Election ID: $electionId')),
//     );
//   }
// }
