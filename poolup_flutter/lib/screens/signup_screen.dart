import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/errors.dart';
import '../design/metro.dart';
import '../l10n/locale_provider.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/state_views.dart';
import '../widgets/back_home.dart';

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

  String _t(String k, [Map<String, Object> a = const {}]) =>
      tr(k, ref.read(langProvider), a);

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
        _error = errorText(e, _t('d_err_create_account'));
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
        SnackBar(content: Text(errorText(e, _t('d_err_email_domain')))),
      );
    }
  }

  Widget _section(String label, List<Widget> children) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.s24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: Gap.s4, bottom: Gap.s8),
          child: Text(label.toUpperCase(), style: AppText.sectionLabel(context)),
        ),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final orgsAsync = ref.watch(orgsProvider);
    const fieldGap = SizedBox(height: Gap.s12);

    return Scaffold(
      appBar: AppBar(leading: backOrHome(context), title: Text(ref.t('d_create_profile'))),
      body: SafeArea(
        top: false,
        child: orgsAsync.when(
          loading: () => const ListSkeleton(count: 4, itemHeight: 72),
          error: (_, _) => ErrorStateView(
            title: ref.t('d_err_orgs'),
            onRetry: () => ref.invalidate(orgsProvider),
          ),
          data: (orgs) {
            if (_createdRider != null) {
              return _buildOrgVerifyStep(context, _createdRider!);
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                Gap.screen,
                Gap.s8,
                Gap.screen,
                Gap.s32,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      ref.t('d_signup_intro'),
                      style: AppText.body(context).copyWith(color: M.secondary),
                    ),
                    const SizedBox(height: Gap.s24),
                    _section(ref.t('d_about_you'), [
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: ref.t('d_full_name'),
                          hintText: 'Ravi Kumar',
                        ),
                        validator: (v) => (v == null || v.trim().length < 2)
                            ? ref.t('d_enter_name')
                            : null,
                      ),
                      fieldGap,
                      DropdownButtonFormField<String>(
                        initialValue: _gender,
                        decoration: InputDecoration(
                          labelText: ref.t('d_gender_optional'),
                        ),
                        items: [
                          DropdownMenuItem(
                              value: 'Male', child: Text(ref.t('d_male'))),
                          DropdownMenuItem(
                              value: 'Female', child: Text(ref.t('d_female'))),
                          DropdownMenuItem(
                              value: 'Prefer not to say',
                              child: Text(ref.t('d_prefer_not'))),
                        ],
                        onChanged: (v) => setState(() => _gender = v),
                      ),
                      fieldGap,
                      DropdownButtonFormField<int>(
                        initialValue: _selectedOrgId,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: ref.t('d_college_office'),
                        ),
                        items: orgs
                            .map((o) => DropdownMenuItem(
                                  value: o.id,
                                  child: Text(
                                    o.name,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ))
                            .toList(),
                        onChanged: (v) => setState(() => _selectedOrgId = v),
                        validator: (v) =>
                            v == null ? ref.t('d_select_org') : null,
                      ),
                    ]),
                    _section(ref.t('d_vehicle'), [
                      SegmentedButton<VehicleType>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(
                            value: VehicleType.none,
                            label: Text(ref.t('d_vehicle_none'),
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                            icon: const Icon(Icons.directions_walk_rounded),
                          ),
                          ButtonSegment(
                            value: VehicleType.bike,
                            label: Text(ref.t('d_vehicle_bike'),
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                            icon: const Icon(Icons.two_wheeler_rounded),
                          ),
                          ButtonSegment(
                            value: VehicleType.car,
                            label: Text(ref.t('d_vehicle_car'),
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                            icon: const Icon(Icons.directions_car_rounded),
                          ),
                        ],
                        selected: {_vehicle},
                        onSelectionChanged: (s) => _onVehicleChanged(s.first),
                      ),
                      AnimatedSize(
                        duration: Motion.medium,
                        curve: Motion.curve,
                        alignment: Alignment.topCenter,
                        child: _vehicle == VehicleType.none
                            ? const SizedBox(width: double.infinity)
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  fieldGap,
                                  TextFormField(
                                    controller: _mileageController,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      labelText: ref.t('d_mileage'),
                                      suffixText: ref.t('d_kmpl'),
                                    ),
                                    validator: (v) {
                                      final val = double.tryParse(v ?? '');
                                      if (val == null || val <= 0) {
                                        return _t('d_err_mileage');
                                      }
                                      return null;
                                    },
                                  ),
                                  fieldGap,
                                  TextFormField(
                                    controller: _upiController,
                                    decoration: InputDecoration(
                                      labelText: ref.t('d_upi_fuel_split'),
                                      hintText: 'ravi@okaxis',
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ]),
                    _section(ref.t('d_referral'), [
                      TextFormField(
                        controller: _referralController,
                        textCapitalization: TextCapitalization.characters,
                        decoration: InputDecoration(
                          labelText: ref.t('d_referral_optional'),
                          hintText: 'RAVI42',
                        ),
                      ),
                    ]),
                    if (_error != null) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.error_outline_rounded,
                              size: 16, color: M.danger),
                          const SizedBox(width: Gap.s8),
                          Expanded(
                            child: Text(
                              _error!,
                              style: AppText.label(context)
                                  .copyWith(color: M.danger),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: Gap.s16),
                    ],
                    PrimaryButton(
                      label: ref.t('d_create_account'),
                      loading: _submitting,
                      onPressed: _createAccount,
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
      padding: const EdgeInsets.fromLTRB(
        Gap.screen,
        Gap.s8,
        Gap.screen,
        Gap.s16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        ref.t('d_welcome_name', {'name': rider.name}),
                        style: AppText.title(context).copyWith(color: M.ink),
                      ),
                    ),
                    if (rider.orgVerified)
                      StatusChip(
                        ref.t('d_verified'),
                        color: M.primaryInk,
                        icon: Icons.verified_rounded,
                      ),
                  ],
                ),
                const SizedBox(height: Gap.s8),
                Text(
                  ref.t('d_verify_org_body'),
                  style: AppText.body(context).copyWith(color: M.secondary),
                ),
                const SizedBox(height: Gap.s16),
                TextField(
                  controller: _orgEmailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: ref.t('d_org_email'),
                    hintText: 'ravi@cmrtc.ac.in',
                  ),
                ),
                const SizedBox(height: Gap.s12),
                SecondaryButton(
                  label: rider.orgVerified
                      ? ref.t('d_verified')
                      : (_verifyingEmail
                          ? ref.t('d_verifying')
                          : ref.t('d_verify_email')),
                  icon: rider.orgVerified ? Icons.check_rounded : null,
                  onPressed: _verifyingEmail || rider.orgVerified
                      ? null
                      : _verifyOrgEmail,
                ),
              ],
            ),
          ),
          const Spacer(),
          PrimaryButton(
            label: ref.t('d_continue_poolup'),
            onPressed: () => context.go('/home'),
          ),
        ],
      ),
    );
  }
}
