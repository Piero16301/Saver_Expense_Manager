import 'package:expressive_kit/expressive_kit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saver_expense_manager/app/app.dart';
import 'package:saver_expense_manager/l10n/l10n.dart';
import 'package:saver_expense_manager/login/login.dart';

class LoginView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocListener<LoginCubit, LoginState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status.isFailure) {
          AppFunctions.showSnackBar(
            context,
            message: state.errorMessage,
            type: SnackBarType.error,
          );
          context.read<LoginCubit>().reset();
        }
        if (state.status.isSuccess) {
          AppFunctions.showSnackBar(
            context,
            message: l10n.loginSuccess,
            type: SnackBarType.success,
          );
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Stack(
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppChangeTheme(padding: EdgeInsets.only(top: 16, left: 16)),
                  AppChangeLanguage(
                    padding: EdgeInsets.only(top: 16, right: 16),
                  ),
                ],
              ),
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: BlocBuilder<LoginCubit, LoginState>(
                    builder: (context, state) {
                      return ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppVariables.tabletMaxWidth,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Logo
                            const AppLogo(),
                            const SizedBox(height: 32),

                            // Title
                            Text(
                              l10n.loginTitle,
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),

                            ExpressiveCard(
                              margin: EdgeInsets.zero,
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Email Field
                                  ExpressiveTextFormField.outlined(
                                    enabled: !state.status.isLoading,
                                    labelText: l10n.emailLabel,
                                    hintText: l10n.emailHint,
                                    keyboardType: TextInputType.emailAddress,
                                    prefixIcon: const HugeIcon(
                                      icon: HugeIcons.strokeRoundedMail01,
                                    ),
                                    autovalidateMode:
                                        AutovalidateMode.onUserInteraction,
                                    onChanged: (value) => context
                                        .read<LoginCubit>()
                                        .emailChanged(value),
                                    errorText: !state.isEmailValid
                                        ? l10n.invalidEmailFormat
                                        : null,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return l10n.emailRequired;
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 20),

                                  // Password Field
                                  ExpressiveTextFormField.outlined(
                                    enabled: !state.status.isLoading,
                                    labelText: l10n.passwordLabel,
                                    hintText: l10n.passwordHint,
                                    obscureText: !state.isPasswordVisible,
                                    prefixIcon: const HugeIcon(
                                      icon: HugeIcons.strokeRoundedLockPassword,
                                    ),
                                    suffixIcon: ExpressiveIconButton.circle(
                                      size: ExpressiveIconButtonSize.small,
                                      onPressed: state.status.isLoading
                                          ? null
                                          : () => context
                                                .read<LoginCubit>()
                                                .togglePasswordVisibility(),
                                      icon: HugeIcon(
                                        icon: state.isPasswordVisible
                                            ? HugeIcons.strokeRoundedView
                                            : HugeIcons.strokeRoundedViewOff,
                                        size: 20,
                                      ),
                                    ),
                                    autovalidateMode:
                                        AutovalidateMode.onUserInteraction,
                                    onChanged: (value) => context
                                        .read<LoginCubit>()
                                        .passwordChanged(value),
                                    errorText: !state.isPasswordValid
                                        ? l10n.invalidPasswordFormat
                                        : null,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return l10n.passwordRequired;
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 32),

                                  // Login Button
                                  ExpressiveButton.filled(
                                    isExpanded: true,
                                    isLoading: state.status.isLoading,
                                    onPressed: state.status.isLoading
                                        ? null
                                        : () => context
                                              .read<LoginCubit>()
                                              .loginWithEmail(l10n),
                                    icon: const HugeIcon(
                                      icon: HugeIcons.strokeRoundedLogin01,
                                      size: 20,
                                    ),
                                    label: state.status.isLoading
                                        ? l10n.loginLoading
                                        : l10n.loginButton,
                                  ),
                                  const SizedBox(height: 16),

                                  // Google Login Button
                                  ExpressiveButton.outlined(
                                    isExpanded: true,
                                    onPressed: state.status.isLoading
                                        ? null
                                        : () => context
                                              .read<LoginCubit>()
                                              .loginWithGoogle(l10n),
                                    icon: const HugeIcon(
                                      icon: HugeIcons.strokeRoundedGoogle,
                                      size: 20,
                                    ),
                                    label: l10n.googleLoginButton,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Register Button
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 4,
                              children: [
                                Text(
                                  l10n.noAccount,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                ExpressiveButton.text(
                                  size: ExpressiveButtonSize.small,
                                  onPressed: state.status.isLoading
                                      ? null
                                      : () => context.push(
                                          AppRoute.register.path,
                                        ),
                                  label: l10n.registerButton,
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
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
