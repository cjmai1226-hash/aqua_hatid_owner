import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:philippines_rpcmb/philippines_rpcmb.dart';

import '../core/themes/app_theme.dart';
import '../widgets/app_widgets.dart';

class WaterStationProfileScreen extends StatefulWidget {
  const WaterStationProfileScreen({super.key});

  @override
  State<WaterStationProfileScreen> createState() =>
      _WaterStationProfileScreenState();
}

class _WaterStationProfileScreenState extends State<WaterStationProfileScreen> {
  final _ownerController = TextEditingController(text: 'Juan Dela Cruz');
  final _stationController = TextEditingController(text: 'Cagayan Pure Water');
  final _contactController = TextEditingController(text: '+63 917 123 4567');
  final _contact2Controller = TextEditingController();
  final _contact3Controller = TextEditingController();
  final _streetController = TextEditingController(text: 'Purok 1, Centro');
  final _legendController = TextEditingController(text: 'Near municipal hall');

  TimeOfDay? _opensAt;
  TimeOfDay? _closesAt;
  Region? _selectedRegion;
  Province? _selectedProvince;
  Municipality? _selectedMunicipality;
  String? _selectedBarangay;
  String? _selectedSimNetwork;
  String? _selectedSimNetwork2;
  String? _selectedSimNetwork3;
  bool _isEditing = false;
  bool _isLoading = true;
  bool _isSaving = false;
  final Set<String> _selectedDays = {'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'};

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
  void initState() {
    super.initState();
    _opensAt = const TimeOfDay(hour: 8, minute: 0);
    _closesAt = const TimeOfDay(hour: 18, minute: 0);
    _loadProfile();
  }

  @override
  void dispose() {
    _ownerController.dispose();
    _stationController.dispose();
    _contactController.dispose();
    _contact2Controller.dispose();
    _contact3Controller.dispose();
    _streetController.dispose();
    _legendController.dispose();
    super.dispose();
  }

  Future<void> _selectTime(bool isOpensAt) async {
    if (!_isEditing) return;

    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked == null) return;

    setState(() {
      if (isOpensAt) {
        _opensAt = picked;
      } else {
        _closesAt = picked;
      }
    });
  }

  Future<void> _loadProfile() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      return;
    }

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('station_applications')
          .doc(currentUser.uid)
          .get();

      final data = snapshot.data();
      if (data == null) {
        if (mounted) {
          setState(() => _isLoading = false);
        }
        return;
      }

      final location = (data['location'] as Map<String, dynamic>?) ?? {};
      final operational =
          (data['operationalHours'] as Map<String, dynamic>?) ?? {};
      final contactsRaw = data['contacts'];

      final contacts = <Map<String, String>>[];
      if (contactsRaw is List) {
        for (final item in contactsRaw) {
          if (item is Map) {
            final number = (item['number'] ?? '').toString().trim();
            final network = (item['network'] ?? '').toString().trim();
            if (number.isNotEmpty) {
              contacts.add({'number': number, 'network': network});
            }
          }
        }
      }

      if (contacts.isEmpty) {
        final contactNumber = (data['contactNumber'] as String?)?.trim() ?? '';
        final contactNetwork =
            (data['contactNetwork'] ?? data['simNetwork'] ?? '')
                .toString()
                .trim();
        if (contactNumber.isNotEmpty) {
          contacts.add({'number': contactNumber, 'network': contactNetwork});
        }
      }

      final loadedDays = (operational['availableDays'] as List<dynamic>? ?? [])
          .map((value) => value.toString())
          .toSet();

      if (!mounted) {
        return;
      }

      final regionName = location['region'] as String?;
      final provinceName = location['province'] as String?;
      final municipalityName = location['municipality'] as String?;
      final barangayName = location['barangay'] as String?;

      Region? matchedRegion;
      Province? matchedProvince;
      Municipality? matchedMunicipality;
      String? matchedBarangay;

      if (regionName != null) {
        for (final region in philippineRegions) {
          if (region.regionName == regionName) {
            matchedRegion = region;
            break;
          }
        }
      }

      if (matchedRegion != null && provinceName != null) {
        for (final province in matchedRegion.provinces) {
          if (province.name == provinceName) {
            matchedProvince = province;
            break;
          }
        }
      }

      if (matchedProvince != null && municipalityName != null) {
        for (final municipality in matchedProvince.municipalities) {
          if (municipality.name == municipalityName) {
            matchedMunicipality = municipality;
            break;
          }
        }
      }

      if (matchedMunicipality != null && barangayName != null) {
        for (final barangay in matchedMunicipality.barangays) {
          if (barangay == barangayName) {
            matchedBarangay = barangay;
            break;
          }
        }
      }

      setState(() {
        _ownerController.text = (data['ownerName'] as String?) ?? '';
        _stationController.text = (data['stationName'] as String?) ?? '';
        _contactController.text = contacts.isNotEmpty
            ? contacts[0]['number'] ?? ''
            : '';
        _selectedSimNetwork = _normalizeNetwork(
          contacts.isNotEmpty ? contacts[0]['network'] ?? '' : '',
        );
        _contact2Controller.text = contacts.length > 1
            ? contacts[1]['number'] ?? ''
            : '';
        _selectedSimNetwork2 = _normalizeNetwork(
          contacts.length > 1 ? contacts[1]['network'] ?? '' : '',
        );
        _contact3Controller.text = contacts.length > 2
            ? contacts[2]['number'] ?? ''
            : '';
        _selectedSimNetwork3 = _normalizeNetwork(
          contacts.length > 2 ? contacts[2]['network'] ?? '' : '',
        );
        _streetController.text = (location['street'] as String?) ?? '';
        _legendController.text = (location['landmark'] as String?) ?? '';
        _selectedRegion = matchedRegion;
        _selectedProvince = matchedProvince;
        _selectedMunicipality = matchedMunicipality;
        _selectedBarangay = matchedBarangay;
        _opensAt = _parseTime((operational['opensAt'] as String?) ?? '');
        _closesAt = _parseTime((operational['closesAt'] as String?) ?? '');

        if (loadedDays.isNotEmpty) {
          _selectedDays
            ..clear()
            ..addAll(loadedDays);
        }

        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      _showMessage('Failed to load station profile.');
      setState(() => _isLoading = false);
    }
  }

  TimeOfDay? _parseTime(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    final match = RegExp(
      r'^(\d{1,2}):(\d{2})\s*([AaPp][Mm])$',
    ).firstMatch(trimmed);
    if (match == null) {
      return null;
    }

    var hour = int.tryParse(match.group(1)!);
    final minute = int.tryParse(match.group(2)!);
    final period = match.group(3)!.toUpperCase();

    if (hour == null || minute == null) {
      return null;
    }

    if (period == 'PM' && hour != 12) {
      hour += 12;
    }
    if (period == 'AM' && hour == 12) {
      hour = 0;
    }

    return TimeOfDay(hour: hour, minute: minute);
  }

  String? _normalizeNetwork(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    for (final network in _simNetworks) {
      if (network.toLowerCase() == trimmed.toLowerCase()) {
        return network;
      }
    }

    return null;
  }

  Future<void> _saveProfile() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      _showMessage('Please sign in again.');
      return;
    }

    final primaryContact = _contactController.text.trim();
    final secondaryContact = _contact2Controller.text.trim();
    final tertiaryContact = _contact3Controller.text.trim();

    if (_ownerController.text.trim().isEmpty ||
        _stationController.text.trim().isEmpty ||
        primaryContact.isEmpty ||
        _streetController.text.trim().isEmpty ||
        _selectedBarangay == null ||
        _selectedMunicipality == null ||
        _selectedProvince == null ||
        _selectedRegion == null ||
        _opensAt == null ||
        _closesAt == null ||
        _selectedDays.isEmpty) {
      _showMessage('Please complete all required fields.');
      return;
    }

    if (_selectedSimNetwork == null) {
      _showMessage('Please select a SIM network for Contact Number.');
      return;
    }

    if (secondaryContact.isNotEmpty && _selectedSimNetwork2 == null) {
      _showMessage('Please select a SIM network for Contact Number 2.');
      return;
    }

    if (tertiaryContact.isNotEmpty && _selectedSimNetwork3 == null) {
      _showMessage('Please select a SIM network for Contact Number 3.');
      return;
    }

    if (secondaryContact.isEmpty && _selectedSimNetwork2 != null) {
      _showMessage('Please enter Contact Number 2.');
      return;
    }

    if (tertiaryContact.isEmpty && _selectedSimNetwork3 != null) {
      _showMessage('Please enter Contact Number 3.');
      return;
    }

    final contacts = <Map<String, String>>[
      {'number': primaryContact, 'network': _selectedSimNetwork!},
    ];

    if (secondaryContact.isNotEmpty && _selectedSimNetwork2 != null) {
      contacts.add({
        'number': secondaryContact,
        'network': _selectedSimNetwork2!,
      });
    }

    if (tertiaryContact.isNotEmpty && _selectedSimNetwork3 != null) {
      contacts.add({
        'number': tertiaryContact,
        'network': _selectedSimNetwork3!,
      });
    }

    final contactNumbers = contacts
        .map((contact) => contact['number']!)
        .toList(growable: false);

    setState(() => _isSaving = true);

    try {
      await FirebaseFirestore.instance
          .collection('station_applications')
          .doc(currentUser.uid)
          .set({
            'ownerName': _ownerController.text.trim(),
            'stationName': _stationController.text.trim(),
            'contactNumber': primaryContact,
            'contactNetwork': _selectedSimNetwork,
            'simNetwork': _selectedSimNetwork,
            'contactNumbers': contactNumbers,
            'contacts': contacts,
            'operationalHours': {
              'opensAt': _opensAt!.format(context),
              'closesAt': _closesAt!.format(context),
              'availableDays': _selectedDays.toList()..sort(),
            },
            'location': {
              'street': _streetController.text.trim(),
              'barangay': _selectedBarangay,
              'municipality': _selectedMunicipality!.name,
              'province': _selectedProvince!.name,
              'region': _selectedRegion!.regionName,
              'landmark': _legendController.text.trim(),
            },
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));

      if (!mounted) {
        return;
      }

      setState(() => _isEditing = false);
      _showMessage('Station profile updated.');
    } catch (_) {
      if (!mounted) {
        return;
      }
      _showMessage('Failed to save profile. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _onEditAction() async {
    if (_isSaving) {
      return;
    }

    if (!_isEditing) {
      setState(() => _isEditing = true);
      return;
    }

    await _saveProfile();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _toggleDay(String day) {
    if (!_isEditing) return;
    setState(() {
      if (_selectedDays.contains(day)) {
        _selectedDays.remove(day);
      } else {
        _selectedDays.add(day);
      }
    });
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
    required TimeOfDay? value,
    required VoidCallback onTap,
  }) {
    final displayValue = value?.format(context) ?? '--:-- --';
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
          hintText: displayValue,
          suffixIcon: Icons.access_time,
          readOnly: true,
          onTap: onTap,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.backgroundWhite,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primaryBlue),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GradientPageHeader(
              title: 'Water Station Profile',
              subtitle: 'Manage station information',
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              trailing: Container(
                width: 40,
                height: 40,
                decoration: AppComponentStyles.headerGlassDecoration(),
                child: IconButton(
                  onPressed: _onEditAction,
                  icon: Icon(
                    _isSaving
                        ? Icons.hourglass_top_rounded
                        : _isEditing
                        ? Icons.check_rounded
                        : Icons.edit_outlined,
                    size: 20,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  10,
                  20,
                  MediaQuery.of(context).padding.bottom + 30,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionLabel('OWNER & STATION NAME'),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: AppComponentStyles.elevatedCardDecoration(
                        radius: 16,
                      ),
                      child: Column(
                        children: [
                          CustomTextField(
                            hintText: 'Owner Full Name',
                            controller: _ownerController,
                            readOnly: !_isEditing,
                          ),
                          const SizedBox(height: 10),
                          CustomTextField(
                            hintText: 'Water Station Name',
                            controller: _stationController,
                            readOnly: !_isEditing,
                          ),
                          const SizedBox(height: 10),
                          CustomTextField(
                            hintText: 'Contact Number',
                            controller: _contactController,
                            keyboardType: TextInputType.phone,
                            readOnly: !_isEditing,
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
                            onChanged: !_isEditing
                                ? null
                                : (value) {
                                    setState(() {
                                      _selectedSimNetwork = value;
                                    });
                                  },
                          ),
                          const SizedBox(height: 10),
                          CustomTextField(
                            hintText: 'Contact Number 2 (Optional)',
                            controller: _contact2Controller,
                            keyboardType: TextInputType.phone,
                            readOnly: !_isEditing,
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
                            onChanged: !_isEditing
                                ? null
                                : (value) {
                                    setState(() {
                                      _selectedSimNetwork2 = value;
                                    });
                                  },
                          ),
                          const SizedBox(height: 10),
                          CustomTextField(
                            hintText: 'Contact Number 3 (Optional)',
                            controller: _contact3Controller,
                            keyboardType: TextInputType.phone,
                            readOnly: !_isEditing,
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
                            onChanged: !_isEditing
                                ? null
                                : (value) {
                                    setState(() {
                                      _selectedSimNetwork3 = value;
                                    });
                                  },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _sectionLabel('OPERATIONAL HOURS'),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: AppComponentStyles.elevatedCardDecoration(
                        radius: 16,
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _timeField(
                                  label: 'OPENS AT',
                                  value: _opensAt,
                                  onTap: () => _selectTime(true),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _timeField(
                                  label: 'CLOSES AT',
                                  value: _closesAt,
                                  onTap: () => _selectTime(false),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _weekDays
                                .map(
                                  (day) => ChoiceChip(
                                    label: Text(day),
                                    selected: _selectedDays.contains(day),
                                    onSelected: _isEditing
                                        ? (_) => _toggleDay(day)
                                        : null,
                                    backgroundColor: AppColors.inputBackground,
                                    selectedColor: AppColors.primaryBlue
                                        .withValues(alpha: 0.14),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _sectionLabel('STATION LOCATION'),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: AppComponentStyles.elevatedCardDecoration(
                        radius: 16,
                      ),
                      child: Column(
                        children: [
                          CustomTextField(
                            hintText: 'Street / Building No.',
                            controller: _streetController,
                            readOnly: !_isEditing,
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
                            maxLines: 2,
                            controller: _legendController,
                            readOnly: !_isEditing,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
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
      onChanged: !_isEditing
          ? null
          : (value) {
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
      onChanged: !_isEditing || _selectedRegion == null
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
      onChanged: !_isEditing || _selectedProvince == null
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
      onChanged: !_isEditing || _selectedMunicipality == null
          ? null
          : (value) {
              setState(() {
                _selectedBarangay = value;
              });
            },
    );
  }
}
