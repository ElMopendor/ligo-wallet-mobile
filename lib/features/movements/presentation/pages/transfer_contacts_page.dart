import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ligo_wallet_app/core/di/injection_container.dart';
import 'package:ligo_wallet_app/core/router/app_routes.dart';
import 'package:ligo_wallet_app/core/theme/app_colors.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/contact_entity.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/contacts/contacts_cubit.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/transfer/transfer_intent/transfer_intent_cubit.dart';
import 'package:ligo_wallet_app/features/movements/presentation/widgets/skeletons/contact_card_skeleton.dart';

import 'package:ligo_wallet_app/core/presentation/widgets/app_button.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_gap.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_insets.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_placeholder.dart';
import 'package:ligo_wallet_app/core/theme/app_context_theme_extension.dart';

class TransferContactsPage extends StatelessWidget {
  const TransferContactsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<ContactsCubit>()..loadContacts()),
        BlocProvider(create: (_) => sl<TransferIntentCubit>()),
      ],
      child: const _TransferContactsView(),
    );
  }
}

class _TransferContactsView extends StatelessWidget {
  const _TransferContactsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transferir')),
      body: SafeArea(
        child: Padding(
          padding: AppInsets.page,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: (value) {
                        context.read<ContactsCubit>().search(value);
                      },
                      decoration: const InputDecoration(
                        hintText: 'Buscar por nombre o teléfono',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                    ),
                  ),
                  AppGap.hMd,

                  IconButton.filled(
                    onPressed: () async {
                      final token = await context.push<String>(AppRoutes.qrScanner);

                      if (token == null || token.isEmpty) return;

                      if (!context.mounted) return;

                      context.read<TransferIntentCubit>().findReceiverByPaymentToken(token);
                    },
                    icon: const Icon(Icons.qr_code_scanner_rounded),
                  ),
                ],
              ),

              AppGap.xl,
              Expanded(
                child: BlocListener<TransferIntentCubit, TransferIntentState>(
                  listener: (context, state) {
                    if (state is TransferIntentFailure) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
                    }

                    if (state is TransferIntentSuccess) {
                      context.push(AppRoutes.transferIntent, extra: state.receiver);
                    }
                  },

                  child: BlocBuilder<ContactsCubit, ContactsState>(
                    builder: (context, state) {
                      if (state is ContactsLoading) {
                        return ListView.separated(
                          itemCount: 5,
                          separatorBuilder: (_, _) => AppGap.md,
                          itemBuilder: (_, _) => const ContactCardSkeleton(),
                        );
                      }

                      if (state is ContactsFailure) {
                        return AppPlaceholder(
                          message: state.message,
                          action: AppButton(
                            label: 'Reintentar',
                            variant: AppButtonVariant.outlined,
                            onPressed: () {
                              context.read<ContactsCubit>().loadContacts();
                            },
                          ),
                        );
                      }

                      if (state is ContactsSuccess) {
                        return Column(
                          children: [
                            if (state.showTransferByPhone) ...[
                              _TransferByPhoneCard(
                                phone: state.normalizedSearchPhone,
                                onTap: () {
                                  context.read<TransferIntentCubit>().findReceiverByPhone(state.normalizedSearchPhone);
                                },
                              ),
                              AppGap.md,
                            ],
                            Expanded(
                              child: state.contacts.isEmpty
                                  ? const AppPlaceholder(message: 'No se encontraron contactos.')
                                  : ListView.separated(
                                      itemCount: state.contacts.length,
                                      separatorBuilder: (_, _) => AppGap.md,
                                      itemBuilder: (context, index) {
                                        final contact = state.contacts[index];

                                        return _ContactCard(
                                          contact: contact,
                                          onTap: () {
                                            context.read<TransferIntentCubit>().findReceiverByPhone(contact.phone);
                                          },
                                        );
                                      },
                                    ),
                            ),
                          ],
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.contact, required this.onTap});

  final ContactEntity contact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final initial = contact.name.trim().isNotEmpty ? contact.name.trim()[0].toUpperCase() : '?';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: AppInsets.card,
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withValues(alpha: 0.12),
          foregroundColor: AppColors.primary,
          child: Text(initial, style: context.textTheme.titleSmall),
        ),
        title: Text(contact.name, style: context.textTheme.titleMedium),
        subtitle: Text(contact.phone, style: context.textTheme.bodySmall),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}

class _TransferByPhoneCard extends StatelessWidget {
  const _TransferByPhoneCard({required this.phone, required this.onTap});

  final String phone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: AppInsets.card,
        leading: CircleAvatar(
          backgroundColor: AppColors.secondary.withValues(alpha: 0.12),
          foregroundColor: AppColors.secondary,
          child: const Icon(Icons.phone_iphone_rounded),
        ),

        title: Text('Transferir a +51 $phone', style: context.textTheme.titleMedium),
        subtitle: Text('Buscar usuario por número de celular', style: context.textTheme.bodySmall),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}
