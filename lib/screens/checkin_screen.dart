// lib/screens/checkin_screen.dart
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../providers/event_provider.dart';
import '../utils/constants.dart';

class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen>
    with TickerProviderStateMixin {
  final _manualController = TextEditingController();
  bool _isScannerActive = false;
  bool _isProcessing = false;
  MobileScannerController? _scannerController;

  // Banner state
  CheckInResult? _lastResult;
  String? _lastParticipantName;
  late AnimationController _bannerController;
  late Animation<double> _bannerAnimation;
  late Animation<Offset> _slideAnimation;

  // QR preview for selected participant
  String? _previewQrId;

  @override
  void initState() {
    super.initState();
    _bannerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _bannerAnimation = CurvedAnimation(
      parent: _bannerController,
      curve: Curves.easeOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _bannerController,
      curve: Curves.easeOut,
    ));
  }

  @override
  void dispose() {
    _manualController.dispose();
    _scannerController?.dispose();
    _bannerController.dispose();
    super.dispose();
  }

  void _toggleScanner() {
    setState(() {
      _isScannerActive = !_isScannerActive;
      if (_isScannerActive) {
        _scannerController = MobileScannerController(
          detectionSpeed: DetectionSpeed.normal,
          facing: CameraFacing.back,
        );
      } else {
        _scannerController?.dispose();
        _scannerController = null;
      }
    });
  }

  Future<void> _processCheckIn(String participantId) async {
    if (_isProcessing) return;
    final trimmed = participantId.trim();
    if (trimmed.isEmpty) return;

    setState(() => _isProcessing = true);

    final provider = context.read<EventProvider>();
    final result = await provider.checkIn(trimmed);

    // Find participant name for success message
    String? name;
    if (result == CheckInResult.success || result == CheckInResult.alreadyCheckedIn) {
      try {
        final participants = provider.allParticipants;
        name = participants
            .firstWhere((p) => p.id == trimmed)
            .name;
      } catch (_) {}
    }

    if (!mounted) return;
    setState(() {
      _isProcessing = false;
      _lastResult = result;
      _lastParticipantName = name;
    });

    _showBanner();

    // Stop scanner on result
    if (_isScannerActive &&
        (result == CheckInResult.success ||
            result == CheckInResult.alreadyCheckedIn)) {
      _toggleScanner();
    }
  }

  void _showBanner() {
    _bannerController.reset();
    _bannerController.forward();

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) _bannerController.reverse();
    });
  }

  Color _bannerColor(CheckInResult result) {
    switch (result) {
      case CheckInResult.success:
        return AppColors.success;
      case CheckInResult.alreadyCheckedIn:
        return AppColors.warning;
      case CheckInResult.notFound:
        return AppColors.error;
      case CheckInResult.capacityFull:
        return AppColors.error;
      case CheckInResult.noEvent:
        return AppColors.info;
    }
  }

  String _bannerText(CheckInResult result) {
    switch (result) {
      case CheckInResult.success:
        return _lastParticipantName != null
            ? '${AppStrings.checkInSuccess}\n$_lastParticipantName'
            : AppStrings.checkInSuccess;
      case CheckInResult.alreadyCheckedIn:
        return _lastParticipantName != null
            ? '${AppStrings.alreadyCheckedIn}\n$_lastParticipantName'
            : AppStrings.alreadyCheckedIn;
      case CheckInResult.notFound:
        return AppStrings.participantNotFound;
      case CheckInResult.capacityFull:
        return AppStrings.capacityFull;
      case CheckInResult.noEvent:
        return AppStrings.noEventResult;
    }
  }

  IconData _bannerIcon(CheckInResult result) {
    switch (result) {
      case CheckInResult.success:
        return Icons.check_circle_rounded;
      case CheckInResult.alreadyCheckedIn:
        return Icons.warning_amber_rounded;
      case CheckInResult.notFound:
        return Icons.person_off_rounded;
      case CheckInResult.capacityFull:
        return Icons.block_rounded;
      case CheckInResult.noEvent:
        return Icons.event_busy_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text(
          AppStrings.checkIn,
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (_previewQrId != null)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => setState(() => _previewQrId = null),
            ),
        ],
      ),
      body: Consumer<EventProvider>(
        builder: (context, provider, _) {
          if (provider.currentEvent == null) {
            return _buildNoEventState();
          }
          return Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildEventBadge(provider),
                    const SizedBox(height: 16),
                    _buildScannerToggle(),
                    const SizedBox(height: 16),
                    if (_isScannerActive) _buildScanner(),
                    if (_previewQrId != null) _buildQrPreview(),
                    _buildManualEntry(),
                    const SizedBox(height: 24),
                    _buildSampleQrSection(provider),
                  ],
                ),
              ),
              // Animated banner overlay
              if (_lastResult != null)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: FadeTransition(
                      opacity: _bannerAnimation,
                      child: _buildBanner(_lastResult!),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildNoEventState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.event_busy,
                color: AppColors.primary,
                size: 56,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              AppStrings.noEventSelected,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventBadge(EventProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: AppColors.headerGradient,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Row(
        children: [
          const Icon(Icons.event, color: Colors.white, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Active Event',
                  style: TextStyle(color: Colors.white70, fontSize: 11),
                ),
                Text(
                  provider.currentEvent!.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${provider.totalCheckedIn}/${provider.currentEvent!.maxCapacity}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const Text(
                'checked in',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScannerToggle() {
    return GestureDetector(
      onTap: _toggleScanner,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _isScannerActive
              ? AppColors.primary.withOpacity(0.15)
              : AppColors.cardBg,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
          border: Border.all(
            color: _isScannerActive
                ? AppColors.primary
                : AppColors.textMuted.withOpacity(0.3),
            width: _isScannerActive ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _isScannerActive ? Icons.qr_code_scanner : Icons.qr_code,
              color: _isScannerActive ? AppColors.primary : AppColors.textSecondary,
              size: 26,
            ),
            const SizedBox(width: 12),
            Text(
              _isScannerActive ? 'Scanner Active — Tap to Stop' : AppStrings.scanQr,
              style: TextStyle(
                color: _isScannerActive ? AppColors.primary : AppColors.textSecondary,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
            if (_isScannerActive) ...[
              const SizedBox(width: 8),
              _buildPulseDot(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPulseDot() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.5, end: 1.0),
      duration: const Duration(milliseconds: 800),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              color: AppColors.success,
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }

  Widget _buildScanner() {
    return Container(
      height: 280,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        border: Border.all(color: AppColors.primary, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        children: [
          MobileScanner(
            controller: _scannerController!,
            onDetect: (capture) {
              final barcodes = capture.barcodes;
              if (barcodes.isNotEmpty && !_isProcessing) {
                final code = barcodes.first.rawValue;
                if (code != null) {
                  _processCheckIn(code);
                }
              }
            },
          ),
          // Overlay corners
          Positioned.fill(
            child: CustomPaint(painter: _ScannerOverlayPainter()),
          ),
          const Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Text(
              'Align QR code within the frame',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManualEntry() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        border: Border.all(color: AppColors.textMuted.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.keyboard, color: AppColors.primary, size: 18),
              SizedBox(width: 8),
              Text(
                AppStrings.manualEntry,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _manualController,
                  style: const TextStyle(color: AppColors.textPrimary),
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    hintText: 'e.g. P001',
                    hintStyle: TextStyle(color: AppColors.textMuted),
                    prefixIcon: const Icon(Icons.badge, color: AppColors.primary, size: 20),
                    filled: true,
                    fillColor: AppColors.surfaceBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                      borderSide: const BorderSide(color: AppColors.primary, width: 2),
                    ),
                  ),
                  onSubmitted: (v) {
                    _processCheckIn(v);
                    _manualController.clear();
                  },
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isProcessing
                      ? null
                      : () {
                          _processCheckIn(_manualController.text);
                          _manualController.clear();
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    elevation: AppDimensions.elevationButton,
                    shadowColor: AppColors.primary.withOpacity(0.3),
                  ),
                  child: _isProcessing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          AppStrings.checkInBtn,
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSampleQrSection(EventProvider provider) {
    final participants = provider.allParticipants;
    if (participants.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.qr_code_2, color: AppColors.primary, size: 18),
            SizedBox(width: 8),
            Text(
              'Sample Participant QR Codes',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Tap any card to preview QR code for scanning',
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 2.4,
          ),
          itemCount: participants.length > 5 ? 5 : participants.length,
          itemBuilder: (context, index) {
            final p = participants[index];
            return GestureDetector(
              onTap: () => setState(
                  () => _previewQrId = _previewQrId == p.id ? null : p.id),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: p.isCheckedIn
                      ? AppColors.success.withOpacity(0.1)
                      : AppColors.cardBg,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                  border: Border.all(
                    color: p.isCheckedIn
                        ? AppColors.success.withOpacity(0.5)
                        : (_previewQrId == p.id
                            ? AppColors.primary
                            : AppColors.textMuted.withOpacity(0.3)),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      p.isCheckedIn ? Icons.check_circle : Icons.qr_code,
                      color: p.isCheckedIn ? AppColors.success : AppColors.primary,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            p.id,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            p.name.split(' ').first,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        if (_previewQrId != null) _buildQrPreview(),
      ],
    );
  }

  Widget _buildQrPreview() {
    if (_previewQrId == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        border: Border.all(color: AppColors.primary.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.15),
            blurRadius: 20,
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'QR Code for $_previewQrId',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: QrImageView(
              data: _previewQrId!,
              version: QrVersions.auto,
              size: 160,
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Scan this code with the scanner above',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildBanner(CheckInResult result) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _bannerColor(result),
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        boxShadow: [
          BoxShadow(
            color: _bannerColor(result).withOpacity(0.4),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(_bannerIcon(result), color: Colors.white, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _bannerText(result),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white, size: 20),
            onPressed: () => _bannerController.reverse(),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}

// Custom scanner overlay painter
class _ScannerOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF6C63FF)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    const length = 30.0;
    const r = 8.0;

    // Top-left
    canvas.drawLine(const Offset(r, 0), const Offset(length, 0), paint);
    canvas.drawLine(const Offset(0, r), const Offset(0, length), paint);

    // Top-right
    canvas.drawLine(Offset(size.width - length, 0), Offset(size.width - r, 0), paint);
    canvas.drawLine(Offset(size.width, r), Offset(size.width, length), paint);

    // Bottom-left
    canvas.drawLine(Offset(0, size.height - length), Offset(0, size.height - r), paint);
    canvas.drawLine(Offset(r, size.height), Offset(length, size.height), paint);

    // Bottom-right
    canvas.drawLine(
        Offset(size.width, size.height - length), Offset(size.width, size.height - r), paint);
    canvas.drawLine(
        Offset(size.width - length, size.height), Offset(size.width - r, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
