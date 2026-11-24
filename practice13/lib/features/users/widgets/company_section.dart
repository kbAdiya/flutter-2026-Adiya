import 'package:flutter/material.dart';

import 'section_title.dart';

class CompanySection extends StatelessWidget {
  final ({String name, String catchPhrase}) company;
  final String companyBs;

  const CompanySection({
    super.key,
    required this.company,
    required this.companyBs,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(title: 'Company'),
        const SizedBox(height: 16),
        ListTile(
          title: const Text('Company Name'),
          subtitle: Text(company.name),
        ),
        ListTile(
          title: const Text('Catch Phrase'),
          subtitle: Text(company.catchPhrase),
        ),
        ListTile(title: const Text('Business'), subtitle: Text(companyBs)),
      ],
    );
  }
}
