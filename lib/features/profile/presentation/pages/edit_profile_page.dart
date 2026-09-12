import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/extension/navigation.dart';
import 'package:vyra/core/extension/text_style_extension.dart';
import 'package:vyra/features/profile/domain/entities/local_profile_override.dart';
import 'package:vyra/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:vyra/features/profile/presentation/cubit/profile_state.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late final TextEditingController _first;
  late final TextEditingController _last;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _city;
  late final TextEditingController _street;
  late final TextEditingController _number;
  late final TextEditingController _zip;
  var _ready = false;

  @override
  void initState() {
    super.initState();
    _first = TextEditingController();
    _last = TextEditingController();
    _email = TextEditingController();
    _phone = TextEditingController();
    _city = TextEditingController();
    _street = TextEditingController();
    _number = TextEditingController();
    _zip = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _hydrate());
  }

  void _hydrate() {
    final state = context.read<ProfileCubit>().state;
    if (state is! ProfileLoaded) return;
    final user = state.displayUser;
    _first.text = user.name.firstname;
    _last.text = user.name.lastname;
    _email.text = user.email;
    _phone.text = user.phone;
    _city.text = user.address.city;
    _street.text = user.address.street;
    _number.text = '${user.address.number}';
    _zip.text = user.address.zipcode;
    setState(() => _ready = true);
  }

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _email.dispose();
    _phone.dispose();
    _city.dispose();
    _street.dispose();
    _number.dispose();
    _zip.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await context.read<ProfileCubit>().saveLocalOverride(
      LocalProfileOverride(
        firstname: _first.text.trim(),
        lastname: _last.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        city: _city.text.trim(),
        street: _street.text.trim(),
        addressNumber: int.tryParse(_number.text),
        zipcode: _zip.text.trim(),
      ),
    );
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.backgroundColor,
      appBar: AppBar(title: const Text('Edit profile')),
      body: !_ready
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'These changes stay on this device. Fake Store does not provide a profile PUT/PATCH endpoint, so nothing is sent to the server.',
                  style: context.font14Regular?.copyWith(
                    color: context.colors.textSecondaryColor,
                  ),
                ),
                const SizedBox(height: 16),
                _field(_first, 'First name'),
                _field(_last, 'Last name'),
                _field(_email, 'Email', keyboard: TextInputType.emailAddress),
                _field(_phone, 'Phone', keyboard: TextInputType.phone),
                _field(_city, 'City'),
                _field(_street, 'Street'),
                _field(_number, 'Number', keyboard: TextInputType.number),
                _field(_zip, 'Zip code'),
                ElevatedButton(
                  onPressed: _save,
                  child: const Text('Save locally'),
                ),
              ],
            ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType? keyboard,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboard,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}
