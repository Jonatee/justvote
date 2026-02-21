import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:justvote/data/storage.dart';

class VoteOption {
  final String id;
  final String name;
  final String? description;
  final String? imageUrl;

  VoteOption({
    required this.id,
    required this.name,
    this.description,
    this.imageUrl,
  });

  factory VoteOption.fromJson(Map<String, dynamic> json) {
    return VoteOption(
      id: json['id']?.toString() ?? '',
      name: json['text']?.toString() ?? '', // Backend uses 'text' field
      description: null, // VoteOption entity doesn't have description field
      imageUrl: null, // VoteOption entity doesn't have imageUrl field
    );
  }
}

class VoteSession {
  final String id;
  final String title;
  final String description;
  final String type;
  final String status;
  final DateTime? expiresAt;
  final List<VoteOption> options;

  VoteSession({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.status,
    this.expiresAt,
    required this.options,
  });

  factory VoteSession.fromJson(Map<String, dynamic> json) {
    return VoteSession(
      id: json['id'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      type: json['type']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'])
          : null,
      options:
          (json['options'] as List<dynamic>?)
              ?.map((option) => VoteOption.fromJson(option))
              .toList() ??
          [],
    );
  }
}

class CandidateSelectionScreen extends StatefulWidget {
  final String electionId;
  final String electionTitle;

  const CandidateSelectionScreen({
    super.key,
    required this.electionId,
    required this.electionTitle,
  });

  @override
  State<CandidateSelectionScreen> createState() =>
      _CandidateSelectionScreenState();
}

class _CandidateSelectionScreenState extends State<CandidateSelectionScreen> {
  late Future<VoteSession> sessionFuture;
  String? selectedOptionId;
  String searchQuery = '';
  VoteSession? voteSession;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    sessionFuture = fetchSession();
  }

  Future<VoteSession> fetchSession() async {
    const String apiUrl = "https://miguel-unparted-darren.ngrok-free.dev/api/voting";
    final uri = Uri.parse('$apiUrl/${widget.electionId}');

    try {
      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          // TODO: Add authorization token if needed
          // 'Authorization': 'Bearer ${your_token}',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);

        if (jsonResponse['success'] == true) {
          voteSession = VoteSession.fromJson(jsonResponse['data']);
          return voteSession!;
        } else {
          throw Exception(jsonResponse['message'] ?? 'Failed to load session');
        }
      } else {
        throw Exception('Failed to load vote session');
      }
    } catch (e) {
      throw Exception('Error fetching session: $e');
    }
  }

  Future<void> castVote() async {
    if (selectedOptionId == null || isSubmitting) return;

    setState(() {
      isSubmitting = true;
    });

    final String? yourToken = await TokenService.getToken();
    const String apiUrl = "https://miguel-unparted-darren.ngrok-free.dev/api/voting";
    final uri = Uri.parse('$apiUrl/${widget.electionId}/vote');

    print(
      'Casting vote - Session ID: ${widget.electionId}, Option ID: $selectedOptionId',
    );

    try {
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $yourToken',
        },
        body: json.encode({
          'voteOptionId':
              selectedOptionId, // Try 'voteOptionId' instead of 'optionId'
        }),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (mounted) {
        if (response.statusCode == 200 || response.statusCode == 201) {
          final Map<String, dynamic> jsonResponse = json.decode(response.body);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                jsonResponse['message'] ?? 'Vote cast successfully!',
              ),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );

          // Navigate back with success flag
          Navigator.pop(context, true);
        } else {
          final Map<String, dynamic> errorResponse = json.decode(response.body);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorResponse['message'] ?? 'Failed to cast vote'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  List<VoteOption> getFilteredOptions() {
    if (voteSession == null) return [];

    if (searchQuery.isEmpty) {
      return voteSession!.options;
    }

    return voteSession!.options
        .where(
          (option) =>
              option.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
              (option.description?.toLowerCase().contains(
                    searchQuery.toLowerCase(),
                  ) ??
                  false),
        )
        .toList();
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
          widget.electionTitle,
          style: theme.textTheme.titleLarge!.copyWith(
            fontWeight: FontWeight.bold,
            color: colors.onSurface,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.help_outline, color: colors.onSurface),
            onPressed: () {
              // TODO: Show help dialog
              if (voteSession != null) {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('About this vote'),
                    content: Text(voteSession!.description),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<VoteSession>(
              future: sessionFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 48,
                          color: colors.error,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Failed to load vote session',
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
                              sessionFuture = fetchSession();
                            });
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                if (voteSession == null || voteSession!.options.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 64,
                          color: colors.onSurface.withOpacity(0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No options available',
                          style: TextStyle(
                            color: colors.onSurface.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final filteredOptions = getFilteredOptions();

                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Instruction Text
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                        child: Text(
                          'Please select one option below.',
                          style: theme.textTheme.bodyLarge!.copyWith(
                            color: colors.onSurface.withOpacity(0.7),
                          ),
                        ),
                      ),

                      // Search Bar
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: TextField(
                          onChanged: (value) {
                            setState(() {
                              searchQuery = value;
                            });
                          },
                          style: TextStyle(color: colors.onSurface),
                          decoration: InputDecoration(
                            hintText: 'Search for an option',
                            hintStyle: TextStyle(
                              color: colors.onSurface.withOpacity(0.5),
                            ),
                            prefixIcon: Icon(
                              Icons.search,
                              color: colors.onSurface.withOpacity(0.6),
                            ),
                            filled: true,
                            fillColor: colors.surfaceContainerHighest.withOpacity(0.5),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),

                      // Options List
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                        child: filteredOptions.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(32.0),
                                  child: Text(
                                    'No options found',
                                    style: TextStyle(
                                      color: colors.onSurface.withOpacity(
                                        0.6,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            : Column(
                                children: filteredOptions
                                    .map(
                                      (option) => _OptionCard(
                                        option: option,
                                        isSelected:
                                            selectedOptionId == option.id,
                                        onTap: () {
                                          setState(() {
                                            selectedOptionId = option.id;
                                          });
                                        },
                                      ),
                                    )
                                    .toList(),
                              ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(
            top: BorderSide(color: colors.outlineVariant, width: 1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: ElevatedButton(
            onPressed: selectedOptionId != null && !isSubmitting
                ? castVote
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              disabledBackgroundColor: colors.surfaceContainerHighest,
              disabledForegroundColor: colors.onSurfaceVariant.withOpacity(0.5),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: isSubmitting
                ? SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        colors.onPrimary,
                      ),
                    ),
                  )
                : Text(
                    'Review My Choice',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: selectedOptionId != null
                          ? colors.onPrimary
                          : colors.onSurfaceVariant.withOpacity(0.5),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  final VoteOption option;
  final bool isSelected;
  final VoidCallback onTap;

  const _OptionCard({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? colors.primary.withOpacity(0.05) : colors.surface,
          border: Border.all(
            color: isSelected ? colors.primary : colors.outlineVariant,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: theme.brightness == Brightness.light
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            // Option Image (if available)
            if (option.imageUrl != null && option.imageUrl!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: CircleAvatar(
                  radius: 28,
                  backgroundImage: NetworkImage(option.imageUrl!),
                  backgroundColor: colors.surfaceContainerHighest,
                  onBackgroundImageError: (_, __) {},
                  child: const SizedBox.shrink(),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: CircleAvatar(
                  radius: 28,
                  backgroundColor: colors.surfaceContainerHighest,
                  child: Icon(
                    Icons.how_to_vote,
                    size: 32,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),

            // Option Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.name,
                    style: theme.textTheme.titleMedium!.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (option.description != null &&
                      option.description!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      option.description!,
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: colors.onSurface.withOpacity(0.7),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(width: 12),

            // Radio Button
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? colors.primary : colors.outline,
                  width: 2,
                ),
                color: isSelected ? colors.primary : Colors.transparent,
              ),
              child: isSelected
                  ? Icon(Icons.check, size: 16, color: colors.onPrimary)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
