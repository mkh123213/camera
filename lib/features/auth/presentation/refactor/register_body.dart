import 'package:corereusablepackage/corereusablepackage.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../cubit/auth_cubit.dart';
import '../widgets/auth_layout.dart';

class RegisterBody extends StatefulWidget {
  const RegisterBody({super.key});

  @override
  State<RegisterBody> createState() => _RegisterBodyState();
}

class _RegisterBodyState extends State<RegisterBody> {
  final _emailC = TextEditingController();
  final _passwordC = TextEditingController();
  final _confirmC = TextEditingController();
  final _nameC = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailC.dispose();
    _passwordC.dispose();
    _confirmC.dispose();
    _nameC.dispose();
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
          icon: Icons.person_add,
          title: 'create_your_account'.tr(),
          subtitle: 'sign_up_to_get_started'.tr(),
          footer: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('already_have_account'.tr(),
                  style: Theme.of(context).textTheme.bodySmall),
              TextButton(
                onPressed: () => context.go(AppRoutes.login),
                child: Text('login'.tr()),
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
                  label: 'owner_name'.tr(),
                  controller: _nameC,
                  prefixIcon: const Icon(Icons.person_outlined, size: 20),
                ),
                const SizedBox(height: 12),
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
                  validator: (v) => AppValidators.minLength(v, 6),
                ),
                const SizedBox(height: 12),
                AppPasswordField(
                  label: 'confirm_password'.tr(),
                  controller: _confirmC,
                  validator: (v) {
                    if (v != _passwordC.text) return 'passwords_not_match'.tr();
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                AppButton(
                  label: 'register'.tr(),
                  isLoading: state.isLoading,
                  onPressed: () {
                    if (!_formKey.currentState!.validate()) return;
                    context.read<AuthCubit>().registerWithEmail(
                          _emailC.text.trim(),
                          _passwordC.text,
                          _nameC.text.trim().isEmpty
                              ? null
                              : _nameC.text.trim(),
                        );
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
