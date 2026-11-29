import 'package:flutter/material.dart';

class CityFilter extends StatelessWidget {
  final List<String> cities;
  final String? selectedCity;
  final ValueChanged<String?> onChanged;

  const CityFilter({
    super.key,
    required this.cities,
    required this.selectedCity,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: selectedCity,
      decoration: const InputDecoration(
        labelText: 'Filter by city',
        border: OutlineInputBorder(),
      ),
      items: [
        const DropdownMenuItem<String>(value: '', child: Text('All cities')),
        for (final city in cities)
          DropdownMenuItem<String>(value: city, child: Text(city)),
      ],
      onChanged: (value) {
        if (value == null || value.isEmpty) {
          onChanged(null);
        } else {
          onChanged(value);
        }
      },
    );
  }
}
