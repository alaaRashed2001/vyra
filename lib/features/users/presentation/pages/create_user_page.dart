import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/extension/navigation.dart';
import 'package:vyra/core/extension/text_style_extension.dart';
import 'package:vyra/features/users/domain/entities/user.dart';
import 'package:vyra/features/users/domain/entities/user_write_params.dart';
import 'package:vyra/features/users/presentation/cubit/users_cubit.dart';

class CreateUserPage extends StatefulWidget {
  const CreateUserPage({super.key});

  @override
  State<CreateUserPage> createState() => _CreateUserPageState();
}

class _CreateUserPageState extends State<CreateUserPage> {
  final _email = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _phone = TextEditingController();
  final _city = TextEditingController();
  final _street = TextEditingController();
  final _number = TextEditingController(text: '1');
  final _zip = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _email.dispose();
    _username.dispose();
    _password.dispose();
    _first.dispose();
    _last.dispose();
    _phone.dispose();
    _city.dispose();
    _street.dispose();
    _number.dispose();
    _zip.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    final username = _username.text.trim();
    final password = _password.text;
    if (email.isEmpty || username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email, username, and password are required'),
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    final created = await context.read<UsersCubit>().create(
      UserWriteParams(
        email: email,
        username: username,
        password: password,
        name: UserName(
          firstname: _first.text.trim(),
          lastname: _last.text.trim(),
        ),
        address: UserAddress(
          city: _city.text.trim(),
          street: _street.text.trim(),
          number: int.tryParse(_number.text) ?? 0,
          zipcode: _zip.text.trim(),
          geolocation: const GeoLocation(lat: '0', long: '0'),
        ),
        phone: _phone.text.trim(),
      ),
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (created == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not create user')));
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('User created (demo)'),
        content: Text(
          'Fake Store returned user #${created.id} (@${created.username}). '
          'This API does not persist new users, so they will not appear in GET /users.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.backgroundColor,
      appBar: AppBar(title: const Text('Create user')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Uses POST /users. Fake Store echoes the payload and does not save it.',
            style: context.font14Regular?.copyWith(
              color: context.colors.textSecondaryColor,
            ),
          ),
          const SizedBox(height: 16),
          _field(_email, 'Email', keyboard: TextInputType.emailAddress),
          _field(_username, 'Username'),
          _field(_password, 'Password', obscure: true),
          _field(_first, 'First name'),
          _field(_last, 'Last name'),
          _field(_phone, 'Phone', keyboard: TextInputType.phone),
          _field(_city, 'City'),
          _field(_street, 'Street'),
          _field(_number, 'Number', keyboard: TextInputType.number),
          _field(_zip, 'Zip code'),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _submitting ? null : _submit,
            child: Text(_submitting ? 'Creating…' : 'Create user'),
          ),
        ],
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType? keyboard,
    bool obscure = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboard,
        obscureText: obscure,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}
