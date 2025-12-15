import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/fish_stock_provider.dart';

class AddFishScreen extends StatefulWidget {
  final int pondId;
  final String token;

  const AddFishScreen({required this.pondId, required this.token, super.key});

  @override
  _AddFishScreenState createState() => _AddFishScreenState();
}

class _AddFishScreenState extends State<AddFishScreen> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FishStockProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Add Fish')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Quantity',
                  border: OutlineInputBorder(),
                ),
                validator: (val) =>
                    val == null || val.isEmpty ? 'Enter quantity' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('Action Date:'),
                  const SizedBox(width: 10),
                  TextButton(
                    child: Text(
                      '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
                    ),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setState(() => _selectedDate = picked);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              provider.isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          try {
                            await provider.addFish(
                              pondId: widget.pondId,
                              quantity: int.parse(_quantityController.text),
                              actionDate: _selectedDate,
                              token: widget.token,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Fish added successfully'),
                              ),
                            );
                            _quantityController.clear();
                            setState(() => _selectedDate = DateTime.now());
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: $e')),
                            );
                          }
                        }
                      },
                      child: const Text('Save'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
