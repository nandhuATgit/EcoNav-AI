
import 'package:material_ui/material_ui.dart';

import '../database/database_helper.dart';

class RescueRegistrationScreen extends StatefulWidget {
  const RescueRegistrationScreen({super.key});

  @override
  State<RescueRegistrationScreen> createState() =>
      _RescueRegistrationScreenState();
}

class _RescueRegistrationScreenState
    extends State<RescueRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _memberIdController = TextEditingController();
  final _organizationController = TextEditingController();
  final _pinController = TextEditingController();
  final _confirmPinController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _memberIdController.dispose();
    _organizationController.dispose();
    _pinController.dispose();
    _confirmPinController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await DatabaseHelper.instance.registerUser(
        fullName: _nameController.text,
        memberId: _memberIdController.text,
        organization: _organizationController.text,
        pin: _pinController.text,
      );

      if (!mounted) return;

      setState(() => _isLoading = false);

      _nameController.clear();
      _memberIdController.clear();
      _organizationController.clear();
      _pinController.clear();
      _confirmPinController.clear();

      showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Registration submitted'),
          content: const Text(
            'Your registration is pending admin approval. '
            'You can log in after your account is approved.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } catch (e) {
  debugPrint('REGISTRATION ERROR: $e');

  if (!mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('Registration failed: $e'),
    ),
  );
}
  }

  Widget _textField({
    required String label,
    required TextEditingController controller,
    bool obscure = false,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rescue Team Registration'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.health_and_safety_rounded,
                  size: 60,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Join the Rescue Team',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Submit your details for admin verification.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),

                _textField(
                  label: 'Full Name',
                  controller: _nameController,
                  validator: (value) =>
                      value == null || value.trim().isEmpty
                          ? 'Enter your full name'
                          : null,
                ),

                _textField(
                  label: 'Member ID',
                  controller: _memberIdController,
                  validator: (value) =>
                      value == null || value.trim().isEmpty
                          ? 'Enter your Member ID'
                          : null,
                ),

                _textField(
                  label: 'Organisation',
                  controller: _organizationController,
                  validator: (value) =>
                      value == null || value.trim().isEmpty
                          ? 'Enter your organisation'
                          : null,
                ),

                _textField(
                  label: 'Create 6-digit PIN',
                  controller: _pinController,
                  obscure: true,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null ||
                        !RegExp(r'^\d{6}$').hasMatch(value)) {
                      return 'Enter a valid 6-digit PIN';
                    }
                    return null;
                  },
                ),

                _textField(
                  label: 'Confirm PIN',
                  controller: _confirmPinController,
                  obscure: true,
                  keyboardType: TextInputType.number,
                  validator: (value) =>
                      value != _pinController.text
                          ? 'PINs do not match'
                          : null,
                ),

                const SizedBox(height: 12),

                ElevatedButton(
                  onPressed: _isLoading ? null : _register,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : const Text('Submit Registration'),
                ),

                const SizedBox(height: 16),

                const Text(
                  'Your account will remain inactive until '
                  'an administrator approves your registration.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
