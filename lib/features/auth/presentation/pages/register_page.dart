import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ligo_wallet_app/core/di/injection_container.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_button.dart';
import 'package:ligo_wallet_app/core/theme/app_colors.dart';
import 'package:ligo_wallet_app/core/utils/field_validator.dart';
import 'package:ligo_wallet_app/features/auth/presentation/bloc/register/register_bloc.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_gap.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_insets.dart';
import 'package:ligo_wallet_app/core/theme/app_context_theme_extension.dart';
import 'package:ligo_wallet_app/features/auth/presentation/widgets/logo_header.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => sl<RegisterBloc>(), child: _RegisterView());
  }
}

class _RegisterView extends StatelessWidget {
  _RegisterView();

  final _formKey = GlobalKey<FormState>();

  void _submit(BuildContext context) {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<RegisterBloc>().add(const RegisterSubmitted());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RegisterBloc, RegisterState>(
      listenWhen: (previous, current) => previous.status != current.status,

      listener: (context, state) {
        if (state.status == RegisterStatus.failure) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.errorMessage ?? 'No pudimos crear tu cuenta.')));
        }

        if (state.status == RegisterStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cuenta creada correctamente.')));

          context.pop();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: AppInsets.page,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const LogoHeader(),
                      const SizedBox(height: 64),
                      Text('Únete', style: context.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
                      AppGap.sm,
                      Text(
                        'Crea tu cuenta para recibir y transferir dinero.',
                        textAlign: TextAlign.center,
                        style: context.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                      ),
                      AppGap.xxl,
                      TextFormField(
                        initialValue: context.read<RegisterBloc>().state.name,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Nombre completo',
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                        validator: FieldValidators.fullName,
                        onChanged: (value) {
                          context.read<RegisterBloc>().add(RegisterNameChanged(value));
                        },
                      ),
                      AppGap.md,
                      TextFormField(
                        initialValue: context.read<RegisterBloc>().state.email,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Correo electrónico',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: FieldValidators.email,
                        onChanged: (value) {
                          context.read<RegisterBloc>().add(RegisterEmailChanged(value));
                        },
                      ),
                      AppGap.md,
                      TextFormField(
                        initialValue: context.read<RegisterBloc>().state.phoneNumber,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        maxLength: 9,
                        decoration: const InputDecoration(
                          labelText: 'Celular',
                          hintText: '999 999 999',
                          prefixIcon: Icon(Icons.phone_outlined),
                          prefixText: '+51 ',
                          counterText: '',
                        ),
                        validator: FieldValidators.phone,
                        onChanged: (value) {
                          context.read<RegisterBloc>().add(RegisterPhoneChanged(value));
                        },
                      ),
                      AppGap.md,
                      BlocSelector<RegisterBloc, RegisterState, bool>(
                        selector: (state) => state.obscurePassword,
                        builder: (context, obscurePassword) {
                          return TextFormField(
                            initialValue: context.read<RegisterBloc>().state.password,
                            obscureText: obscurePassword,
                            textInputAction: TextInputAction.done,
                            decoration: InputDecoration(
                              labelText: 'Contraseña',
                              prefixIcon: const Icon(Icons.lock_outline_rounded),
                              suffixIcon: IconButton(
                                onPressed: () {
                                  context.read<RegisterBloc>().add(const RegisterPasswordVisibilityToggled());
                                },
                                icon: Icon(obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                              ),
                            ),
                            validator: FieldValidators.password,
                            onChanged: (value) {
                              context.read<RegisterBloc>().add(RegisterPasswordChanged(value));
                            },
                            onFieldSubmitted: (_) => _submit(context),
                          );
                        },
                      ),
                      AppGap.xxl,

                      BlocSelector<RegisterBloc, RegisterState, RegisterStatus>(
                        selector: (state) => state.status,
                        builder: (context, status) {
                          final isLoading = status == RegisterStatus.loading;
                          return AppButton(
                            label: 'Crear cuenta',
                            isLoading: isLoading,
                            onPressed: () => _submit(context),
                          );
                        },
                      ),
                      AppGap.md,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('¿Ya tienes una cuenta?', style: context.textTheme.bodySmall),
                          TextButton(onPressed: () => context.pop(), child: const Text('Iniciar sesión')),
                        ],
                      ),
                      AppGap.lg,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
