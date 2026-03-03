import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:philippines_rpcmb/philippines_rpcmb.dart';

import '../core/themes/app_theme.dart';
import '../widgets/app_widgets.dart';
import '../widgets/wave_header.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static const int _defaultTrialMonths = 3;
  static const double _defaultCommissionRate = 0.05;

  final _ownerNameController = TextEditingController();
  final _stationNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _contactNumberController = TextEditingController();
  final _contactNumber2Controller = TextEditingController();
  final _contactNumber3Controller = TextEditingController();
  final _streetController = TextEditingController();
  final _landmarkController = TextEditingController();
  final _purifiedPriceController = TextEditingController();
  final _mineralPriceController = TextEditingController();
  final _alkalinePriceController = TextEditingController();
  final _newContainerPriceController = TextEditingController();
  final _deliveryFeeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  Region? _selectedRegion;
  Province? _selectedProvince;
  Municipality? _selectedMunicipality;
  String? _selectedBarangay;
  String? _selectedSimNetwork;
  String? _selectedSimNetwork2;
  String? _selectedSimNetwork3;
  TimeOfDay? _opensAt;
  TimeOfDay? _closesAt;
  final Set<String> _selectedDays = {};
  bool _isSubmitting = false;

  static const List<String> _weekDays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _simNetworks = ['Smart', 'Globe', 'TM', 'Others'];

  @override
  void dispose() {
    _ownerNameController.dispose();
    _stationNameController.dispose();
    _emailController.dispose();
    _contactNumberController.dispose();
    _contactNumber2Controller.dispose();
    _contactNumber3Controller.dispose();
    _streetController.dispose();
    _landmarkController.dispose();
    _purifiedPriceController.dispose();
    _mineralPriceController.dispose();
    _alkalinePriceController.dispose();
    _newContainerPriceController.dispose();
    _deliveryFeeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  DateTime _addMonths(DateTime source, int months) {
    var year = source.year;
    var month = source.month + months;

    while (month > 12) {
      year += 1;
      month -= 12;
    }

    final nextMonth = month == 12 ? 1 : month + 1;
    final nextMonthYear = month == 12 ? year + 1 : year;
    final maxDay = DateTime(nextMonthYear, nextMonth, 0).day;
    final day = source.day > maxDay ? maxDay : source.day;

    return DateTime(
      year,
      month,
      day,
      source.hour,
      source.minute,
      source.second,
      source.millisecond,
      source.microsecond,
    );
  }

  Future<void> _submitRegistration() async {
    final ownerName = _ownerNameController.text.trim();
    final stationName = _stationNameController.text.trim();
    final email = _emailController.text.trim();
    final contactNumber = _contactNumberController.text.trim();
    final contactNumber2 = _contactNumber2Controller.text.trim();
    final contactNumber3 = _contactNumber3Controller.text.trim();
    final simNetwork = _selectedSimNetwork;
    final simNetwork2 = _selectedSimNetwork2;
    final simNetwork3 = _selectedSimNetwork3;
    final street = _streetController.text.trim();
    final barangay = _selectedBarangay;
    final municipality = _selectedMunicipality?.name;
    final province = _selectedProvince?.name;
    final region = _selectedRegion?.regionName;
    final landmark = _landmarkController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (ownerName.isEmpty ||
        stationName.isEmpty ||
        email.isEmpty ||
        contactNumber.isEmpty ||
        simNetwork == null ||
        street.isEmpty ||
        barangay == null ||
        municipality == null ||
        province == null ||
        _selectedRegion == null ||
        _opensAt == null ||
        _closesAt == null ||
        _selectedDays.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      _showMessage('Please complete all required fields.');
      return;
    }

    if (password.length < 6) {
      _showMessage('Password must be at least 6 characters.');
      return;
    }

    if (password != confirmPassword) {
      _showMessage('Passwords do not match.');
      return;
    }

    if (contactNumber2.isNotEmpty && simNetwork2 == null) {
      _showMessage('Please select a SIM network for Contact Number 2.');
      return;
    }

    if (contactNumber3.isNotEmpty && simNetwork3 == null) {
      _showMessage('Please select a SIM network for Contact Number 3.');
      return;
    }

    final contacts = <Map<String, String>>[
      {'number': contactNumber, 'network': simNetwork},
    ];
    if (contactNumber2.isNotEmpty && simNetwork2 != null) {
      contacts.add({'number': contactNumber2, 'network': simNetwork2});
    }
    if (contactNumber3.isNotEmpty && simNetwork3 != null) {
      contacts.add({'number': contactNumber3, 'network': simNetwork3});
    }

    final contactNumbers = contacts
        .map((contact) => contact['number']!)
        .toList(growable: false);

    final opensAtText = _opensAt!.format(context);
    final closesAtText = _closesAt!.format(context);

    setState(() => _isSubmitting = true);

    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      final uid = credential.user!.uid;
      final trialStartsAtDate = DateTime.now();
      final trialEndsAtDate = _addMonths(
        trialStartsAtDate,
        _defaultTrialMonths,
      );
      final trialStartsAt = Timestamp.fromDate(trialStartsAtDate);
      final trialEndsAt = Timestamp.fromDate(trialEndsAtDate);

      await FirebaseFirestore.instance
          .collection('station_applications')
          .doc(uid)
          .set({
            'uid': uid,
            'email': email,
            'role': 'owner',
            'accountType': 'water_station_owner',
            'isOnline': false,
            'ownerName': ownerName,
            'stationName': stationName,
            'contactNumber': contactNumber,
            'contactNetwork': simNetwork,
            'simNetwork': simNetwork,
            'contactNumbers': contactNumbers,
            'contacts': contacts,
            'status': 'in_review',
            'submittedAt': FieldValue.serverTimestamp(),
            'trialMonths': _defaultTrialMonths,
            'freeTrialMonths': _defaultTrialMonths,
            'commissionRate': _defaultCommissionRate,
            'trialStartsAt': trialStartsAt,
            'trialEndsAt': trialEndsAt,
            'freeTrialEndsAt': trialEndsAt,
            'billingStatus': 'trial_active',
            'billing': {
              'status': 'trial_active',
              'trialMonths': _defaultTrialMonths,
              'commissionRate': _defaultCommissionRate,
              'trialStartsAt': trialStartsAt,
              'trialEndsAt': trialEndsAt,
            },
            'operationalHours': {
              'opensAt': opensAtText,
              'closesAt': closesAtText,
              'availableDays': _selectedDays.toList()..sort(),
            },
            'location': {
              'street': street,
              'barangay': barangay,
              'municipality': municipality,
              'province': province,
              'region': region,
              'landmark': landmark,
            },
            'prices': {
              'purifiedWater': _purifiedPriceController.text.trim(),
              'mineralWater': _mineralPriceController.text.trim(),
              'alkalineWater': _alkalinePriceController.text.trim(),
              'newContainer': _newContainerPriceController.text.trim(),
              'deliveryFee': _deliveryFeeController.text.trim(),
            },
          });

      await FirebaseAuth.instance.signOut();

      if (!mounted) {
        return;
      }

      _showMessage('Application submitted. Your station is now in review.');
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
    } on FirebaseAuthException catch (error) {
      _showMessage(error.message ?? 'Registration failed.');
    } catch (_) {
      _showMessage('Something went wrong. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _selectTime(BuildContext context, bool isOpensAt) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryBlue,
              onPrimary: Colors.white,
              onSurface: AppColors.textDark,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isOpensAt) {
          _opensAt = picked;
        } else {
          _closesAt = picked;
        }
      });
    }
  }

  void _toggleDay(String day) {
    setState(() {
      if (_selectedDays.contains(day)) {
        _selectedDays.remove(day);
      } else {
        _selectedDays.add(day);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: SafeArea(
            top: false,
            bottom: true,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WaveHeader(
                    height: 260,
                    useWave: true,
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: MediaQuery.of(context).padding.top + 20,
                      ),
                      child: Column(
                        children: [
                          Center(
                            child: Text(
                              'AquaHatid',
                              style: AppTextStyles.headerTitle.copyWith(
                                fontSize: 46,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -1,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Center(
                            child: Text(
                              'OWNER PORTAL',
                              style: AppTextStyles.headerSubtitle.copyWith(
                                fontSize: 16,
                                letterSpacing: 1.8,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Station Registration',
                          style: AppTextStyles.title.copyWith(fontSize: 34),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Setup your business profile',
                          style: AppTextStyles.subtitle.copyWith(fontSize: 14),
                        ),
                        const SizedBox(height: 14),
                        _sectionLabel('OWNER & STATION NAME'),
                        const SizedBox(height: 8),
                        CustomTextField(
                          hintText: 'Owner Full Name',
                          controller: _ownerNameController,
                        ),
                        const SizedBox(height: 10),
                        CustomTextField(
                          hintText: 'Water Station Name',
                          controller: _stationNameController,
                        ),
                        const SizedBox(height: 10),
                        CustomTextField(
                          hintText: 'Business Email',
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 10),
                        CustomTextField(
                          hintText: 'Contact Number',
                          controller: _contactNumberController,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedSimNetwork,
                          icon: const Icon(Icons.keyboard_arrow_down_rounded),
                          style: AppTextStyles.inputText,
                          decoration: AppComponentStyles.inputDecoration(
                            hintText: 'Select SIM Network',
                          ),
                          dropdownColor: Colors.white,
                          isExpanded: true,
                          items: _simNetworks
                              .map(
                                (network) => DropdownMenuItem<String>(
                                  value: network,
                                  child: Text(network),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedSimNetwork = value;
                            });
                          },
                        ),
                        const SizedBox(height: 10),
                        CustomTextField(
                          hintText: 'Contact Number 2 (Optional)',
                          controller: _contactNumber2Controller,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedSimNetwork2,
                          icon: const Icon(Icons.keyboard_arrow_down_rounded),
                          style: AppTextStyles.inputText,
                          decoration: AppComponentStyles.inputDecoration(
                            hintText: 'Select SIM Network 2 (Optional)',
                          ),
                          dropdownColor: Colors.white,
                          isExpanded: true,
                          items: _simNetworks
                              .map(
                                (network) => DropdownMenuItem<String>(
                                  value: network,
                                  child: Text(network),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedSimNetwork2 = value;
                            });
                          },
                        ),
                        const SizedBox(height: 10),
                        CustomTextField(
                          hintText: 'Contact Number 3 (Optional)',
                          controller: _contactNumber3Controller,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedSimNetwork3,
                          icon: const Icon(Icons.keyboard_arrow_down_rounded),
                          style: AppTextStyles.inputText,
                          decoration: AppComponentStyles.inputDecoration(
                            hintText: 'Select SIM Network 3 (Optional)',
                          ),
                          dropdownColor: Colors.white,
                          isExpanded: true,
                          items: _simNetworks
                              .map(
                                (network) => DropdownMenuItem<String>(
                                  value: network,
                                  child: Text(network),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedSimNetwork3 = value;
                            });
                          },
                        ),
                        const SizedBox(height: 10),
                        CustomTextField(
                          hintText: 'Password',
                          controller: _passwordController,
                          obscureText: true,
                        ),
                        const SizedBox(height: 10),
                        CustomTextField(
                          hintText: 'Confirm Password',
                          controller: _confirmPasswordController,
                          obscureText: true,
                        ),
                        const SizedBox(height: 14),
                        _sectionLabel('OPERATIONAL HOURS'),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _timeField(
                                label: 'OPENS AT',
                                time: _opensAt,
                                onTap: () => _selectTime(context, true),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _timeField(
                                label: 'CLOSES AT',
                                time: _closesAt,
                                onTap: () => _selectTime(context, false),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'AVAILABLE DAYS',
                          style: AppTextStyles.subtitle.copyWith(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textGrey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _weekDays
                              .map(
                                (day) => ChoiceChip(
                                  label: Text(
                                    day,
                                    style: AppTextStyles.subtitle.copyWith(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: _selectedDays.contains(day)
                                          ? AppColors.primaryBlue
                                          : AppColors.textGrey,
                                    ),
                                  ),
                                  selected: _selectedDays.contains(day),
                                  onSelected: (_) => _toggleDay(day),
                                  backgroundColor: AppColors.inputBackground,
                                  selectedColor: AppColors.primaryBlue
                                      .withValues(alpha: 0.14),
                                  side: BorderSide(
                                    color: _selectedDays.contains(day)
                                        ? AppColors.primaryBlue
                                        : Colors.transparent,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 14),
                        _sectionLabel('STATION LOCATION'),
                        const SizedBox(height: 8),
                        CustomTextField(
                          hintText: 'Street / Building No.',
                          controller: _streetController,
                        ),
                        const SizedBox(height: 10),
                        _regionDropdown(),
                        const SizedBox(height: 10),
                        _provinceDropdown(),
                        const SizedBox(height: 10),
                        _municipalityDropdown(),
                        const SizedBox(height: 10),
                        _barangayDropdown(),
                        const SizedBox(height: 10),
                        CustomTextField(
                          hintText: 'Station Legend / Nearby Landmark',
                          prefixIcon: Icons.edit_rounded,
                          controller: _landmarkController,
                          maxLines: 2,
                        ),
                        const SizedBox(height: 14),
                        _sectionLabel('PRICE LIST'),
                        const SizedBox(height: 8),
                        CustomTextField(
                          hintText: 'Purified Water Price',
                          prefixIcon: Icons.payments_outlined,
                          controller: _purifiedPriceController,
                          keyboardType: TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                        const SizedBox(height: 10),
                        CustomTextField(
                          hintText: 'Mineral Water Price',
                          prefixIcon: Icons.payments_outlined,
                          controller: _mineralPriceController,
                          keyboardType: TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                        const SizedBox(height: 10),
                        CustomTextField(
                          hintText: 'Alkaline Water Price',
                          prefixIcon: Icons.payments_outlined,
                          controller: _alkalinePriceController,
                          keyboardType: TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                        const SizedBox(height: 10),
                        CustomTextField(
                          hintText: 'New Container Price',
                          prefixIcon: Icons.payments_outlined,
                          controller: _newContainerPriceController,
                          keyboardType: TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                        const SizedBox(height: 10),
                        CustomTextField(
                          hintText: 'Delivery Fee',
                          prefixIcon: Icons.local_shipping_outlined,
                          controller: _deliveryFeeController,
                          keyboardType: TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                        const SizedBox(height: 16),
                        PrimaryButton(
                          text: _isSubmitting
                              ? 'Submitting...'
                              : 'Complete Setup',
                          onPressed: _isSubmitting
                              ? () {}
                              : _submitRegistration,
                        ),
                        const SizedBox(height: 18),
                        Center(
                          child: Wrap(
                            children: [
                              Text(
                                'Already a partner? ',
                                style: AppTextStyles.subtitle.copyWith(
                                  fontSize: 14,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                      builder: (_) => const LoginScreen(),
                                    ),
                                  );
                                },
                                child: Text(
                                  'Sign In',
                                  style: AppTextStyles.linkText.copyWith(
                                    fontSize: 14,
                                    color: AppColors.primaryBlue,
                                    decorationColor: AppColors.primaryBlue,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: AppTextStyles.subtitle.copyWith(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.9,
        color: AppColors.primaryBlue,
      ),
    );
  }

  Widget _timeField({
    required String label,
    TimeOfDay? time,
    required VoidCallback onTap,
  }) {
    final timeString = time?.format(context) ?? '--:-- --';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.subtitle.copyWith(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: AppColors.textGrey,
          ),
        ),
        const SizedBox(height: 6),
        CustomTextField(
          hintText: timeString,
          suffixIcon: Icons.access_time,
          readOnly: true,
          onTap: onTap,
        ),
      ],
    );
  }

  Widget _regionDropdown() {
    return DropdownButtonFormField<Region>(
      initialValue: _selectedRegion,
      icon: const Icon(Icons.keyboard_arrow_down_rounded),
      style: AppTextStyles.inputText,
      decoration: AppComponentStyles.inputDecoration(hintText: 'Select Region'),
      dropdownColor: Colors.white,
      isExpanded: true,
      items: philippineRegions
          .map(
            (region) => DropdownMenuItem<Region>(
              value: region,
              child: Text(region.regionName),
            ),
          )
          .toList(),
      onChanged: (value) {
        setState(() {
          _selectedRegion = value;
          _selectedProvince = null;
          _selectedMunicipality = null;
          _selectedBarangay = null;
        });
      },
    );
  }

  Widget _provinceDropdown() {
    final provinces = _selectedRegion?.provinces ?? <Province>[];

    return DropdownButtonFormField<Province>(
      initialValue: _selectedProvince,
      icon: const Icon(Icons.keyboard_arrow_down_rounded),
      style: AppTextStyles.inputText,
      decoration: AppComponentStyles.inputDecoration(
        hintText: 'Select Province',
      ),
      dropdownColor: Colors.white,
      isExpanded: true,
      items: provinces
          .map(
            (province) => DropdownMenuItem<Province>(
              value: province,
              child: Text(province.name),
            ),
          )
          .toList(),
      onChanged: _selectedRegion == null
          ? null
          : (value) {
              setState(() {
                _selectedProvince = value;
                _selectedMunicipality = null;
                _selectedBarangay = null;
              });
            },
    );
  }

  Widget _municipalityDropdown() {
    final municipalities =
        _selectedProvince?.municipalities ?? <Municipality>[];

    return DropdownButtonFormField<Municipality>(
      initialValue: _selectedMunicipality,
      icon: const Icon(Icons.keyboard_arrow_down_rounded),
      style: AppTextStyles.inputText,
      decoration: AppComponentStyles.inputDecoration(
        hintText: 'Select Municipality',
      ),
      dropdownColor: Colors.white,
      isExpanded: true,
      items: municipalities
          .map(
            (municipality) => DropdownMenuItem<Municipality>(
              value: municipality,
              child: Text(municipality.name),
            ),
          )
          .toList(),
      onChanged: _selectedProvince == null
          ? null
          : (value) {
              setState(() {
                _selectedMunicipality = value;
                _selectedBarangay = null;
              });
            },
    );
  }

  Widget _barangayDropdown() {
    final barangays = _selectedMunicipality?.barangays ?? <String>[];

    return DropdownButtonFormField<String>(
      initialValue: _selectedBarangay,
      icon: const Icon(Icons.keyboard_arrow_down_rounded),
      style: AppTextStyles.inputText,
      decoration: AppComponentStyles.inputDecoration(
        hintText: 'Select Barangay',
      ),
      dropdownColor: Colors.white,
      isExpanded: true,
      items: barangays
          .map(
            (barangay) => DropdownMenuItem<String>(
              value: barangay,
              child: Text(barangay),
            ),
          )
          .toList(),
      onChanged: _selectedMunicipality == null
          ? null
          : (value) {
              setState(() {
                _selectedBarangay = value;
              });
            },
    );
  }
}
