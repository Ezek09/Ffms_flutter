import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/water_provider.dart';
import '../models/water_param_model.dart';

class WaterParametersScreen extends StatefulWidget {
  final int pondId;
  final String pondName;
  final String token;

  const WaterParametersScreen({
    super.key,
    required this.pondId,
    required this.pondName,
    required this.token,
  });

  @override
  State<WaterParametersScreen> createState() => _WaterParametersScreenState();
}

class _WaterParametersScreenState extends State<WaterParametersScreen> {
  late WaterProvider waterProvider;

  @override
  void initState() {
    super.initState();
    waterProvider = Provider.of<WaterProvider>(context, listen: false);
    _loadParameters();
  }

  Future<void> _loadParameters() async {
    await waterProvider.fetchParameters(widget.pondId, widget.token);
  }

  void _showAddParameterDialog() {
    final weekController = TextEditingController();
    final monthController = TextEditingController();
    final tempController = TextEditingController();
    final phController = TextEditingController();
    final doController = TextEditingController();
    final nitrateController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Water Parameter'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: weekController,
                decoration: const InputDecoration(
                  labelText: 'Week (1-5)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: monthController,
                decoration: const InputDecoration(
                  labelText: 'Month (1-12)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: tempController,
                decoration: const InputDecoration(
                  labelText: 'Temperature (°C)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phController,
                decoration: const InputDecoration(
                  labelText: 'pH Level',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: doController,
                decoration: const InputDecoration(
                  labelText: 'DO Level (mg/L)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nitrateController,
                decoration: const InputDecoration(
                  labelText: 'Nitrate (mg/L)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (weekController.text.isEmpty ||
                  monthController.text.isEmpty ||
                  tempController.text.isEmpty ||
                  phController.text.isEmpty ||
                  doController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please fill all required fields'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              final param = WaterParameter(
                pondId: widget.pondId,
                week: int.parse(weekController.text),
                month: int.parse(monthController.text),
                temperature: double.parse(tempController.text),
                ph: double.parse(phController.text),
                doLevel: double.parse(doController.text),
                nitrate: nitrateController.text.isEmpty
                    ? 0.0
                    : double.parse(nitrateController.text),
              );

              Navigator.pop(context);

              final success = await waterProvider.addParameter(
                param,
                widget.token,
              );

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Parameter added successfully'
                          : 'Failed to add parameter',
                    ),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(double value, String type) {
    switch (type) {
      case 'temp':
        if (value >= 26 && value <= 30) return Colors.green;
        if (value >= 24 && value <= 32) return Colors.orange;
        return Colors.red;
      case 'ph':
        if (value >= 6.5 && value <= 8.5) return Colors.green;
        if (value >= 6.0 && value <= 9.0) return Colors.orange;
        return Colors.red;
      case 'do':
        if (value >= 5.0) return Colors.green;
        if (value >= 3.0) return Colors.orange;
        return Colors.red;
      case 'nitrate':
        if (value <= 40) return Colors.green;
        if (value <= 80) return Colors.orange;
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(double value, String type) {
    final color = _getStatusColor(value, type);
    if (color == Colors.green) return Icons.check_circle;
    if (color == Colors.orange) return Icons.warning;
    return Icons.error;
  }

  String _getMonthName(int month) {
    const months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return month >= 1 && month <= 12 ? months[month] : 'Unknown';
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: waterProvider,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Water Parameters - ${widget.pondName}'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadParameters,
              tooltip: 'Refresh',
            ),
          ],
        ),
        body: Consumer<WaterProvider>(
          builder: (context, provider, _) {
            if (provider.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (provider.error != null) {
              return _buildError(provider.error!);
            }

            if (provider.parameters.isEmpty) {
              return _buildEmpty();
            }

            return RefreshIndicator(
              onRefresh: _loadParameters,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: provider.parameters.length,
                itemBuilder: (context, index) {
                  final param = provider.parameters[index];
                  return _buildParameterCard(param);
                },
              ),
            );
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _showAddParameterDialog,
          icon: const Icon(Icons.add),
          label: const Text('Add Reading'),
        ),
      ),
    );
  }

  Widget _buildParameterCard(WaterParameter param) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${_getMonthName(param.month)} - Week ${param.week}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade900,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Parameters Grid
            _buildParameterRow(
              'Temperature',
              '${param.temperature.toStringAsFixed(1)}°C',
              Icons.thermostat,
              _getStatusColor(param.temperature, 'temp'),
              _getStatusIcon(param.temperature, 'temp'),
            ),
            const Divider(height: 24),
            _buildParameterRow(
              'pH Level',
              param.ph.toStringAsFixed(1),
              Icons.water_drop,
              _getStatusColor(param.ph, 'ph'),
              _getStatusIcon(param.ph, 'ph'),
            ),
            const Divider(height: 24),
            _buildParameterRow(
              'Dissolved Oxygen',
              '${param.doLevel.toStringAsFixed(1)} mg/L',
              Icons.air,
              _getStatusColor(param.doLevel, 'do'),
              _getStatusIcon(param.doLevel, 'do'),
            ),
            const Divider(height: 24),
            _buildParameterRow(
              'Nitrate',
              '${param.nitrate.toStringAsFixed(1)} mg/L',
              Icons.science,
              _getStatusColor(param.nitrate, 'nitrate'),
              _getStatusIcon(param.nitrate, 'nitrate'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildParameterRow(
    String label,
    String value,
    IconData icon,
    Color statusColor,
    IconData statusIcon,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 24, color: Colors.grey.shade700),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        Icon(statusIcon, color: statusColor, size: 28),
      ],
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: Colors.red.shade300, size: 64),
            const SizedBox(height: 16),
            const Text(
              'Error Loading Parameters',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _loadParameters,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.water, size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              'No Water Parameters',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start monitoring water quality by adding your first reading.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _showAddParameterDialog,
              icon: const Icon(Icons.add),
              label: const Text('Add Reading'),
            ),
          ],
        ),
      ),
    );
  }
}
