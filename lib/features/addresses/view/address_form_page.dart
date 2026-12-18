import 'package:romeu_lanches_mobile/core/theme/brand.dart';
import 'package:romeu_lanches_mobile/components/app_back_button.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:romeu_lanches_mobile/components/app_text_field.dart';
import 'package:romeu_lanches_mobile/components/card_header.dart';
import 'package:romeu_lanches_mobile/components/surface.dart';
import 'package:romeu_lanches_mobile/components/top_title.dart';
import 'package:romeu_lanches_mobile/core/di/app_dependencies.dart';
import 'package:romeu_lanches_mobile/core/network/api_exception.dart';
import 'package:romeu_lanches_mobile/features/addresses/data/address.dart';

/// Devolve `true` quando salvou.
Future<bool> openAddressForm(BuildContext context, {Address? address}) async {
  final result = await Navigator.of(context).push<bool>(
    MaterialPageRoute(builder: (_) => AddressFormPage(address: address)),
  );
  return result ?? false;
}

class AddressFormPage extends StatefulWidget {
  /// `null` cria um endereco novo; preenchido edita o existente.
  final Address? address;

  const AddressFormPage({super.key, this.address});

  @override
  State<AddressFormPage> createState() => _AddressFormPageState();
}

class _AddressFormPageState extends State<AddressFormPage> {
  late final _streetController = TextEditingController(
    text: widget.address?.street ?? '',
  );
  late final _numberController = TextEditingController(
    text: widget.address?.number ?? '',
  );
  late final _districtController = TextEditingController(
    text: widget.address?.district ?? '',
  );
  late final _complementController = TextEditingController(
    text: widget.address?.complement ?? '',
  );
  late final _referenceController = TextEditingController(
    text: widget.address?.reference ?? '',
  );

  String? _streetError;
  String? _numberError;
  String? _districtError;
  String? _formError;
  bool _isSubmitting = false;

  bool get _isEditing => widget.address != null;

  @override
  void dispose() {
    _streetController.dispose();
    _numberController.dispose();
    _districtController.dispose();
    _complementController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  bool _validate() {
    setState(() {
      // rua, numero e bairro sao obrigatorios no backend.
      _streetError = _streetController.text.trim().isEmpty
          ? 'Informe a rua'
          : null;
      _numberError = _numberController.text.trim().isEmpty
          ? 'Obrigatório'
          : null;
      _districtError = _districtController.text.trim().isEmpty
          ? 'Informe o bairro'
          : null;
      _formError = null;
    });

    return _streetError == null &&
        _numberError == null &&
        _districtError == null;
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_validate()) return;

    final address = Address(
      id: widget.address?.id ?? '',
      street: _streetController.text,
      number: _numberController.text,
      district: _districtController.text,
      complement: _complementController.text,
      reference: _referenceController.text,
    );

    setState(() => _isSubmitting = true);
    try {
      final controller = deps.addressesFullDependencies.addresses;
      if (_isEditing) {
        await controller.update(address);
      } else {
        await controller.create(address);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _formError = error.displayMessage;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ListView(
            children: [
              const SizedBox(height: 8),
              TopTitle(
                title: _isEditing ? 'Editar endereço' : 'Novo endereço',
                leading: AppBackButton(
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'É para cá que o entregador vai levar o seu pedido.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: Brand.muted,
                ),
              ),
              const SizedBox(height: 16),
              Surface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CardHeader(
                      icon: Icons.location_on_outlined,
                      title: 'Onde entregar',
                    ),
                    const SizedBox(height: 14),
                    _label('Rua'),
                    const SizedBox(height: 6),
                    AppTextField(
                      controller: _streetController,
                      hintText: 'Av. Brasil',
                      textCapitalization: TextCapitalization.words,
                      errorText: _streetError,
                      onChanged: (_) {
                        if (_streetError != null) {
                          setState(() => _streetError = null);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _label('Número'),
                              const SizedBox(height: 6),
                              AppTextField(
                                controller: _numberController,
                                hintText: '1200',
                                errorText: _numberError,
                                onChanged: (_) {
                                  if (_numberError != null) {
                                    setState(() => _numberError = null);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _label('Bairro'),
                              const SizedBox(height: 6),
                              AppTextField(
                                controller: _districtController,
                                hintText: 'Centro',
                                textCapitalization: TextCapitalization.words,
                                errorText: _districtError,
                                onChanged: (_) {
                                  if (_districtError != null) {
                                    setState(() => _districtError = null);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Surface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CardHeader(
                      icon: Icons.delivery_dining_outlined,
                      title: 'Para o entregador',
                      trailing: _optionalPill(),
                    ),
                    const SizedBox(height: 14),
                    _label('Complemento'),
                    const SizedBox(height: 6),
                    AppTextField(
                      controller: _complementController,
                      hintText: 'Ap 302, bloco B, casa dos fundos',
                    ),
                    const SizedBox(height: 14),
                    _label('Ponto de referência'),
                    const SizedBox(height: 6),
                    AppTextField(
                      controller: _referenceController,
                      hintText: 'Ao lado da praça, portão verde',
                      onSubmitted: (_) => _submit(),
                    ),
                  ],
                ),
              ),
              if (_formError != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Brand.tint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 18,
                        color: Brand.accent,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _formError!,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Brand.accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton.icon(
                clipBehavior: Clip.antiAlias,
                onPressed: _isSubmitting ? null : _submit,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                  backgroundColor: Colors.transparent,
                  backgroundBuilder: Brand.buttonBackground,
                  disabledBackgroundColor: const Color(0xFFE6D5C1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.check_rounded,
                        size: 19,
                        color: Colors.white,
                      ),
                label: Text(
                  _isSubmitting ? 'Salvando...' : 'Salvar endereço',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _optionalPill() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: const Color(0xFFF6E8D6),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      'OPCIONAL',
      style: GoogleFonts.plusJakartaSans(
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.5,
        color: Brand.muted,
      ),
    ),
  );

  Widget _label(String text) => Text(
    text,
    style: GoogleFonts.plusJakartaSans(
      fontSize: 12.5,
      fontWeight: FontWeight.w700,
      color: const Color(0xFF5A4636),
    ),
  );
}
