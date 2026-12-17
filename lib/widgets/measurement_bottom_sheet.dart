import 'dart:ui';
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class MeasurementBottomSheet extends StatefulWidget {
  final double areaM2;
  final double perimeterM;
  final int pointsCount;
  final bool canSave;
  final VoidCallback onSave;
  final VoidCallback onClear;
  final double bottomPadding;
  final bool isDistanceMode;
  final List<double>? segmentLengths;
  
  // Multi-Parcel Support
  final List<String>? parcelNames;
  final int activeParcelIndex;
  final ValueChanged<int>? onSelectParcel;
  final VoidCallback? onAddNewParcel;
  final double totalCombinedAreaM2;

  const MeasurementBottomSheet({
    super.key,
    required this.areaM2,
    required this.perimeterM,
    this.pointsCount = 0,
    required this.canSave,
    required this.onSave,
    required this.onClear,
    this.bottomPadding = 24,
    this.isDistanceMode = false,
    this.segmentLengths,
    this.parcelNames,
    this.activeParcelIndex = 0,
    this.onSelectParcel,
    this.onAddNewParcel,
    this.totalCombinedAreaM2 = 0,
  });

  @override
  State<MeasurementBottomSheet> createState() => _MeasurementBottomSheetState();
}

class _MeasurementBottomSheetState extends State<MeasurementBottomSheet> {
  // Obsidian Slate Dark Palette
  static const Color _neuBg = AppColors.surfaceCard;
  static const Color _neuInputBg = AppColors.surfaceSubtle;
  static const Color _neuDarkShadow = AppColors.borderDark;
  static const Color _neuLightShadow = AppColors.borderDark;
  static const Color _neuCobalt = AppColors.primaryBlue;
  static const Color _neuCobaltDark = AppColors.primaryBlueDark;
  static const Color _neuYellow = AppColors.gold;
  static const Color _neuTextDark = AppColors.textPrimary;
  static const Color _neuTextMuted = AppColors.textMuted;

  static List<BoxShadow> neuExtrudedShadows({double distance = 4, double blur = 10}) {
    return const [
      BoxShadow(
        color: Color(0x33000000),
        offset: Offset(0, 2),
        blurRadius: 8,
      ),
    ];
  }

  bool _isExpanded = false;
  String _selectedUnit = 'ហិកតា (Ha)'; // Default to Hectares (Ha) as requested
  double _pricePerM2 = 80.0;
  final List<String> _units = [
    'ហិកតា (Ha)',
    'អា (Are)',
    'ម៉ែត្រការ៉េ (m²)',
    'ហ្វីតការ៉េ (ft²)',
    'Acres',
  ];

  @override
  Widget build(BuildContext context) {
    final are = widget.areaM2 / 100;
    final ha = widget.areaM2 / 10000;
    final estPrice = (widget.areaM2 * _pricePerM2).round();

    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: const Color(0xC21D222B),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: Colors.white.withOpacity(0.16), width: 1.0),
          ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Multi-Parcel Selector Pills (If multiple parcels exist) ──
          if (widget.parcelNames != null && widget.parcelNames!.length > 1)
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 2),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ...widget.parcelNames!.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final name = entry.value;
                      final isSel = idx == widget.activeParcelIndex;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: GestureDetector(
                          onTap: () => widget.onSelectParcel?.call(idx),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              gradient: isSel
                                  ? const LinearGradient(colors: [_neuCobalt, _neuCobaltDark])
                                  : null,
                              color: isSel ? null : _neuInputBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSel ? Colors.white : Colors.white.withOpacity(0.6),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              name,
                              style: TextStyle(
                                color: isSel ? Colors.white : _neuTextDark,
                                fontSize: 11,
                                fontWeight: isSel ? FontWeight.w900 : FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                    if (widget.onAddNewParcel != null)
                      GestureDetector(
                        onTap: widget.onAddNewParcel,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _neuBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _neuCobalt, width: 1),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add_rounded, color: _neuCobalt, size: 14),
                              SizedBox(width: 2),
                              Text(
                                '+ ប្លង់ថ្មី',
                                style: TextStyle(
                                  color: _neuCobalt,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

          // ── Drag & Expand Toggle Handle ──
          GestureDetector(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 6),
              width: double.infinity,
              child: Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _neuDarkShadow.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── COMPACT HUD ROW (Always Visible) ──
                _buildCompactHudRow(are, ha, estPrice),

                // ── EXPANDED DETAILS (When _isExpanded is true) ──
                if (_isExpanded) ...[
                  const SizedBox(height: 12),
                  _buildExpandedDetails(are, ha, estPrice),
                ],
              ],
            ),
          ),
        ],
      ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // 1. COMPACT HUD ROW (Clean, modern, high contrast)
  // ─────────────────────────────────────────────────────────────
  Widget _buildCompactHudRow(double are, double ha, int estPrice) {
    // Smart Adaptive Metric State: Area (3+ points) vs Distance/Line (2 points)
    final bool hasArea = (widget.areaM2 > 0 || widget.pointsCount >= 3) && !widget.isDistanceMode;
    final bool isLineOrDistance = widget.pointsCount == 2 || widget.isDistanceMode;

    String primaryValue;
    String secondaryText;
    Color primaryColor = _neuTextDark;

    if (hasArea) {
      primaryValue = _formatArea(widget.areaM2, _selectedUnit);
      secondaryText = '= ${are.toStringAsFixed(2)} អា  •  ${widget.areaM2.toStringAsFixed(1)} m²  •  ជុំវិញ ${widget.perimeterM.toStringAsFixed(1)}m';
      primaryColor = const Color(0xFFA3E635);
    } else if (isLineOrDistance) {
      primaryValue = '${widget.perimeterM.toStringAsFixed(1)} ម៉ែត្រ';
      secondaryText = 'ប្រវែង ២ បង្គោល • ចុចថែមបង្គោលទី ៣ ដើម្បីចេញផ្ទៃដី';
      primaryColor = const Color(0xFF38BDF8);
    } else if (widget.pointsCount == 1) {
      primaryValue = 'បង្គោលទី ១';
      secondaryText = 'ចុចដៅបង្គោលបន្ទាប់ដើម្បីវាស់ប្រវែង ឬផ្ទៃដី';
      primaryColor = const Color(0xFF38BDF8);
    } else {
      primaryValue = '០.០០ ហិកតា';
      secondaryText = 'មិនទាន់មានទិន្នន័យ (ចុចលើផែនទីដើម្បីវាស់)';
      primaryColor = const Color(0xFFCBD5E1);
    }

    return Row(
      children: [
        // Emblem Icon
        GestureDetector(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: hasArea
                  ? const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF059669)])
                  : (isLineOrDistance
                      ? const LinearGradient(colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)])
                      : null),
              color: (hasArea || isLineOrDistance) ? null : Colors.white.withOpacity(0.08),
              shape: BoxShape.circle,
              border: Border.all(
                color: (hasArea || isLineOrDistance)
                    ? Colors.white.withOpacity(0.22)
                    : Colors.white.withOpacity(0.14),
                width: 1.0,
              ),
              boxShadow: [
                if (hasArea || isLineOrDistance)
                  BoxShadow(
                    color: (hasArea ? const Color(0xFF10B981) : const Color(0xFF2563EB)).withOpacity(0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
              ],
            ),
            child: Icon(
              hasArea ? Icons.landscape_rounded : Icons.straighten_rounded,
              color: (hasArea || isLineOrDistance) ? Colors.white : const Color(0xFF38BDF8),
              size: 21,
            ),
          ),
        ),
        const SizedBox(width: 10),

        // Value & Subtitle
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          primaryValue,
                          style: TextStyle(
                            color: primaryColor,
                            fontSize: 17.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.3,
                          ),
                          maxLines: 1,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                      decoration: BoxDecoration(
                        color: hasArea
                            ? const Color(0xFF10B981).withOpacity(0.18)
                            : Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: hasArea
                              ? const Color(0xFFA3E635).withOpacity(0.35)
                              : Colors.white.withOpacity(0.10),
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        '${widget.pointsCount} បង្គោល',
                        style: TextStyle(
                          color: hasArea
                              ? const Color(0xFFA3E635)
                              : const Color(0xFF38BDF8),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  secondaryText,
                  style: const TextStyle(
                    color: _neuTextMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),

        // Quick Clear Button
        GestureDetector(
          onTap: widget.onClear,
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.07),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.12), width: 1.0),
            ),
            child: const Icon(
              Icons.delete_outline_rounded,
              color: Color(0xFFF87171),
              size: 18,
            ),
          ),
        ),
        const SizedBox(width: 8),

        // Quick Save Button
        GestureDetector(
          onTap: widget.canSave ? widget.onSave : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
            decoration: BoxDecoration(
              gradient: widget.canSave
                  ? const LinearGradient(colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)])
                  : null,
              color: widget.canSave ? null : Colors.white.withOpacity(0.07),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: widget.canSave
                    ? Colors.white.withOpacity(0.22)
                    : Colors.white.withOpacity(0.12),
                width: 1.0,
              ),
              boxShadow: widget.canSave
                  ? [
                      BoxShadow(
                        color: const Color(0xFF2563EB).withOpacity(0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : [],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.bookmark_added_rounded,
                  color: widget.canSave ? const Color(0xFFA3E635) : const Color(0xFF94A3B8),
                  size: 15,
                ),
                const SizedBox(width: 4),
                Text(
                  'រក្សាទុក',
                  style: TextStyle(
                    color: widget.canSave ? Colors.white : _neuTextMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 6),

        // Expand / Collapse Chevron Button
        GestureDetector(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: _neuInputBg,
              shape: BoxShape.circle,
            ),
            child: Icon(
              _isExpanded ? Icons.keyboard_arrow_down_rounded : Icons.keyboard_arrow_up_rounded,
              color: _neuCobalt,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────
  // 2. EXPANDED DETAILS (Comprehensive Surveyor Metrics)
  // ─────────────────────────────────────────────────────────────
  Widget _buildExpandedDetails(double are, double ha, int estPrice) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Header & Unit Dropdown Bar ──
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'ព័ត៌មានលម្អិតក្បាលដី',
              style: TextStyle(
                color: _neuTextDark,
                fontSize: 13.5,
                fontWeight: FontWeight.w900,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: _neuBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderDark, width: 1.2),
                boxShadow: neuExtrudedShadows(distance: 2, blur: 5),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedUnit,
                  isDense: true,
                  dropdownColor: _neuBg,
                  style: const TextStyle(
                    color: _neuCobalt,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                  ),
                  icon: const Icon(
                    Icons.arrow_drop_down_rounded,
                    color: _neuCobalt,
                    size: 18,
                  ),
                  items: _units
                      .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedUnit = val);
                  },
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // ── OFFICIAL TOTAL HECTARE HERO BANNER (ច្បាស់ៗ ធំៗ ងាយស្រួលមើល) ──
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF064E3B), Color(0xFF047857)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF047857).withOpacity(0.38),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.verified_rounded, color: _neuYellow, size: 17),
                      SizedBox(width: 6),
                      Text(
                        'សរុបផ្ទៃក្រឡាផ្លូវការ (Total Land Area):',
                        style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${widget.pointsCount} បង្គោលព្រំ',
                      style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${ha.toStringAsFixed(4)} ហិកតា (Ha)',
                style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 0.2),
              ),
              const SizedBox(height: 3),
              Text(
                '= ${are.toStringAsFixed(2)} អា  •  ${widget.areaM2.toStringAsFixed(1)} ម៉ែត្រការ៉េ (m²)',
                style: const TextStyle(color: Color(0xFFA7F3D0), fontSize: 12, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),

        // ── 3-Metric Stats Row ──
        Row(
          children: [
            // 1. Hectares
            Expanded(
              child: _buildMetricTile(
                icon: Icons.landscape_rounded,
                iconColor: const Color(0xFF047857),
                title: 'ផ្ទៃដីហិកតា (Ha)',
                value: '${ha.toStringAsFixed(4)} Ha',
              ),
            ),
            const SizedBox(width: 8),

            // 2. Are
            Expanded(
              child: _buildMetricTile(
                icon: Icons.square_foot_rounded,
                iconColor: const Color(0xFF10B981),
                title: 'ទំហំគិតជា អា',
                value: '${are.toStringAsFixed(2)} អា',
              ),
            ),
            const SizedBox(width: 8),

            // 3. Perimeter
            Expanded(
              child: _buildMetricTile(
                icon: Icons.straighten_rounded,
                iconColor: _neuCobalt,
                title: 'បរិមាត្រជុំវិញ',
                value: '${widget.perimeterM.toStringAsFixed(1)} m',
              ),
            ),
          ],
        ),

        // ── Combined Area (If multiple parcels) ──
        if (widget.totalCombinedAreaM2 > 0) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF10B981).withOpacity(0.3), width: 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'ផ្ទៃក្រឡាសរុបគ្រប់ប្លង់ (Total):',
                  style: TextStyle(
                    color: Color(0xFF065F46),
                    fontWeight: FontWeight.bold,
                    fontSize: 11.5,
                  ),
                ),
                Text(
                  '${widget.totalCombinedAreaM2.toStringAsFixed(1)} m² (= ${(widget.totalCombinedAreaM2 / 100).toStringAsFixed(2)} អា)',
                  style: const TextStyle(
                    color: Color(0xFF065F46),
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],

        // ── Segment Side Lengths (If Available) ──
        if (widget.segmentLengths != null && widget.segmentLengths!.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _neuInputBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.7), width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.timeline_rounded, color: _neuCobalt, size: 14),
                    SizedBox(width: 6),
                    Text(
                      'ប្រវែងតាមជ្រុងនីមួយៗ (Side Lengths):',
                      style: TextStyle(
                        color: _neuTextDark,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: widget.segmentLengths!.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final nextIdx = (idx + 1) % (widget.pointsCount == 0 ? 1 : widget.pointsCount);
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: _neuBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.borderDark, width: 1),
                      ),
                      child: Text(
                        'ជ្រុង ${idx + 1}-${nextIdx + 1}: ${entry.value.toStringAsFixed(1)}m',
                        style: TextStyle(
                          color: _neuCobaltDark,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMetricTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: _neuInputBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.7), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 13),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _neuTextMuted, fontSize: 9, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: _neuTextDark, fontSize: 12.5, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }

  String _formatArea(double m2, String unit) {
    if (unit.contains('ហិកតា')) {
      return '${(m2 / 10000).toStringAsFixed(4)} ហិកតា (Ha)';
    } else if (unit.contains('អា')) {
      return '${(m2 / 100).toStringAsFixed(2)} អា';
    } else if (unit.contains('ft²')) {
      return '${(m2 * 10.7639).toStringAsFixed(1)} ft²';
    } else if (unit.contains('Acres')) {
      return '${(m2 / 4046.86).toStringAsFixed(4)} ac';
    } else {
      return '${m2.toStringAsFixed(1)} m²';
    }
  }
}
