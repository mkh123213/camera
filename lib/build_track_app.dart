import 'package:corereusablepackage/corereusablepackage.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import 'core/routing/app_router.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';

class BuildTrackApp extends StatelessWidget {
  const BuildTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authCubit = GetIt.I<AuthCubit>();
    final prefsCubit = GetIt.I<AppPreferencesCubit>();

    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: authCubit),
        BlocProvider.value(value: prefsCubit),
      ],
      child: BlocBuilder<AppPreferencesCubit, AppPreferencesState>(
        builder: (context, prefsState) {
          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            title: 'BuildTrack',
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: prefsState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            routerConfig: AppRouter.router(authCubit),
          );
        },
      ),
    );
  }
}
