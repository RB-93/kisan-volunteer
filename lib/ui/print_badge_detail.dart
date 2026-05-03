// visitor_details_screen.dart
// ignore_for_file: deprecated_member_use

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:printing/printing.dart';
import 'dart:typed_data';
import 'dart:async';
import '../service/ticket_pdf_service.dart';
import 'badge_generate_result.dart';

class VisitorDetailsScreen extends StatelessWidget {
  const VisitorDetailsScreen({
    super.key,
    required this.visitorName,
    required this.companyName,
    required this.designation,
    required this.badgeCode,
    this.profileImageUrl,
    this.ticketTypeCode,
  });

  final String visitorName;
  final String companyName;
  final String designation;
  final String badgeCode;
  final String? profileImageUrl;
  final String? ticketTypeCode;

  Color get _backgroundColor => const Color(0xFF8B5A23); // brown
  Color get _cardColor => const Color(0xFF6B4318); // darker brown
  Color get _textOnBrown => Colors.white;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top title row
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.chevron_left,
                          color: Colors.white,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Visitor Details',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Main content – responsive
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isNarrow = constraints.maxWidth < 900;

                        final left = _buildVisitorSection(context);
                        final right = _buildBadgeSection(context);

                        if (isNarrow) {
                          return SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                left,
                                const SizedBox(height: 32),
                                right,
                              ],
                            ),
                          );
                        }

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(flex: 3, child: left),
                            const SizedBox(width: 48),
                            Expanded(flex: 2, child: right),
                          ],
                        );
                      },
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

  // ---------------- LEFT SIDE ----------------

  Widget _buildVisitorSection(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildAvatar(),
        const SizedBox(height: 40),
        _DetailField(
          label: 'Name',
          value: visitorName,
          backgroundColor: _cardColor,
          textColor: _textOnBrown,
        ),
        const SizedBox(height: 16),
        ticketTypeCode == "exhibitor_badge"
            ? _DetailField(
                label: 'Company Name',
                value: companyName,
                backgroundColor: _cardColor,
                textColor: _textOnBrown,
              )
            : const SizedBox.shrink(),
        const SizedBox(height: 16),
        ticketTypeCode == "exhibitor_badge"
            ? _DetailField(
                label: 'Designation',
                value: designation,
                backgroundColor: _cardColor,
                textColor: _textOnBrown,
              )
            : const SizedBox.shrink(),
      ],
    );
  }

  Widget _buildAvatar() {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        CircleAvatar(
          radius: 72,
          backgroundColor: Colors.black12,
          backgroundImage:
              profileImageUrl != null ? NetworkImage(profileImageUrl!) : null,
          child: profileImageUrl == null
              ? const Icon(Icons.person, size: 64, color: Colors.white)
              : null,
        ),
        Positioned(
          right: 8,
          bottom: 8,
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  blurRadius: 4,
                  offset: Offset(0, 2),
                  color: Colors.black26,
                )
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ---------------- RIGHT SIDE ----------------

  Widget _buildBadgeSection(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Align(
          child: Text(
            'Badge Code',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                blurRadius: 12,
                offset: Offset(0, 8),
                color: Colors.black26,
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B5A23).withOpacity(0.06),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.qr_code_2,
                  size: 160,
                  color: Color(0xFF8B5A23),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                badgeCode,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF8B5A23),
                      letterSpacing: 2,
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // PRINT BUTTON (web-only flow: print → then success screen)
        SizedBox(
          width: 220,
          height: 44,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              elevation: 6,
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF8B5A23),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(
                  color: const Color(0xFF8B5A23).withOpacity(0.7),
                  width: 1.2,
                ),
              ),
            ),
            onPressed: () async {
              try {
                // 1) Get image bytes
                final String? imageUrl = profileImageUrl;
                Uint8List imageBytes;

                if (imageUrl != null && imageUrl.isNotEmpty) {
                  final res = await http.get(Uri.parse(imageUrl));
                  if (res.statusCode == 200) {
                    imageBytes = res.bodyBytes;
                  } else {
                    final bd = await rootBundle
                        .load('assets/images/empty_profile_pic.png');
                    imageBytes = bd.buffer.asUint8List();
                  }
                } else {
                  final bd = await rootBundle
                      .load('assets/images/empty_profile_pic.png');
                  imageBytes = bd.buffer.asUint8List();
                }

                // 2) Build badge PDF
                final pdfBytes = await buildBadgeInfoAreaPdf(
                  fullName: visitorName,
                  designation: designation ?? "",
                  companyName: companyName ?? "",
                  profileImageBytes: imageBytes,
                );
                // 3) OPEN PRINT DIALOG (browser)
                await Printing.layoutPdf(
                  onLayout: (_) async => pdfBytes,
                );
              } catch (e, st) {
                debugPrint('Print error: $e\n$st');
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to print badge: $e')),
                  );
                }
              }
            },
            child: const Text(
              'Print',
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------- REUSABLE FIELD WIDGET ----------------

class _DetailField extends StatelessWidget {
  const _DetailField({
    required this.label,
    required this.value,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final String value;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Colors.white.withOpacity(0.85),
          fontWeight: FontWeight.w500,
        );

    final valueStyle = Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: labelStyle),
        const SizedBox(height: 6),
        Container(
          height: 48,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            value,
            style: valueStyle,
            overflow: TextOverflow.ellipsis,
          ),
        )
      ],
    );
  }
}
