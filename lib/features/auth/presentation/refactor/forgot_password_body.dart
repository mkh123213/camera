import 'package:corereusablepackage/corereusablepackage.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../cubit/auth_cubit.dart';
import '../widgets/auth_layout.dart';

class ForgotPasswordBody extends StatefulWidget {
  const ForgotPasswordBody({super.key});

  @override
  State<ForgotPasswordBody> createState() => _ForgotPasswordBodyState();
}

class _ForgotPasswordBodyState extends State<ForgotPasswordBody> {
  final _emailC = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _emailC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        return AuthLayout(
          icon: Icons.email_outlined,
          title: 'reset_password'.tr(),
          subtitle: _sent ? null : 'send_reset_link'.tr(),
          footer: TextButton.icon(
            onPressed: () => context.go(AppRoutes.login),
            icon: const Icon(Icons.arrow_back, size: 14),
            label: Text('back_to_login'.tr()),
          ),
          child: _sent
              ? Text('reset_link_sent'.tr(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium)
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppTextField(
                      label: 'email'.tr(),
                      controller: _emailC,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: const Icon(Icons.email_outlined, size: 20),
                      validator: AppValidators.email,
                    ),
                    const SizedBox(height: 20),
                    AppButton(
                      label: 'send_reset_link'.tr(),
                      isLoading: state.isLoading,
                      onPressed: () async {
                        await context
                            .read<AuthCubit>()
                            .sendPasswordReset(_emailC.text.trim());
                        setState(() => _sent = true);
                      },
                    ),
                  ],
                ),
        );
      },
    );
  }
}
