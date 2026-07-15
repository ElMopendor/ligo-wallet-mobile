import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ligo_wallet_app/core/constants/app_constants.dart';
import 'package:ligo_wallet_app/core/di/injection_container.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_button.dart';
import 'package:ligo_wallet_app/core/router/app_routes.dart';
import 'package:ligo_wallet_app/core/theme/app_colors.dart';
import 'package:ligo_wallet_app/core/utils/field_validator.dart';
import 'package:ligo_wallet_app/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:ligo_wallet_app/features/auth/presentation/bloc/session/session_cubit.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_gap.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/app_insets.dart';
import 'package:ligo_wallet_app/features/auth/presentation/pages/login_page_keys.dart';
import 'package:ligo_wallet_app/features/auth/presentation/widgets/logo_header.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => sl<LoginBloc>(), child: _LoginView());
  }
}

class _LoginView extends StatelessWidget {
  _LoginView();

  final _formKey = GlobalKey<FormState>();

  void _submit(BuildContext context) {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<LoginBloc>().add(const LoginSubmitted());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginBloc, LoginState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        switch (state.status) {
          case LoginStatus.failure:
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.failure?.message ?? 'No pudimos iniciar sesión.'),
                  backgroundColor: AppColors.error,
                ),
              );

          case LoginStatus.success:
            final user = state.user;
            if (user == null) return;
            context.read<SessionCubit>().setAuthenticated(user);

          case LoginStatus.initial:
          case LoginStatus.loading:
            break;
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
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const LogoHeader(),

                      const SizedBox(height: 96),

                      TextFormField(
                        key: LoginPageKeys.identifierField,
                        initialValue: context.read<LoginBloc>().state.identifier,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        decoration: const InputDecoration(
                          labelText: 'Correo o celular',
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                        validator: FieldValidators.emailOrPhone,
                        onChanged: (value) {
                          context.read<LoginBloc>().add(LoginIdentifierChanged(value));
                        },
                      ),

                      AppGap.md,

                      BlocSelector<LoginBloc, LoginState, bool>(
                        selector: (state) => state.obscurePassword,
                        builder: (context, obscurePassword) {
                          return TextFormField(
                            key: LoginPageKeys.passwordField,
                            initialValue: context.read<LoginBloc>().state.password,
                            obscureText: obscurePassword,
                            textInputAction: TextInputAction.done,
                            enableSuggestions: false,
                            autocorrect: false,
                            decoration: InputDecoration(
                              labelText: 'Contraseña',
                              prefixIcon: const Icon(Icons.lock_outline_rounded),
                              suffixIcon: IconButton(
                                key: LoginPageKeys.passwordVisibilityButton,
                                onPressed: () {
                                  context.read<LoginBloc>().add(const LoginPasswordVisibilityToggled());
                                },
                                icon: Icon(obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                              ),
                            ),
                            validator: FieldValidators.password,
                            onChanged: (value) {
                              context.read<LoginBloc>().add(LoginPasswordChanged(value));
                            },
                            onFieldSubmitted: (_) => _submit(context),
                          );
                        },
                      ),

                      AppGap.xxl,

                      BlocSelector<LoginBloc, LoginState, LoginStatus>(
                        selector: (state) => state.status,
                        builder: (context, status) {
                          final isLoading = status == LoginStatus.loading;
                          return AppButton(
                            key: LoginPageKeys.submitButton,
                            label: 'Ingresar',
                            isLoading: isLoading,
                            onPressed: () => _submit(context),
                          );
                        },
                      ),

                      AppGap.md,

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Flexible(
                            child: Text('¿No tienes una cuenta?', style: TextStyle(color: AppColors.textSecondary)),
                          ),
                          TextButton(
                            key: LoginPageKeys.registerButton,
                            onPressed: () {
                              context.push(AppRoutes.register);
                            },
                            child: const Text('Crear cuenta'),
                          ),
                        ],
                      ),
                      Text(AppConstants.baseUrl),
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
