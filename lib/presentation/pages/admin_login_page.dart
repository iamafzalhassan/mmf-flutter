import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mmf/core/theme/app_colors.dart';
import 'package:mmf/core/theme/app_spacing.dart';
import 'package:mmf/presentation/cubits/admin_auth_cubit.dart';
import 'package:mmf/presentation/cubits/admin_auth_state.dart';
import 'package:mmf/presentation/widgets/app_text_field.dart';
import 'package:mmf/presentation/widgets/eyebrow_label.dart';
import 'package:mmf/presentation/widgets/page_title.dart';
import 'package:mmf/presentation/widgets/primary_button.dart';
import 'package:mmf/presentation/widgets/snack_bars.dart';
import 'package:mmf/presentation/widgets/surface_card.dart';

class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  String _email = '';
  String _password = '';

  void _signIn() => context.read<AdminAuthCubit>().signIn(email: _email, password: _password);

  @override
  Widget build(BuildContext context) => Scaffold(
    body: BlocConsumer<AdminAuthCubit, AdminAuthState>(
      builder:
          (context, state) => Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppSpacing.maxLoginWidth),
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const EyebrowLabel('Admin panel'),
                      const SizedBox(height: AppSpacing.md),
                      const PageTitle('Sign in'),
                      const SizedBox(height: AppSpacing.xs),
                      const Text('View submitted households and members.', style: TextStyle(color: AppColors.muted, fontSize: 15)),
                      const SizedBox(height: AppSpacing.xxl),
                      SurfaceCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppTextField(hintText: 'you@example.com', keyboardType: TextInputType.emailAddress, label: 'Email', onChanged: (value) => _email = value),
                            const SizedBox(height: AppSpacing.xl),
                            AppTextField(hintText: 'Enter password', label: 'Password', obscureText: true, onChanged: (value) => _password = value, onFieldSubmitted: (_) => _signIn()),
                            const SizedBox(height: AppSpacing.xxl),
                            PrimaryButton(icon: Icons.arrow_forward_rounded, isLoading: state.isLoading, onPressed: _signIn, text: 'Sign In'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      listener: (context, state) => context.showErrorSnackBar(state.errorMessage!),
      listenWhen: (previous, current) => current.errorMessage != null && previous != current,
    ),
  );
}
