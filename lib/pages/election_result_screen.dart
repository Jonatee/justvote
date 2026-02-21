import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:justvote/data/storage.dart';

class VoteOptionResult {
  final String id;
  final String text;
  final int totalVotes;

  VoteOptionResult({
    required this.id,
    required this.text,
    required this.totalVotes,
  });

  factory VoteOptionResult.fromJson(Map<String, dynamic> json) {
    return VoteOptionResult(
      id: json['id']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
      totalVotes: json['totalVotes'] ?? 0,
    );
  }
}

class VoteSessionResult {
  final String id;
  final String title;
  final String description;
  final String type;
  final String status;
  final DateTime? expiresAt;
  final DateTime? closedAt;
  final List<VoteOptionResult> options;
  final int totalVotes;

  VoteSessionResult({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.status,
    this.expiresAt,
    this.closedAt,
    required this.options,
    required this.totalVotes,
  });

  factory VoteSessionResult.fromJson(Map<String, dynamic> json) {
    final options =
        (json['options'] as List<dynamic>?)
            ?.map((option) => VoteOptionResult.fromJson(option))
            .toList() ??
        [];

    final totalVotes = options.fold<int>(
      0,
      (sum, option) => sum + option.totalVotes,
    );

    return VoteSessionResult(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'])
          : null,
      closedAt: json['closedAt'] != null
          ? DateTime.parse(json['closedAt'])
          : null,
      options: options,
      totalVotes: totalVotes,
    );
  }

  List<VoteOptionResult> get sortedOptions {
    final sorted = List<VoteOptionResult>.from(options);
    sorted.sort((a, b) => b.totalVotes.compareTo(a.totalVotes));
    return sorted;
  }

  VoteOptionResult? get winner {
    if (options.isEmpty) return null;
    return sortedOptions.first;
  }

  double getPercentage(int votes) {
    if (totalVotes == 0) return 0;
    return (votes / totalVotes) * 100;
  }
}

class ElectionResultsScreen extends StatefulWidget {
  final String electionId;

  const ElectionResultsScreen({super.key, required this.electionId});

  @override
  State<ElectionResultsScreen> createState() => _ElectionResultsScreenState();
}

class _ElectionResultsScreenState extends State<ElectionResultsScreen> {
  late Future<VoteSessionResult> resultsFuture;

  @override
  void initState() {
    super.initState();
    resultsFuture = fetchResults();
  }

  Future<VoteSessionResult> fetchResults() async {
   final String? yourToken = await TokenService.getToken();
    const String apiUrl = "https://miguel-unparted-darren.ngrok-free.dev/api/voting";
    final uri = Uri.parse('$apiUrl/${widget.electionId}');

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
          return VoteSessionResult.fromJson(jsonResponse['data']);
        } else {
          throw Exception(jsonResponse['message'] ?? 'Failed to load results');
        }
      } else {
        throw Exception('Failed to load election results');
      }
    } catch (e) {
      throw Exception('Error fetching results: $e');
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case '0':
      case 'active':
        return 'Status: Active';
      case '1':
      case 'closed':
        return 'Status: Closed';
      case '2':
      case 'pending':
        return 'Status: Pending';
      default:
        return 'Status: $status';
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case '0':
      case 'active':
        return Colors.green;
      case '1':
      case 'closed':
        return Colors.red;
      case '2':
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _getTypeText(String type) {
    switch (type.toLowerCase()) {
      case '1':
      case 'public':
        return 'Type: Public Vote';
      case '2':
      case 'private':
        return 'Type: Private Vote';
      default:
        return 'Type: $type';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        backgroundColor: colors.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: colors.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Election Results',
          style: theme.textTheme.titleLarge!.copyWith(
            fontWeight: FontWeight.bold,
            color: colors.onSurface,
          ),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<VoteSessionResult>(
        future: resultsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: colors.error),
                  const SizedBox(height: 16),
                  Text(
                    'Failed to load results',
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
                        resultsFuture = fetchResults();
                      });
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final results = snapshot.data!;
          final sortedOptions = results.sortedOptions;
          final winner = results.winner;

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Section
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        results.title,
                        style: theme.textTheme.headlineMedium!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        results.description,
                        style: theme.textTheme.bodyLarge!.copyWith(
                          color: colors.onSurface.withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Status Chips
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          _StatusChip(
                            label: _getStatusText(results.status),
                            color: _getStatusColor(results.status),
                          ),
                          _StatusChip(
                            label: _getTypeText(results.type),
                            color: colors.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Results Cards
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: sortedOptions.asMap().entries.map((entry) {
                      // final index = entry.key;
                      final option = entry.value;
                      final isWinner = winner != null && option.id == winner.id;
                      final percentage = results.getPercentage(
                        option.totalVotes,
                      );

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _ResultCard(
                          option: option,
                          percentage: percentage,
                          isWinner: isWinner,
                          totalVotes: results.totalVotes,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final VoteOptionResult option;
  final double percentage;
  final bool isWinner;
  final int totalVotes;

  const _ResultCard({
    required this.option,
    required this.percentage,
    required this.isWinner,
    required this.totalVotes,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isWinner
            ? colors.primary.withOpacity(0.1)
            : colors.surfaceContainerHighest.withOpacity(0.3),
        border: Border.all(
          color: isWinner ? colors.primary : colors.outlineVariant,
          width: isWinner ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Name and Percentage Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  if (isWinner) ...[
                    Icon(
                      Icons.workspace_premium,
                      color: Colors.amber,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    option.text,
                    style: theme.textTheme.titleMedium!.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.onSurface,
                    ),
                  ),
                ],
              ),
              Text(
                '${percentage.toStringAsFixed(0)}%',
                style: theme.textTheme.titleSmall!.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isWinner
                      ? colors.onSurface
                      : colors.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: totalVotes > 0 ? percentage / 100 : 0,
              backgroundColor: colors.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(
                isWinner ? colors.primary : colors.onSurfaceVariant,
              ),
              minHeight: 8,
            ),
          ),

          const SizedBox(height: 12),

          // Vote Count
          Text(
            '${option.totalVotes.toString()} vote${option.totalVotes != 1 ? 's' : ''}',
            style: theme.textTheme.bodyMedium!.copyWith(
              color: colors.onSurface.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
}
