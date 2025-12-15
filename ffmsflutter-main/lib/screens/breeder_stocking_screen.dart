import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/breeder_provider.dart';
import '../models/breeder_log_model.dart';

class BreederStockingScreen extends StatefulWidget {
  final int pondId;
  final String token;

  const BreederStockingScreen({
    super.key,
    required this.pondId,
    required this.token,
  });

  @override
  _BreederStockingScreenState createState() => _BreederStockingScreenState();
}

class _BreederStockingScreenState extends State<BreederStockingScreen> {
  @override
  void initState() {
    super.initState();
    final breederProvider = Provider.of<BreederProvider>(
      context,
      listen: false,
    );
    if (breederProvider.logs.isEmpty) {
      breederProvider.fetchLogs(widget.pondId, widget.token);
    }
  }

  @override
  Widget build(BuildContext context) {
    final breederProvider = Provider.of<BreederProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Breeder Stocking")),
      body: breederProvider.loading
          ? const Center(child: CircularProgressIndicator())
          : breederProvider.logs.isEmpty
          ? const Center(child: Text("No logs found."))
          : ListView.builder(
              itemCount: breederProvider.logs.length,
              itemBuilder: (context, index) {
                final log = breederProvider.logs[index];
                return ListTile(
                  title: Text(
                    "${log.species} - M:${log.maleQuantity} F:${log.femaleQuantity}",
                  ),
                  subtitle: Text(log.actionType),
                  trailing: Text(log.actionDate),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddLogSheet(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddLogSheet(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final speciesCtrl = TextEditingController();
    final maleCtrl = TextEditingController();
    final femaleCtrl = TextEditingController();
    String actionType = "Stocking";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 16,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Add Breeder Log",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: speciesCtrl,
                    decoration: const InputDecoration(
                      labelText: "Species",
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? "Enter species" : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: maleCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Male Quantity",
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? "Enter male quantity" : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: femaleCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Female Quantity",
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? "Enter female quantity" : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: actionType,
                    items: ["Stocking", "Harvest", "Other"]
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) actionType = val;
                    },
                    decoration: const InputDecoration(
                      labelText: "Action Type",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () async {
                      if (formKey.currentState!.validate()) {
                        final log = BreederLog(
                          id: 0,
                          pondId: widget.pondId,
                          species: speciesCtrl.text,
                          maleQuantity: int.parse(maleCtrl.text),
                          femaleQuantity: int.parse(femaleCtrl.text),
                          actionType: actionType,
                          actionDate: DateTime.now().toIso8601String(),
                        );
                        await Provider.of<BreederProvider>(
                          context,
                          listen: false,
                        ).addLog(log, widget.token);
                        Navigator.pop(context);
                      }
                    },
                    child: const Text("Add Log"),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
