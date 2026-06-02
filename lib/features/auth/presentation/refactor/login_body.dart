import 'package:corereusablepackage/corereusablepackage.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../cubit/auth_cubit.dart';
import '../widgets/auth_layout.dart';

class LoginBody extends StatefulWidget {
  const LoginBody({super.key});

  @override
  State<LoginBody> createState() => _LoginBodyState();
}

class _LoginBodyState extends State<LoginBody> {
  final _emailC = TextEditingController();
  final _passwordC = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailC.dispose();
    _passwordC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state.isAuthenticated) context.go(AppRoutes.dashboard);
        if (state.error != null) showToast(state.error!, isError: true);
      },
      builder: (context, state) {
        return AuthLayout(
          icon: Icons.login,
          title: 'welcome_back'.tr(),
          subtitle: 'log_in_to_account'.tr(),
          footer: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('no_account'.tr(),
                  style: Theme.of(context).textTheme.bodySmall),
              TextButton(
                onPressed: () => context.go(AppRoutes.register),
                child: Text('create_one'.tr()),
              ),
            ],
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppButton(
                  label: 'continue_with_google'.tr(),
                  gradient: false,
                  onPressed: () => context.read<AuthCubit>().signInWithGoogle(),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text('or'.tr(),
                          style: Theme.of(context).textTheme.bodySmall),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'email'.tr(),
                  controller: _emailC,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: const Icon(Icons.email_outlined, size: 20),
                  validator: AppValidators.email,
                ),
                const SizedBox(height: 12),
                AppPasswordField(
                  label: 'password'.tr(),
                  controller: _passwordC,
                  validator: AppValidators.required,
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: () => context.go(AppRoutes.forgotPassword),
                    child: Text('forgot_password'.tr(),
                        style: const TextStyle(fontSize: 12)),
                  ),
                ),
                const SizedBox(height: 8),
                AppButton(
                  label: 'login'.tr(),
                  isLoading: state.isLoading,
                  onPressed: () {
                    if (!_formKey.currentState!.validate()) return;
                    context
                        .read<AuthCubit>()
                        .signInWithEmail(_emailC.text.trim(), _passwordC.text);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
