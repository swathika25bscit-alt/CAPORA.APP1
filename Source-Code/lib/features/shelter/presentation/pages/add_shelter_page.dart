import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/entities/shelter.dart';
import '../providers/shelter_provider.dart';

class AddShelterPage extends StatefulWidget {
  const AddShelterPage({super.key});
  @override
  State<AddShelterPage> createState() => _AddShelterPageState();
}

class _AddShelterPageState extends State<AddShelterPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _district = TextEditingController();
  final _capacity = TextEditingController();
  final _resources = TextEditingController();
  bool _saving = false;

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final shelter = Shelter(
      id: '', name: _name.text.trim(), address: _address.text.trim(),
      district: _district.text.trim(), capacity: int.parse(_capacity.text),
      occupied: 0, latitude: 6.9271, longitude: 79.8612, active: true,
      resources: _resources.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
    );
    final created = await context.read<ShelterProvider>().add(shelter);
    setState(() => _saving = false);
    if (mounted) {
      if (created != null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Shelter registered')));
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to register shelter')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register Shelter')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _form,
          child: Column(
            children: [
              TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Shelter Name'),
                  validator: (v) => Validators.required(v, 'Name')),
              const SizedBox(height: 14),
              TextFormField(controller: _address, decoration: const InputDecoration(labelText: 'Address'),
                  validator: (v) => Validators.required(v, 'Address')),
              const SizedBox(height: 14),
              TextFormField(controller: _district, decoration: const InputDecoration(labelText: 'District'),
                  validator: (v) => Validators.required(v, 'District')),
              const SizedBox(height: 14),
              TextFormField(controller: _capacity, keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Capacity'),
                  validator: Validators.capacity),
              const SizedBox(height: 14),
              TextFormField(controller: _resources,
                  decoration: const InputDecoration(labelText: 'Resources (comma-separated)', hintText: 'Water, Food, Medical')),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.save),
                label: const Text('Register Shelter'),
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
