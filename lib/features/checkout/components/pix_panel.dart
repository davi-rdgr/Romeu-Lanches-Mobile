import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:romeu_lanches_mobile/components/card_header.dart';
import 'package:romeu_lanches_mobile/components/money.dart';
import 'package:romeu_lanches_mobile/components/surface.dart';
import 'package:romeu_lanches_mobile/core/theme/brand.dart';
import 'package:romeu_lanches_mobile/features/orders/data/pix_payment.dart';

class PixPanel extends StatefulWidget {
  final PixPayment payment;

  /// Recalculado a cada segundo pela tela, para o contador andar.
  final Duration remaining;

  const PixPanel({super.key, required this.payment, required this.remaining});

  @override
  State<PixPanel> createState() => _PixPanelState();
}

class _PixPanelState extends State<PixPanel> {
  /// O QR é decodificado uma vez só. Antes, cada segundo do contador gerava
  /// um `Image.memory` com bytes novos, o Flutter tratava como outra imagem e
  /// o QR piscava ao recarregar.
  MemoryImage? _qrImage;
  bool _qrInvalid = false;

  PixPayment get payment => widget.payment;
  bool get _isExpired => widget.remaining == Duration.zero;

  @override
  void initState() {
    super.initState();
    _decodeQr();
  }

  @override
  void didUpdateWidget(PixPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.payment.qrBase64 != payment.qrBase64) _decodeQr();
  }

  /// `pixQrBase64` é um PNG em base64 sem o prefixo `data:`.
  void _decodeQr() {
    _qrImage = null;
    _qrInvalid = false;
    if (payment.qrBase64.isEmpty) return;
    try {
      _qrImage = MemoryImage(base64Decode(payment.qrBase64));
    } catch (_) {
      _qrInvalid = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final remaining = widget.remaining;
    final minutes = remaining.inMinutes.toString().padLeft(2, '0');
    final seconds = (remaining.inSeconds % 60).toString().padLeft(2, '0');

    return Column(
      children: [
        Surface(
          child: Column(
            children: [
              const SizedBox(height: 4),
              TintIcon(
                _isExpired ? Icons.timer_off_outlined : Icons.pix_rounded,
                size: 44,
              ),
              const SizedBox(height: 10),
              Text(
                _isExpired ? 'Este PIX expirou' : 'Pague com PIX',
                style: GoogleFonts.bricolageGrotesque(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Brand.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _isExpired
                    ? 'O pedido foi cancelado por falta de pagamento.'
                    : 'Escaneie o QR Code no app do banco',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: Brand.muted,
                ),
              ),
              const SizedBox(height: 18),
              _qrCode(),
              const SizedBox(height: 18),
              Text(
                formatMoney(payment.amount),
                style: GoogleFonts.bricolageGrotesque(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Brand.ink,
                ),
              ),
              const SizedBox(height: 8),
              _countdown(minutes, seconds),
              if (!_isExpired) ...[
                const SizedBox(height: 18),
                _copyPasteField(context),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (!_isExpired)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3D6),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.soup_kitchen_outlined,
                  size: 20,
                  color: Color(0XFF8A6D1F),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Assim que o pagamento cair, seu pedido entra na fila da '
                    'cozinha automaticamente. Pode deixar essa tela aberta.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                      color: const Color(0XFF8A6D1F),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  /// Pílula do prazo; fica vermelha no último minuto e quando vence.
  Widget _countdown(String minutes, String seconds) {
    final urgent = _isExpired || widget.remaining.inSeconds < 60;
    final color = urgent ? Brand.accent : Brand.muted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: urgent ? Brand.tint : const Color(0xFFF6E8D6),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.schedule_rounded, size: 15, color: color),
          const SizedBox(width: 6),
          Text(
            _isExpired ? 'Expirado' : 'Expira em $minutes:$seconds',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _qrCode() {
    final image = _qrImage;
    if (image == null) {
      return _qrFallback(
        _qrInvalid ? 'Não foi possível ler o QR Code' : 'QR Code indisponível',
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Brand.orange.withValues(alpha: 0.35),
          width: 1.4,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14E5361A),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Opacity(
        opacity: _isExpired ? 0.25 : 1,
        child: Image(
          image: image,
          width: 190,
          height: 190,
          gaplessPlayback: true,
          filterQuality: FilterQuality.none,
        ),
      ),
    );
  }

  Widget _qrFallback(String message) => Container(
    width: 190,
    height: 190,
    decoration: BoxDecoration(
      color: const Color(0xFFF6E8D6),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Center(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          '$message.\nUse o código copia e cola abaixo.',
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF7E6352),
          ),
        ),
      ),
    ),
  );

  Widget _copyPasteField(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'PIX copia e cola',
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
          color: Brand.muted,
        ),
      ),
      const SizedBox(height: 6),
      Container(
        padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1E6),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFF6DCC6)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                payment.copyPasteCode,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: const Color(0XFF5A4636),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Material(
              color: Colors.transparent,
              child: Ink(
                decoration: BoxDecoration(
                  gradient: Brand.gradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () {
                    Clipboard.setData(
                      ClipboardData(text: payment.copyPasteCode),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Código copiado')),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.copy_rounded,
                          size: 15,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Copiar',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
