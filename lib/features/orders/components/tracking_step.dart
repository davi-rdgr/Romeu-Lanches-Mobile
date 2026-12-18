import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:romeu_lanches_mobile/core/theme/brand.dart';

enum TrackingStepState { done, current, pending }

class TrackingStep extends StatelessWidget {
  final String label;
  final TrackingStepState state;
  final bool isLast;

  const TrackingStep({
    super.key,
    required this.label,
    required this.state,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      TrackingStepState.done => const Color(0xFF1B9E54),
      TrackingStepState.current => const Color(0xFFE5361A),
      TrackingStepState.pending => const Color(0xFFD9C7B8),
    };
    final sublabel = switch (state) {
      TrackingStepState.done => 'Concluído',
      TrackingStepState.current => 'Agora',
      TrackingStepState.pending => 'Aguardando',
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            _marker(color),
            if (!isLast)
              Container(
                width: 2,
                height: 34,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(1),
                  color: state == TrackingStepState.done
                      ? const Color(0xFF1B9E54)
                      : const Color(0xFFEFE1D3),
                ),
              ),
          ],
        ),
        const SizedBox(width: 12),
        Padding(
          padding: EdgeInsets.only(bottom: isLast ? 0 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: state == TrackingStepState.current
                      ? FontWeight.w800
                      : FontWeight.w700,
                  color: state == TrackingStepState.pending
                      ? const Color(0xFF8C6E5C)
                      : const Color(0xFF371B10),
                ),
              ),
              Text(
                sublabel,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: state == TrackingStepState.current
                      ? Brand.accent
                      : const Color(0xFF8C6E5C),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Feito: check verde. Agora: bolinha com o gradiente e um halo pêssego.
  /// Depois: aro bege vazio.
  Widget _marker(Color color) {
    return SizedBox(
      width: 24,
      height: 24,
      child: switch (state) {
        TrackingStepState.done => Container(
          decoration: const BoxDecoration(
            color: Color(0xFF1B9E54),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check_rounded, size: 15, color: Colors.white),
        ),
        TrackingStepState.current => Container(
          padding: const EdgeInsets.all(4),
          decoration: const BoxDecoration(
            color: Brand.tint,
            shape: BoxShape.circle,
          ),
          child: Container(
            decoration: const BoxDecoration(
              gradient: Brand.gradient,
              shape: BoxShape.circle,
            ),
          ),
        ),
        TrackingStepState.pending => Container(
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 1.6),
          ),
        ),
      },
    );
  }
}
