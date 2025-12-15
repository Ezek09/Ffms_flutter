import 'package:ffms_final1/screens/worker_view_reports_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/assignment_provider.dart';
import '../api_services/api_service.dart';
import 'worker_reports_screen.dart';
import 'transfer_screen.dart';
import 'request_pond_supply_screen.dart'; // ⭐ ADD THIS

class DashboardScreen extends StatefulWidget {
  final int workerId;
  final String token;

  const DashboardScreen({
    super.key,
    required this.workerId,
    required this.token,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late AssignmentProvider assignmentProvider;

  @override
  void initState() {
    super.initState();

    assignmentProvider = AssignmentProvider(
      apiService: Provider.of<ApiService>(context, listen: false),
      workerId: widget.workerId,
      token: widget.token,
    );

    assignmentProvider.fetchAssignedPonds(
      workerId: widget.workerId,
      token: widget.token,
    );
  }

  Color _getPondTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'grow_out':
      case 'growout':
        return const Color(0xFF1976D2);
      case 'breeders':
        return const Color(0xFF8E24AA);
      case 'fingerlings':
        return const Color(0xFFFF5722);
      case 'hatchery':
        return const Color(0xFF00897B);
      default:
        return const Color(0xFF546E7A);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: assignmentProvider,
      child: Consumer<AssignmentProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Scaffold(
              backgroundColor: Color(0xFFF0F2F5),
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final assignments = provider.assignments;

          return Scaffold(
            backgroundColor: const Color(0xFFF0F2F5),
            body: CustomScrollView(
              slivers: [
                // Modern App Bar
                SliverAppBar(
                  expandedHeight: 120,
                  floating: false,
                  pinned: true,
                  backgroundColor: const Color(0xFF1877F2),
                  flexibleSpace: FlexibleSpaceBar(
                    title: const Text(
                      'Dashboard',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 20,
                      ),
                    ),
                    background: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF1877F2), Color(0xFF0C63D4)],
                        ),
                      ),
                    ),
                  ),
                ),

                // Report & Request Action Cards
                SliverToBoxAdapter(
                  child: Container(
                    color: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        // Submit Report
                        Expanded(
                          child: _ReportActionCard(
                            icon: Icons.upload_file,
                            label: 'Submit Report',
                            color: const Color(0xFF1E88E5),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => WorkerReportScreen(
                                    workerId: widget.workerId,
                                    token: widget.token,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),

                        // My Reports
                        Expanded(
                          child: _ReportActionCard(
                            icon: Icons.description,
                            label: 'My Reports',
                            color: const Color(0xFFFF6F00),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => WorkerViewReportsScreen(
                                    workerId: widget.workerId,
                                    token: widget.token,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Request Pond Supplies
                        Expanded(
                          child: _ReportActionCard(
                            icon: Icons.inventory_2,
                            label: 'Request Supplies',
                            color: const Color(0xFF8E24AA),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => RequestPondSupplyScreen(
                                    workerId: widget.workerId,
                                    token: widget.token,
                                    assignedPonds: assignments
                                        .map(
                                          (a) => {
                                            'id': a.pondId,
                                            'name': a.pond.name,
                                          },
                                        )
                                        .toList(),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Section Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Text(
                      'Your Assigned Ponds',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                  ),
                ),

                // Pond Cards
                assignments.isEmpty
                    ? SliverFillRemaining(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.water_drop_outlined,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No assigned ponds yet',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final assignment = assignments[index];
                            return _PondCard(
                              assignment: assignment,
                              workerId: widget.workerId,
                              token: widget.token,
                              typeColor: _getPondTypeColor(
                                assignment.pond.type,
                              ),
                            );
                          }, childCount: assignments.length),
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

// -------------------- Report Action Card --------------------
class _ReportActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ReportActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.3), width: 1.5),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -------------------- Pond Card --------------------
class _PondCard extends StatelessWidget {
  final dynamic assignment;
  final int workerId;
  final String token;
  final Color typeColor;

  const _PondCard({
    required this.assignment,
    required this.workerId,
    required this.token,
    required this.typeColor,
  });

  @override
  Widget build(BuildContext context) {
    final pondType = assignment.pond.type.toLowerCase();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: typeColor.withOpacity(0.08),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: typeColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.water, color: typeColor, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        assignment.pond.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1C1E21),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        assignment.pond.category ?? 'N/A',
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: typeColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    assignment.pond.type.replaceAll('_', ' ').toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Info Row
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 6),
                Text(
                  'Assigned: ${assignment.createdAtFormatted}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),

          // Action Buttons
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: [
                // Primary Actions
                Row(
                  children: [
                    if (pondType == 'breeders') ...[
                      Expanded(
                        child: _ActionButton(
                          label: 'Add Breeder',
                          icon: Icons.add_circle,
                          color: const Color(0xFF43A047),
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              '/add_breeder',
                              arguments: {
                                "pondId": assignment.pondId,
                                "token": token,
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ActionButton(
                          label: 'Transfer',
                          icon: Icons.swap_horiz,
                          color: const Color(0xFFFB8C00),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => TransferScreen(
                                  pondId: assignment.pondId,
                                  token: token,
                                  workerId: workerId,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ] else if (pondType == 'fingerlings') ...[
                      Expanded(
                        child: _ActionButton(
                          label: 'Add Net',
                          icon: Icons.add_circle,
                          color: const Color(0xFF43A047),
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              '/add_net',
                              arguments: {
                                "pondId": assignment.pondId,
                                "token": token,
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ActionButton(
                          label: 'Harvest',
                          icon: Icons.catching_pokemon,
                          color: const Color(0xFFFB8C00),
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              '/harvest_list',
                              arguments: {
                                "pondId": assignment.pondId,
                                "token": token,
                                "workerId": workerId,
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),

                // Secondary Actions
                Row(
                  children: [
                    Expanded(
                      child: _ActionButton(
                        label: 'Tasks',
                        icon: Icons.assignment,
                        color: const Color(0xFFE53935),
                        outlined: true,
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            '/worker_task',
                            arguments: {
                              "pondId": assignment.pondId,
                                "workerId": workerId,
                              "token": token,
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ActionButton(
                        label: 'Water Params',
                        icon: Icons.water_drop,
                        color: const Color(0xFF1976D2),
                        outlined: true,
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            '/water_parameters',
                            arguments: {
                              'pondId': assignment.pondId,
                              'pondName': assignment.pond.name,
                              'token': token,
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// -------------------- Action Button --------------------
class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool outlined;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    this.outlined = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: outlined ? Colors.white : color,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color, width: outlined ? 1.5 : 0),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: outlined ? color : Colors.white),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: outlined ? color : Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
