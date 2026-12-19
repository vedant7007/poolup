import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/errors.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/state_views.dart';

class SignupScreen extends ConsumerStatefulWidget {
  final String? phone;

  const SignupScreen({super.key, this.phone});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _mileageController = TextEditingController(text: '45');
  final _upiController = TextEditingController();
  final _referralController = TextEditingController();
  final _orgEmailController = TextEditingController();

  String? _gender;
  int? _selectedOrgId;
  VehicleType _vehicle = VehicleType.none;
  bool _submitting = false;
  bool _verifyingEmail = false;
  Rider? _createdRider;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _mileageController.dispose();
    _upiController.dispose();
    _referralController.dispose();
    _orgEmailController.dispose();
    super.dispose();
  }

  void _onVehicleChanged(VehicleType v) {
    setState(() {
      _vehicle = v;
      if (v == VehicleType.bike) {
        _mileageController.text = '45';
      } else if (v == VehicleType.car) {
        _mileageController.text = '15';
      }
    });
  }

  Future<void> _createAccount() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final rider = await ref.read(repoProvider).register(
            phone: widget.phone ?? '9876500001',
            name: _nameController.text.trim(),
            gender: _gender,
            orgId: _selectedOrgId,
            vehicle: _vehicle,
            mileageKmpl: _vehicle == VehicleType.none
                ? null
                : double.tryParse(_mileageController.text.trim()),
            upiVpa: _vehicle == VehicleType.none
                ? null
                : _upiController.text.trim(),
            referralCode: _referralController.text.trim().isEmpty
                ? null
                : _referralController.text.trim(),
          );
      await ref.read(sessionProvider.notifier).login(rider.id);
      if (!mounted) return;
      setState(() {
        _createdRider = rider;
        _submitting = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = errorText(e, 'Could not create account. Please try again.');
      });
    }
  }

  Future<void> _verifyOrgEmail() async {
    final rider = _createdRider;
    if (rider == null || _orgEmailController.text.trim().isEmpty) return;
    setState(() => _verifyingEmail = true);
    try {
      final updated = await ref
          .read(repoProvider)
          .verifyOrgEmail(rider.id, _orgEmailController.text.trim());
      if (!mounted) return;
      setState(() {
        _createdRider = updated;
        _verifyingEmail = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _verifyingEmail = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorText(e, 'Email domain did not match your org.'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final orgsAsync = ref.watch(orgsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Create your profile')),
      body: SafeArea(
        child: orgsAsync.when(
          loading: () => const ListSkeleton(count: 4, itemHeight: 72),
          error: (_, __) => ErrorStateView(
            title: 'Could not load organisations',
            onRetry: () => ref.invalidate(orgsProvider),
          ),
          data: (orgs) {
            if (_createdRider != null) {
              return _buildOrgVerifyStep(context, _createdRider!);
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Full name',
                        hintText: 'Ravi Kumar',
                      ),
                      validator: (v) => (v == null || v.trim().length < 2)
                          ? 'Enter your name'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: _gender,
                      decoration: const InputDecoration(
                        labelText: 'Gender (optional)',
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Male', child: Text('Male')),
                        DropdownMenuItem(value: 'Female', child: Text('Female')),
                        DropdownMenuItem(
                            value: 'Prefer not to say',
                            child: Text('Prefer not to say')),
                      ],
                      onChanged: (v) => setState(() => _gender = v),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<int>(
                      initialValue: _selectedOrgId,
                      decoration: const InputDecoration(
                        labelText: 'College or Office',
                      ),
                      items: orgs
                          .map((o) => DropdownMenuItem(
                                value: o.id,
                                child: Text(o.name),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedOrgId = v),
                      validator: (v) =>
                          v == null ? 'Select your college or office' : null,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Vehicle',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      children: [
                        ChoiceChip(
                          label: const Text('None'),
                          selected: _vehicle == VehicleType.none,
                          onSelected: (_) =>
                              _onVehicleChanged(VehicleType.none),
                        ),
                        ChoiceChip(
                          label: const Text('Bike'),
                          selected: _vehicle == VehicleType.bike,
                          onSelected: (_) =>
                              _onVehicleChanged(VehicleType.bike),
                        ),
                        ChoiceChip(
                          label: const Text('Car'),
                          selected: _vehicle == VehicleType.car,
                          onSelected: (_) => _onVehicleChanged(VehicleType.car),
                        ),
                      ],
                    ),
                    if (_vehicle != VehicleType.none) ...[
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _mileageController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Mileage (km/l)',
                          suffixText: 'km/l',
                        ),
                        validator: (v) {
                          final val = double.tryParse(v ?? '');
                          if (val == null || val <= 0) {
                            return 'Enter valid mileage';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _upiController,
                        decoration: const InputDecoration(
                          labelText: 'UPI ID (for receiving fuel split)',
                          hintText: 'ravi@okaxis',
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _referralController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'Referral Code (optional)',
                        hintText: 'RAVI42',
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: const TextStyle(color: PoolUpColors.danger),
                      ),
                    ],
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _submitting ? null : _createAccount,
                      child: _submitting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: PoolUpColors.onLime,
                              ),
                            )
                          : const Text('Create account'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildOrgVerifyStep(BuildContext context, Rider rider) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: PoolUpColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: PoolUpColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Welcome, ${rider.name}!',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Spacer(),
                    if (rider.orgVerified)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: PoolUpColors.primaryGreenSoft,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: const Text(
                          '✓ Verified',
                          style: TextStyle(
                            color: PoolUpColors.primaryGreenDark,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Verify with your college or office email to unlock trusted matching (+5% match bonus).',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _orgEmailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'College or office email',
                    hintText: 'ravi@cmrtc.ac.in',
                  ),
                ),
                const SizedBox(height: 14),
                OutlinedButton(
                  onPressed: _verifyingEmail || rider.orgVerified
                      ? null
                      : _verifyOrgEmail,
                  child: _verifyingEmail
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(rider.orgVerified ? '✓ Verified' : 'Verify email'),
                ),
              ],
            ),
          ),
          const Spacer(),
          ElevatedButton(
            onPressed: () => context.go('/home'),
            child: const Text('Continue to PoolUp'),
          ),
        ],
      ),
    );
  }
}
