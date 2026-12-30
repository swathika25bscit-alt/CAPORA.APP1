import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/booking_provider.dart';

class BookingsPage extends StatelessWidget {
  const BookingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookingProvider>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Allocations & Bookings', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        if (provider.loading) const Center(child: CircularProgressIndicator())
        else if (provider.bookings.isEmpty) const Card(
          child: Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No allocations yet', style: TextStyle(color: Colors.grey)))),
        )
        else ...provider.bookings.map((b) => Card(
          child: ListTile(
            leading: CircleAvatar(backgroundColor: AppColors.primary, child: Text(b.id.substring(0, 2), style: const TextStyle(color: Colors.white))),
            title: Text(b.residentName),
            subtitle: Text('${b.shelterName} • ${b.members} member(s) • ${b.contact}\n${DateFormat('yyyy-MM-dd HH:mm').format(b.createdAt)}'),
            isThreeLine: true,
            trailing: Chip(label: Text(b.status, style: const TextStyle(fontSize: 11, color: Colors.white)), backgroundColor: AppColors.success),
          ),
        )),
      ],
    );
  }
}
