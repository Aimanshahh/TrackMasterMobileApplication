import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/constants/api_constants.dart';
import 'package:track_master/providers/location_provider.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';

/// "ETA destination" bottom sheet — matches the reference design:
/// header + 3 stacked option rows (Enter address / Tap map / My location).
class EtaDestinationBottomSheet extends StatelessWidget {
  const EtaDestinationBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: Spacing.hv(5.0, 3.0),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: Spacing.radiusOnly(topLeft: 6.0, topRight: 6.0),
        boxShadow: [
          BoxShadow(
            color: AppColors.kBlack.withValues(alpha: 0.12),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'ETA destination',
                  style: TextStyle(
                    fontSize: Spacing.font(2.2),
                    fontWeight: FontWeight.bold,
                    color: AppColors.kBlack,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Icon(
                  Icons.close_rounded,
                  color: AppColors.kSubtitleColor,
                  size: Spacing.font(2.4),
                ),
              ),
            ],
          ),
          Spacing.y(0.5),
          Text(
            'Choose where this vehicle is going.',
            style: TextStyle(
              fontSize: Spacing.font(1.4),
              fontWeight: FontWeight.w500,
              color: AppColors.kSubtitleColor,
            ),
          ),
          Spacing.y(3.0),

          _EtaOptionTile(
            icon: Icons.search_rounded,
            title: 'Enter address',
            subtitle: 'Search destination',
            onTap: () async {
              final navigator = Navigator.of(context);
              final locationProvider = context.read<LocationProvider>();
              navigator.pop();
              final _AddressSuggestion? suggestion =
                  await showDialog<_AddressSuggestion>(
                context: navigator.context,
                builder: (_) => const _AddressDialog(),
              );
              if (suggestion != null && navigator.mounted) {
                await locationProvider.startRouteToPoint(
                  navigator.context,
                  suggestion.location,
                );
              }
            },
          ),
          Spacing.y(1.5),
          _EtaOptionTile(
            icon: Icons.location_pin,
            title: 'Tap map',
            subtitle: 'Drag then select',
            onTap: () {
              Navigator.of(context).pop();
              context.read<LocationProvider>().enterTapMapSelectionMode(
                    purpose: TapMapPurpose.etaDestination,
                  );
            },
          ),
          Spacing.y(1.5),
          _EtaOptionTile(
            icon: Icons.my_location_rounded,
            title: 'My location',
            subtitle: 'Vehicle to me',
            onTap: () {
              Navigator.of(context).pop();
              context.read<LocationProvider>().startPhoneToVehicleRoute(context);
            },
          ),
          Spacing.y(1.0),
        ],
      ),
    );
  }
}

class _AddressSuggestion {
  const _AddressSuggestion({required this.label, required this.location});

  final String label;
  final LatLng location;
}

class _AddressDialog extends StatefulWidget {
  const _AddressDialog();

  @override
  State<_AddressDialog> createState() => _AddressDialogState();
}

class _AddressDialogState extends State<_AddressDialog> {
  final TextEditingController _controller = TextEditingController();
  final Dio _dio = Dio();
  Timer? _debounce;
  List<_AddressSuggestion> _suggestions = [];
  bool _isSearching = false;
  int _requestNumber = 0;

  void _onAddressChanged(String value) {
    _debounce?.cancel();
    final query = value.trim();
    if (query.length < 3) {
      setState(() {
        _suggestions = [];
        _isSearching = false;
      });
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 350), () {
      _searchAddresses(query);
    });
  }

  Future<void> _searchAddresses(String query) async {
    final int requestNumber = ++_requestNumber;
    setState(() => _isSearching = true);

    try {
      final response = await _dio.get(
        ApiConstants.addressSearchBaseUrl,
        queryParameters: {
          'q': query,
          'format': 'jsonv2',
          'limit': 5,
          'addressdetails': 1,
        },
        options: Options(
          headers: {'User-Agent': 'TrackMaster/1.0'},
        ),
      );

      if (!mounted || requestNumber != _requestNumber) return;
      final results = response.data is List ? response.data as List : const [];
      final suggestions = <_AddressSuggestion>[];
      for (final result in results) {
        final latitude = double.tryParse(result['lat']?.toString() ?? '');
        final longitude = double.tryParse(result['lon']?.toString() ?? '');
        final displayName = result['display_name']?.toString();
        if (latitude != null && longitude != null && displayName != null) {
          suggestions.add(
            _AddressSuggestion(
              label: displayName,
              location: LatLng(latitude, longitude),
            ),
          );
        }
      }
      setState(() {
        _suggestions = suggestions;
        _isSearching = false;
      });
    } catch (_) {
      if (!mounted || requestNumber != _requestNumber) return;
      setState(() {
        _suggestions = [];
        _isSearching = false;
      });
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _dio.close();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.kWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: AppColors.kLightRedBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.route_rounded,
                        color: AppColors.kPrimary),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Choose destination',
                      style: TextStyle(
                        color: AppColors.kBlack,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                    color: AppColors.kSubtitleColor,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _controller,
                autofocus: true,
                onChanged: _onAddressChanged,
                textInputAction: TextInputAction.search,
                style: const TextStyle(color: AppColors.kBlack),
                decoration: InputDecoration(
                  hintText: 'Search an address or landmark',
                  prefixIcon: const Icon(Icons.search_rounded,
                      color: AppColors.kPrimary),
                  suffixIcon: _isSearching
                      ? const Padding(
                          padding: EdgeInsets.all(13),
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.kPrimary,
                            ),
                          ),
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.kLightRedHighlight,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.kTrackRed),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                        color: AppColors.kPrimary, width: 1.5),
                  ),
                ),
              ),
              if (_suggestions.isNotEmpty) ...[
                const SizedBox(height: 8),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _suggestions.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1, color: AppColors.kTrackRed),
                    itemBuilder: (context, index) {
                      final suggestion = _suggestions[index];
                      return ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                        leading: const Icon(Icons.location_on_outlined,
                            color: AppColors.kPrimary),
                        title: Text(
                          suggestion.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.kBlack,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onTap: () => Navigator.of(context).pop(suggestion),
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.kPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EtaOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _EtaOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ZoomTapWidget(
      onTap: onTap,
      child: Container(
        padding: Spacing.hv(3.0, 1.6),
        decoration: BoxDecoration(
          color: AppColors.kLightGreyBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.kLighterGreyBorderColor.withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          children: [
            Container(
              height: SizeConfig.s(8.5),
              width: SizeConfig.s(8.5),
              decoration: BoxDecoration(
                color: AppColors.kPrimary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(icon, color: AppColors.kPrimary, size: Spacing.font(2.0)),
              ),
            ),
            Spacing.x(3.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: Spacing.font(1.6),
                      fontWeight: FontWeight.bold,
                      color: AppColors.kBlack,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: Spacing.font(1.3),
                      fontWeight: FontWeight.w500,
                      color: AppColors.kSubtitleColor,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: AppColors.kSubtitleColor),
          ],
        ),
      ),
    );
  }
}