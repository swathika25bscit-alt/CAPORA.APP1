import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators.dart';
import '../../../shelter/domain/entities/shelter.dart';
import '../../../shelter/presentation/providers/shelter_provider.dart';
import '../../domain/entities/booking.dart';
import '../providers/booking_provider.dart';

class BookingPage extends StatefulWidget {
  final Shelter? shelter;
  const BookingPage({super.key, this.shelter});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final _form = GlobalKey<FormState>();
  String? _shelterId;
  final _resident = TextEditingController();
  final _members = TextEditingController(text: '1');
  final _contact = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _shelterId = widget.shelter?.id;
  }

  Future<void> _submit(List<Shelter> shelters) async {
    if (!_form.currentState!.validate()) return;
    final shelter = shelters.firstWhere((s) => s.id == _shelterId);
    final members = int.parse(_members.text);
    if (members > shelter.available) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Exceeds available capacity')));
      return;
    }
    setState(() => _saving = true);
    final booking = Booking(
      id: const Uuid().v4().substring(0, 8).toUpperCase(),
      shelterId: shelter.id, shelterName: shelter.name,
      residentName: _resident.text.trim(), members: members,
      contact: _contact.text.trim(), status: 'Confirmed', createdAt: DateTime.now(),
    );
    final created = await context.read<BookingProvider>().create(booking);
    if (created != null) {
      await context.read<ShelterProvider>().add(shelter.copyWith(occupied: shelter.occupied + members));
    }
    setState(() => _saving = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(created != null ? 'Allocation confirmed: ${created.id}' : 'Allocation failed'),
      ));
      if (created != null) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shelters = context.watch<ShelterProvider>().shelters;
    final open = shelters.where((s) => s.status == 'Open').toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Allocate Shelter Space')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _form,
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                initialValue: _shelterId,
                decoration: const InputDecoration(labelText: 'Shelter', prefixIcon: Icon(Icons.apartment_outlined)),
                items: open.map((s) => DropdownMenuItem(
                  value: s.id,
                  child: Text('${s.name} (${s.available} free)'),
                )).toList(),
                validator: (v) => v == null ? 'Select a shelter' : null,
                onChanged: (v) => setState(() => _shelterId = v),
              ),
              const SizedBox(height: 14),
              TextFormField(controller: _resident, decoration: const InputDecoration(labelText: 'Head of Family / Resident Name'),
                  validator: (v) => Validators.required(v, 'Name')),
              const SizedBox(height: 14),
              TextFormField(controller: _members, keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Number of Members'),
                  validator: Validators.capacity),
              const SizedBox(height: 14),
              TextFormField(controller: _contact, keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Contact Number'),
                  validator: (v) => Validators.required(v, 'Contact')),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _saving || open.isEmpty ? null : () => _submit(shelters),
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Confirm Allocation'),
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              ),
              if (open.isEmpty) const Padding(
                padding: EdgeInsets.all(12),
                child: Text('No open shelters with available capacity', style: TextStyle(color: AppColors.error)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
