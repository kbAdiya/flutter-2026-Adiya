import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'users_model.dart';
import 'widgets/user_form_field.dart';
import 'widgets/save_user_button.dart';

class NewUserScreen extends StatefulWidget {
  const NewUserScreen({super.key});

  @override
  State<NewUserScreen> createState() {
    return _NewUserScreenState();
  }
}

class _NewUserScreenState extends State<NewUserScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();

  final TextEditingController _usernameController = TextEditingController();

  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a name';
    }

    return null;
  }

  String? _validateUsername(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a username';
    }

    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter an email';
    }

    final bool validEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
        .hasMatch(value.trim());

    if (!validEmail) {
      return 'Please enter a valid email';
    }

    return null;
  }

  Future<void> _saveUser() async {
    if (_formKey.currentState == null) {
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final UsersModel model = context.read<UsersModel>();

    if (model.saving) {
      return;
    }

    final bool success = await model.createUser(
      _nameController.text.trim(),
      _usernameController.text.trim(),
      _emailController.text.trim(),
    );

    if (!mounted) {
      return;
    }

    if (success) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Failed to create user')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final UsersModel model = context.watch<UsersModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('New User')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            UserFormField(
              controller: _nameController,
              label: 'Name',
              validator: _validateName,
            ),
            const SizedBox(height: 16),
            UserFormField(
              controller: _usernameController,
              label: 'Username',
              validator: _validateUsername,
            ),
            const SizedBox(height: 16),
            UserFormField(
              controller: _emailController,
              label: 'Email',
              keyboardType: TextInputType.emailAddress,
              validator: _validateEmail,
            ),
            const SizedBox(height: 24),
            SaveUserButton(saving: model.saving, onSave: _saveUser),
          ],
        ),
      ),
    );
  }
}
