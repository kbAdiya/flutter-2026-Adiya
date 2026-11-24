import 'package:flutter/material.dart';

import '../user.dart';
import 'section_title.dart';

class AddressSection extends StatelessWidget {
  final Address address;

  const AddressSection({super.key, required this.address});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(title: 'Address'),
        const SizedBox(height: 16),
        ListTile(title: const Text('Street'), subtitle: Text(address.street)),
        ListTile(title: const Text('Suite'), subtitle: Text(address.suite)),
        ListTile(title: const Text('City'), subtitle: Text(address.city)),
        ListTile(title: const Text('Zipcode'), subtitle: Text(address.zipcode)),
        ListTile(
          title: const Text('Latitude'),
          subtitle: Text(address.geo.lat.toString()),
        ),
        ListTile(
          title: const Text('Longitude'),
          subtitle: Text(address.geo.lng.toString()),
        ),
      ],
    );
  }
}
