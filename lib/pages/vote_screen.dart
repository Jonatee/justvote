import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:justvote/data/storage.dart';
import 'package:justvote/pages/create_poll.dart';
import 'package:justvote/pages/election_result_screen.dart';

class PersonalElection {
  final String id;
  final String title;
  final String description;
  final String status;
  final String type;
  final DateTime? expiresAt;
  final DateTime? closedAt;

  PersonalElection({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.type,
    this.expiresAt,
    this.closedAt,
  });

  factory PersonalElection.fromJson(Map<String, dynamic> json) {
    return PersonalElection(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'])
          : null,
      closedAt: json['closedAt'] != null
          ? DateTime.parse(json['closedAt'])
          : null,
    );
  }

  String get statusLabel {
    switch (status.toLowerCase()) {
      case '0':
      case 'active':
        return 'Active';
      case '1':
      case 'closed':
        return 'Completed';
      case '2':
      case 'pending':
        return 'Upcoming';
      default:
        return status;
    }
  }

  Color get statusColor {
    switch (status.toLowerCase()) {
      case '0':
      case 'active':
        return Colors.green;
      case '1':
      case 'closed':
        return Colors.grey;
      case '2':
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData get statusIcon {
    switch (status.toLowerCase()) {
      case '0':
      case 'active':
        return Icons.how_to_vote;
      case '1':
      case 'closed':
        return Icons.task_alt;
      case '2':
      case 'pending':
        return Icons.event;
      default:
        return Icons.how_to_vote;
    }
  }
}

class VoteScreen extends StatefulWidget {
  const VoteScreen({super.key});

  @override
  State<VoteScreen> createState() => _VoteScreenState();
}

class _VoteScreenState extends State<VoteScreen> {
  late Future<List<PersonalElection>> electionsFuture;

  @override
  void initState() {
    super.initState();
    electionsFuture = fetchPersonalElections();
  }

  Future<List<PersonalElection>> fetchPersonalElections() async {
    final String? yourToken = await TokenService.getToken();
    const String apiUrl =
        "https://miguel-unparted-darren.ngrok-free.dev/api/voting/personal";
    final uri = Uri.parse(apiUrl);

    try {
      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $yourToken',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);

        if (jsonResponse['success'] == true) {
          final List<dynamic> data = jsonResponse['data'];
          return data.map((json) => PersonalElection.fromJson(json)).toList();
        } else {
          throw Exception(
            jsonResponse['message'] ?? 'Failed to load elections',
          );
        }
      } else {
        throw Exception('Failed to load personal elections');
      }
    } catch (e) {
      throw Exception('Error fetching personal elections: $e');
    }
  }

  void _navigateToCreateElection() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CreateVoteSessionScreen()),
    );

    if (result == true) {
      // Refresh the list
      setState(() {
        electionsFuture = fetchPersonalElections();
      });
    }

    print('Navigate to Create Election');
  }

  void _navigateToResults(String electionId, String title) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ElectionResultsScreen(electionId: electionId),
      ),
    );

    print('Navigate to results for: $electionId');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        backgroundColor: colors.surface.withOpacity(0.8),
        elevation: 0,
        title: Text(
          'Vote',
          style: theme.textTheme.titleLarge!.copyWith(
            fontWeight: FontWeight.bold,
            color: colors.onSurface,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Create New Election Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _navigateToCreateElection,
                icon: const Icon(Icons.add, size: 20),
                label: const Text(
                  'Create New Election',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                  shadowColor: colors.primary.withOpacity(0.3),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // My Elections Section
            Text(
              'Elections Participated In',
              style: theme.textTheme.titleLarge!.copyWith(
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),

            const SizedBox(height: 16),

            // Elections List
            FutureBuilder<List<PersonalElection>>(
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
                          const SizedBox(height: 8),
                          Text(
                            snapshot.error.toString(),
                            style: theme.textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                electionsFuture = fetchPersonalElections();
                              });
                            },
                            child: const Text('Retry'),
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
                      child: Column(
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 64,
                            color: colors.onSurface.withOpacity(0.3),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No elections yet',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: colors.onSurface.withOpacity(0.6),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Create your first election to get started',
                            style: TextStyle(
                              color: colors.onSurface.withOpacity(0.5),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return Column(
                  children: elections
                      .map(
                        (election) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _ElectionCard(
                            election: election,
                            onTap: () =>
                                _navigateToResults(election.id, election.title),
                          ),
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ElectionCard extends StatelessWidget {
  final PersonalElection election;
  final VoidCallback onTap;

  const _ElectionCard({required this.election, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border.all(color: colors.outlineVariant),
          borderRadius: BorderRadius.circular(12),
          boxShadow: theme.brightness == Brightness.light
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: election.statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(
                election.statusIcon,
                size: 28,
                color: election.statusColor,
              ),
            ),

            const SizedBox(width: 16),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    election.title,
                    style: theme.textTheme.titleMedium!.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.onSurface,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: election.statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        election.statusLabel,
                        style: theme.textTheme.bodySmall!.copyWith(
                          color: election.statusColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            // Arrow
            Icon(Icons.chevron_right, color: colors.onSurface.withOpacity(0.4)),
          ],
        ),
      ),
    );
  }
}
