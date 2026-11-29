import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import 'user.dart';

import 'widgets/personal_info_section.dart';
import 'widgets/address_section.dart';
import 'widgets/company_section.dart';
import 'widgets/copy_token_tile.dart';

class UserDetailScreen extends StatelessWidget {
  final User user;

  const UserDetailScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          PersonalInfoSection(user: user),

          const Divider(height: 32),

          AddressSection(address: user.address),

          const Divider(height: 32),

          CompanySection(company: user.company, companyBs: user.companyBs),

          if (kDebugMode) const CopyTokenTile(),
        ],
      ),
    );
  }
}
