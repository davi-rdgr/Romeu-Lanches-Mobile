import 'package:romeu_lanches_mobile/core/theme/brand.dart';
import 'package:romeu_lanches_mobile/components/whatsapp_button.dart';
import 'package:romeu_lanches_mobile/core/support/whatsapp.dart';
import 'package:romeu_lanches_mobile/components/app_back_button.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:romeu_lanches_mobile/components/page_content.dart';
import 'package:romeu_lanches_mobile/components/surface.dart';
import 'package:romeu_lanches_mobile/components/top_title.dart';
import 'package:romeu_lanches_mobile/core/config/store_brand.dart';
import 'package:romeu_lanches_mobile/core/di/app_dependencies.dart';
import 'package:romeu_lanches_mobile/features/account/components/account_action.dart';
import 'package:romeu_lanches_mobile/features/account/components/schedule_row.dart';
import 'package:romeu_lanches_mobile/features/addresses/view/addresses_page.dart';
import 'package:signals_flutter/signals_flutter.dart';
import 'package:romeu_lanches_mobile/features/auth/utils/cpf_validator.dart';
import 'package:romeu_lanches_mobile/features/auth/view/login_page.dart';
import 'package:romeu_lanches_mobile/features/store/data/business_hours.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = deps.authFullDependencies.auth;
    final store = deps.storeFullDependencies.store;

    return PageContent(
      child: SignalBuilder(
        builder: (context) {
          final session = auth.session.value;
          final hours = store.hours.value;
          final today = BusinessHours.todayWeekday();

          return ListView(
            children: [
              const SizedBox(height: 8),
              TopTitle(
                title: 'Conta',
                leading: AppBackButton(onPressed: () =>
                      deps.scaffoldFullDependencies.scaffold.goTo(0)),
              ),
              const SizedBox(height: 16),
              if (session == null)
                _loggedOutCard(context)
              else
                Surface(
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: const Color(0xFFFF6B00),
                        child: Text(
                          session.name.isEmpty
                              ? '?'
                              : session.name.characters.first.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              session.name,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF371B10),
                              ),
                            ),
                            // Nao ha endpoint de perfil: o que sabemos e o que
                            // o cliente digitou no login.
                            Text(
                              formatCpf(session.cpf),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF8C6E5C),
                              ),
                            ),
                            Text(
                              formatPhone(session.phone),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF8C6E5C),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 14),
              Surface(
                padding: EdgeInsets.zero,
                child: SignalBuilder(
                  builder: (context) => SwitchListTile(
                    value: deps.notifications.acceptsPromos.value,
                    onChanged: deps.notifications.setAcceptsPromos,
                    activeThumbColor: Colors.white,
                    activeTrackColor: const Color(0xFFE5361A),
                    secondary: const Icon(
                      Icons.local_offer_outlined,
                      color: Color(0xFFE5361A),
                    ),
                    title: Text(
                      'Receber promoções',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF371B10),
                      ),
                    ),
                    subtitle: Text(
                      session == null
                          ? 'Entre para receber também os avisos do seu pedido.'
                          : 'Avisos do seu pedido chegam sempre.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF8C6E5C),
                      ),
                    ),
                  ),
                ),
              ),
              if (deps.storeFullDependencies.store.whatsapp.value
                  case final whatsapp?) ...[
                const SizedBox(height: 14),
                Surface(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ajuda',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF371B10),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Dúvida sobre pedido, cardápio ou entrega? Fale direto '
                        'com a loja: ${formatWhatsApp(whatsapp)}.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF8C6E5C),
                        ),
                      ),
                      const SizedBox(height: 12),
                      WhatsAppButton(
                        number: whatsapp,
                        message: 'Olá! Vim pelo app.',
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Surface(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.schedule,
                        color: Color(0xFFE5361A),
                      ),
                      title: Text(
                        'Horário de funcionamento',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF371B10),
                        ),
                      ),
                      subtitle: Text(
                        // O horario e informativo: quem manda e o toggle da loja.
                        'A loja pode abrir ou fechar fora desse horário.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF8C6E5C),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    if (hours.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Horários não carregados.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF8C6E5C),
                          ),
                        ),
                      )
                    else
                      for (final row in hours)
                        ScheduleRow(hours: row, isToday: row.weekday == today),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              AccountAction(
                title: 'Histórico de pedidos',
                icon: Icons.receipt_long_outlined,
                onTap: () => deps.scaffoldFullDependencies.scaffold.goTo(2),
              ),
              const SizedBox(height: 10),
              AccountAction(
                title: 'Endereços salvos',
                icon: Icons.location_on_outlined,
                onTap: () async {
                  final loggedIn = await ensureLoggedIn(context);
                  if (!loggedIn || !context.mounted) return;
                  await openAddresses(context);
                },
              ),
              const SizedBox(height: 24),
              if (session != null)
                TextButton(
                  onPressed: () => _confirmLogout(context),
                  child: Text(
                    'Sair da conta',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFB3171C),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Center(
                child: Text.rich(
                  TextSpan(
                    text: 'Desenvolvido por ',
                    children: [
                      TextSpan(
                        text: StoreBrand.developer,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Color(0XFF7A5F4D),
                        ),
                      ),
                    ],
                  ),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF8C6E5C),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }

  Widget _loggedOutCard(BuildContext context) => Surface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Você não está logado',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF371B10),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Entrar é opcional para ver o cardápio — só precisa na hora de '
          'finalizar o pedido.',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF8C6E5C),
          ),
        ),
        const SizedBox(height: 14),
        FilledButton(
          clipBehavior: Clip.antiAlias,
          onPressed: () => openLogin(context),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(46),
            backgroundColor: Colors.transparent,
            backgroundBuilder: Brand.buttonBackground,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
          ),
          child: Text(
            'Entrar ou criar conta',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ],
    ),
  );

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFFFCF4E7),
        title: Text(
          'Sair da conta?',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF371B10),
          ),
        ),
        content: Text(
          'Você vai precisar do CPF e do telefone para entrar de novo.',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF7E6352),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Sair',
              style: TextStyle(color: Color(0xFFE5361A)),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await deps.authFullDependencies.auth.logout();
    }
  }
}
