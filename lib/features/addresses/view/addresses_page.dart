import 'package:romeu_lanches_mobile/components/app_back_button.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:romeu_lanches_mobile/components/card_header.dart';
import 'package:romeu_lanches_mobile/components/feedback_view.dart';
import 'package:romeu_lanches_mobile/components/top_title.dart';
import 'package:romeu_lanches_mobile/core/di/app_dependencies.dart';
import 'package:romeu_lanches_mobile/core/theme/brand.dart';
import 'package:romeu_lanches_mobile/core/network/api_exception.dart';
import 'package:romeu_lanches_mobile/features/addresses/data/address.dart';
import 'package:romeu_lanches_mobile/features/addresses/view/address_form_page.dart';
import 'package:signals_flutter/signals_flutter.dart';

/// Abre a lista de enderecos. Em `selecting: true` a tela vira seletor: tocar
/// num endereco escolhe e volta.
Future<void> openAddresses(BuildContext context, {bool selecting = false}) {
  return Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => AddressesPage(selecting: selecting)),
  );
}

class AddressesPage extends StatefulWidget {
  final bool selecting;

  const AddressesPage({super.key, this.selecting = false});

  @override
  State<AddressesPage> createState() => _AddressesPageState();
}

class _AddressesPageState extends State<AddressesPage> {
  @override
  void initState() {
    super.initState();
    deps.addressesFullDependencies.addresses.load();
  }

  Future<void> _confirmRemove(Address address) async {
    final controller = deps.addressesFullDependencies.addresses;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFFFCF4E7),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          'Remover endereço?',
          style: GoogleFonts.bricolageGrotesque(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF371B10),
          ),
        ),
        content: Text(
          address.summary,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF7E6352),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              'Cancelar',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                color: Brand.muted,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              'Remover',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                color: Brand.accent,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await controller.remove(address.id);
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.displayMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = deps.addressesFullDependencies.addresses;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SignalBuilder(
            builder: (context) {
              final addresses = controller.addresses.value;
              final selectedId = controller.selected.value?.id;
              final isLoading = controller.isLoading.value;
              final error = controller.errorMessage.value;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  TopTitle(
                    title: widget.selecting
                        ? 'Escolher endereço'
                        : 'Meus endereços',
                    leading: AppBackButton(),
                  ),
                  if (addresses.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      widget.selecting
                          ? 'Toque no endereço onde quer receber.'
                          : 'O marcado é o usado nos seus pedidos.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: Brand.muted,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  if (isLoading && addresses.isEmpty)
                    const Expanded(child: LoadingView())
                  else if (error != null && addresses.isEmpty)
                    Expanded(
                      child: FeedbackView(
                        icon: Icons.wifi_off,
                        title: 'Não foi possível carregar seus endereços',
                        message: error,
                        actionLabel: 'Tentar de novo',
                        onAction: controller.load,
                      ),
                    )
                  else if (addresses.isEmpty)
                    Expanded(
                      child: FeedbackView(
                        icon: Icons.location_off_outlined,
                        title: 'Nenhum endereço salvo',
                        message: 'Cadastre um endereço para pedir entrega.',
                        actionLabel: 'Cadastrar endereço',
                        onAction: () => openAddressForm(context),
                      ),
                    )
                  else
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: controller.load,
                        color: Brand.accent,
                        child: ListView.separated(
                          padding: const EdgeInsets.only(bottom: 16),
                          itemCount: addresses.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final address = addresses[index];
                            return _addressCard(
                              address,
                              isSelected: address.id == selectedId,
                            );
                          },
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: FilledButton.icon(
          clipBehavior: Clip.antiAlias,
          onPressed: () => openAddressForm(context),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            backgroundColor: Colors.transparent,
            backgroundBuilder: Brand.buttonBackground,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          icon: const Icon(
            Icons.add_location_alt_outlined,
            size: 19,
            color: Colors.white,
          ),
          label: Text(
            'Novo endereço',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _addressCard(Address address, {required bool isSelected}) {
    final controller = deps.addressesFullDependencies.addresses;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          controller.select(address.id);
          if (widget.selecting) Navigator.of(context).pop();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.fromLTRB(14, 14, 4, 14),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFFFF1E6) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected
                  ? Brand.orange.withValues(alpha: 0.55)
                  : const Color(0xFFF3E4D6),
              width: isSelected ? 1.4 : 1,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D5A2A10),
                blurRadius: 14,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              isSelected
                  ? Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        gradient: Brand.gradient,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.location_on_rounded,
                        size: 20,
                        color: Colors.white,
                      ),
                    )
                  : const TintIcon(Icons.location_on_outlined),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${address.street}, ${address.number}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: Brand.ink,
                      ),
                    ),
                    if (address.district.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        address.district,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF5A4636),
                        ),
                      ),
                    ],
                    if (address.details.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        address.details,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Brand.muted,
                        ),
                      ),
                    ],
                    if (isSelected) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Brand.tint,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'ENTREGAR AQUI',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: Brand.accent,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              _menu(address),
            ],
          ),
        ),
      ),
    );
  }

  /// Editar e remover num menu só, para o texto do endereço ter a largura
  /// toda do card.
  Widget _menu(Address address) => PopupMenuButton<String>(
    tooltip: 'Opções',
    icon: const Icon(Icons.more_vert_rounded, size: 20, color: Brand.muted),
    color: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    onSelected: (value) {
      if (value == 'editar') {
        openAddressForm(context, address: address);
      } else {
        _confirmRemove(address);
      }
    },
    itemBuilder: (_) => [
      _menuItem('editar', Icons.edit_outlined, 'Editar', Brand.ink),
      _menuItem(
        'remover',
        Icons.delete_outline_rounded,
        'Remover',
        Brand.accent,
      ),
    ],
  );

  PopupMenuItem<String> _menuItem(
    String value,
    IconData icon,
    String label,
    Color color,
  ) => PopupMenuItem(
    value: value,
    child: Row(
      children: [
        Icon(icon, size: 19, color: color),
        const SizedBox(width: 10),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    ),
  );
}
