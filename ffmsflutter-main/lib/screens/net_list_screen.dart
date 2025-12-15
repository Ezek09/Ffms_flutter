import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// Constants file (create separately)
class ApiConfig {
  static const String baseUrl = 'http://127.0.0.1:8000/api';
}

class HarvestListScreen extends StatefulWidget {
  final int pondId;
  final String token;
  final int workerId;

  const HarvestListScreen({
    super.key,
    required this.pondId,
    required this.token,
    required this.workerId,
  });

  @override
  State<HarvestListScreen> createState() => _HarvestListScreenState();
}

class _HarvestListScreenState extends State<HarvestListScreen> {
  List<dynamic> _nets = [];
  List<dynamic> _growOutPonds = [];
  bool _isLoading = false;
  bool _isHarvesting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchNets();
    _fetchGrowOutPonds();
  }

  Future<void> _fetchNets() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final url =
          '${ApiConfig.baseUrl}/nets?pond_id=${widget.pondId}&pond_type=fingerlings';

      debugPrint('Fetching nets from: $url');

      final response = await http
          .get(
            Uri.parse(url),
            headers: {'Authorization': 'Bearer ${widget.token}'},
          )
          .timeout(const Duration(seconds: 30));

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _nets = data['data'] ?? [];
          _isLoading = false;
        });
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to load nets');
      }
    } on http.ClientException {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Network error. Please check your connection.';
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'Error loading nets: ${e.toString().replaceAll('Exception: ', '')}';
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchGrowOutPonds() async {
    try {
      final url =
          '${ApiConfig.baseUrl}/ponds?worker_id=${widget.workerId}&type=growout';
      debugPrint('Fetching grow-out ponds from: $url');

      final response = await http
          .get(
            Uri.parse(url),
            headers: {'Authorization': 'Bearer ${widget.token}'},
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('Grow-out ponds response status: ${response.statusCode}');
      debugPrint('Grow-out ponds response body: ${response.body}');

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Try different response structures
        List<dynamic> ponds = [];
        if (data is List) {
          ponds = data;
        } else if (data['data'] != null) {
          ponds = data['data'];
        } else if (data['ponds'] != null) {
          ponds = data['ponds'];
        }

        setState(() {
          _growOutPonds = ponds;
        });
        debugPrint(
          'Loaded ${_growOutPonds.length} grow-out ponds: $_growOutPonds',
        );
      }
    } catch (e) {
      debugPrint('Error fetching grow-out ponds: $e');
    }
  }

  Future<void> _showTransferDialog(
    int netId,
    String netIdentifier,
    int maxQuantity,
  ) async {
    // Show loading while fetching ponds if list is empty
    if (_growOutPonds.isEmpty) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading grow-out ponds...'),
                ],
              ),
            ),
          ),
        ),
      );

      await _fetchGrowOutPonds();

      if (!mounted) return;
      Navigator.pop(context); // Close loading dialog
    }

    if (_growOutPonds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No grow-out ponds available. Please create a grow-out pond first.',
          ),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    // Safely get the first pond ID with null check
    int? selectedPondId;
    try {
      selectedPondId = _growOutPonds.isNotEmpty
          ? _growOutPonds.first['id'] as int?
          : null;
    } catch (e) {
      debugPrint('Error getting pond ID: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error loading pond data'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final quantityController = TextEditingController();

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: const Text('Transfer to Grow-out'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('From: $netIdentifier'),
              Text(
                'Available: $maxQuantity fish',
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: selectedPondId,
                decoration: InputDecoration(
                  labelText: 'Select Grow-out Pond',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.water),
                ),
                items: _growOutPonds.map<DropdownMenuItem<int>>((pond) {
                  final pondMap = pond as Map<String, dynamic>;
                  final id = pondMap['id'] as int?;
                  final name = pondMap['name'] as String?;

                  return DropdownMenuItem<int>(
                    value: id,
                    child: Text(name ?? 'Pond ${id ?? 'Unknown'}'),
                  );
                }).toList(),
                onChanged: (value) {
                  setDialogState(() {
                    selectedPondId = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Quantity to transfer',
                  hintText: 'Enter quantity',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.swap_horiz),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final qty = int.tryParse(quantityController.text);
                if (qty == null || qty <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter a valid quantity'),
                    ),
                  );
                  return;
                }
                if (qty > maxQuantity) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Cannot transfer more than $maxQuantity fish',
                      ),
                    ),
                  );
                  return;
                }
                if (selectedPondId == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please select a pond')),
                  );
                  return;
                }
                Navigator.pop(context, {
                  'pond_id': selectedPondId,
                  'quantity': qty,
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1877F2),
              ),
              child: const Text('Transfer'),
            ),
          ],
        ),
      ),
    );

    if (result == null) return;

    final targetPondId = result['pond_id'] as int?;
    final quantity = result['quantity'] as int?;

    if (targetPondId == null || quantity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid transfer data'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    await _transferNet(netId, targetPondId, quantity);
  }

  Future<void> _transferNet(int netId, int targetPondId, int quantity) async {
    setState(() => _isHarvesting = true);

    try {
      final payload = {
        'net_id': netId,
        'from_pond_id': widget.pondId,
        'to_pond_id': targetPondId,
        'quantity': quantity,
      };

      debugPrint('Transfer payload: $payload');

      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/worker/transfers'),
            headers: {
              'Authorization': 'Bearer ${widget.token}',
              'Content-Type': 'application/json',
            },
            body: json.encode(payload),
          )
          .timeout(const Duration(seconds: 30));

      if (!mounted) return;

      setState(() => _isHarvesting = false);

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: const [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text('Transfer completed successfully!'),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        _fetchNets();
      } else {
        final data = json.decode(response.body);
        throw Exception(data['message'] ?? 'Failed to transfer');
      }
    } on http.ClientException {
      if (!mounted) return;
      setState(() => _isHarvesting = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Network error. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isHarvesting = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _harvestNet(
    int netId,
    String netIdentifier,
    int maxQuantity,
  ) async {
    final speciesController = TextEditingController(text: 'Tilapia');
    final sizeController = TextEditingController(text: '2.0');
    final quantityController = TextEditingController();
    final priceController = TextEditingController(text: '0');
    final buyerController = TextEditingController();

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('Harvest Fish'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('From: $netIdentifier'),
              Text(
                'Available: $maxQuantity fish',
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: speciesController,
                decoration: InputDecoration(
                  labelText: 'Species',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.pets),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: sizeController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Size (inches)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.straighten),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Quantity to harvest',
                  hintText: 'Enter quantity',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.catching_pokemon),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Price per unit',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.attach_money),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: buyerController,
                decoration: InputDecoration(
                  labelText: 'Buyer name (optional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.person),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final qty = int.tryParse(quantityController.text);
              final size = double.tryParse(sizeController.text);
              final price = double.tryParse(priceController.text);

              if (qty == null || qty <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter a valid quantity'),
                  ),
                );
                return;
              }
              if (qty > maxQuantity) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Cannot harvest more than $maxQuantity fish'),
                  ),
                );
                return;
              }
              if (size == null || size <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter a valid size')),
                );
                return;
              }
              if (price == null || price < 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter a valid price')),
                );
                return;
              }

              Navigator.pop(context, {
                'species': speciesController.text,
                'size': size,
                'quantity': qty,
                'price': price,
                'buyer': buyerController.text,
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFB8C00),
            ),
            child: const Text('Harvest'),
          ),
        ],
      ),
    );

    if (result == null) return;

    setState(() => _isHarvesting = true);

    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/harvest-logs'), // ✅ FIXED ENDPOINT
            headers: {
              'Authorization': 'Bearer ${widget.token}',
              'Content-Type': 'application/json',
            },
            body: json.encode({
              'pond_id': widget.pondId,
              'net_id': netId,
              'type': 'fingerlings',
              'species': result['species'],
              'size_inch': result['size'],
              'fish_qty': result['quantity'],
              'price_per_unit': result['price'],
              'buyer_name': result['buyer'].toString().isEmpty
                  ? null
                  : result['buyer'],
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (!mounted) return;

      setState(() => _isHarvesting = false);

      debugPrint('Harvest response status: ${response.statusCode}');
      debugPrint('Harvest response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: const [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text('Harvest recorded successfully!'),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        _fetchNets();
      } else {
        final data = json.decode(response.body);
        throw Exception(data['message'] ?? 'Failed to harvest');
      }
    } on http.ClientException {
      if (!mounted) return;
      setState(() => _isHarvesting = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Network error. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isHarvesting = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        title: const Text(
          'Harvest & Transfer',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF1877F2),
        elevation: 0,
      ),
      body: Stack(
        children: [
          _buildBody(),
          if (_isHarvesting)
            Container(
              color: Colors.black54,
              child: const Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Processing...'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey[700]),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _fetchNets,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_nets.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.grid_view, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No nets in this pond',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchNets,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _nets.length,
        itemBuilder: (context, index) {
          final net = _nets[index];
          return _NetCard(
            net: net,
            onTransfer: () => _showTransferDialog(
              net['id'],
              net['identifier'] ?? 'Net ${net['id']}',
              net['quantity'] ?? 0,
            ),
            onHarvest: () => _harvestNet(
              net['id'],
              net['identifier'] ?? 'Net ${net['id']}',
              net['quantity'] ?? 0,
            ),
          );
        },
      ),
    );
  }
}

class _NetCard extends StatelessWidget {
  final Map<String, dynamic> net;
  final VoidCallback onTransfer;
  final VoidCallback onHarvest;

  const _NetCard({
    required this.net,
    required this.onTransfer,
    required this.onHarvest,
  });

  @override
  Widget build(BuildContext context) {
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
        children: [_buildHeader(), _buildActionButtons()],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFF5722).withOpacity(0.08),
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
              color: const Color(0xFFFF5722).withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.grid_view,
              color: Color(0xFFFF5722),
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  net['identifier'] ?? 'Net ${net['id']}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1C1E21),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${net['quantity'] ?? 0} fish',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF43A047),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Active',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _ActionButton(
              label: 'Transfer to Grow-out',
              icon: Icons.swap_horiz,
              color: const Color(0xFF1877F2),
              onTap: onTransfer,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _ActionButton(
              label: 'Harvest',
              icon: Icons.catching_pokemon,
              color: const Color(0xFFFB8C00),
              onTap: onHarvest,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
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
            color: color,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Icon(icon, size: 20, color: Colors.white),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
