import 'package:material_ui/material_ui.dart';

import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/remindme_theme.dart';
import '../utils/validators.dart';

/// Dedicated Forgot Password screen with email validation, reset flow,
/// clear inline success and error messages, and Demo Auth Mode notice.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    required this.onBackToLogin,
    this.authProvider,
    this.initialEmail = '',
  });

  final VoidCallback onBackToLogin;
  final AuthProvider? authProvider;
  final String initialEmail;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;

  bool _isSubmitting = false;
  String? _successMessage;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleReset() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final email = _emailController.text.trim();
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      String message;
      if (widget.authProvider != null) {
        message = await widget.authProvider!.sendPasswordReset(email);
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 250));
        message =
            'Demo mode: no email sent. Reset instructions would go to $email.';
      }
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _successMessage = message;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage =
            'Could not start password reset. Please check your email and try again.';
      });
    }
  }

  void _resetFormForAnotherEmail() {
    setState(() {
      _successMessage = null;
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          onPressed: widget.onBackToLogin,
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back to login',
        ),
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [const Color(0xFF131936), AppColors.darkBackground]
                : [const Color(0xFFEAF0FF), AppColors.lightBackground],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: AppSpacing.screenPadding,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Lock reset badge
                    Center(
                      child: Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: AppColors.primaryGlowShadow,
                        ),
                        child: Icon(
                          _successMessage != null
                              ? Icons.mark_email_read_outlined
                              : Icons.lock_reset_rounded,
                          size: 40,
                          color: AppColors.pureWhite,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    Text(
                      _successMessage != null
                          ? 'Check your email'
                          : 'Forgot password?',
                      style: textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _successMessage != null
                          ? 'Your password reset request has been processed.'
                          : 'Enter your email address and we will prepare reset instructions.',
                      style: textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xxl),

                    Container(
                      padding: AppSpacing.cardPaddingLarge,
                      decoration: RemindMeTheme.cardDecoration(context),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 260),
                        child: _successMessage != null
                            ? _SuccessStateCard(
                                key: const ValueKey('reset_success'),
                                message: _successMessage!,
                                onResend: _resetFormForAnotherEmail,
                                onBackToLogin: widget.onBackToLogin,
                              )
                            : Form(
                                key: _formKey,
                                autovalidateMode:
                                    AutovalidateMode.onUserInteraction,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    if (_errorMessage != null) ...[
                                      Container(
                                        padding: const EdgeInsets.all(
                                          AppSpacing.md,
                                        ),
                                        decoration: BoxDecoration(
                                          color: colors.error
                                              .withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(
                                            AppSpacing.radiusMd,
                                          ),
                                          border: Border.all(
                                            color: colors.error
                                                .withValues(alpha: 0.4),
                                          ),
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Icon(
                                              Icons.error_outline_rounded,
                                              size: 20,
                                              color: colors.error,
                                            ),
                                            const SizedBox(
                                              width: AppSpacing.sm,
                                            ),
                                            Expanded(
                                              child: Text(
                                                _errorMessage!,
                                                style: textTheme.bodySmall
                                                    ?.copyWith(
                                                  color: colors.error,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.lg),
                                    ],
                                    TextFormField(
                                      controller: _emailController,
                                      keyboardType: TextInputType.emailAddress,
                                      textInputAction: TextInputAction.done,
                                      onFieldSubmitted: (_) => _handleReset(),
                                      decoration: const InputDecoration(
                                        labelText: 'Email address',
                                        hintText: 'you@example.com',
                                        prefixIcon: Icon(Icons.email_outlined),
                                      ),
                                      validator: Validators.email,
                                    ),
                                    const SizedBox(height: AppSpacing.xl),
                                    Container(
                                      decoration: BoxDecoration(
                                        gradient: AppColors.primaryGradient,
                                        borderRadius: BorderRadius.circular(
                                          AppSpacing.radiusMd,
                                        ),
                                        boxShadow: AppColors.primaryGlowShadow,
                                      ),
                                      child: FilledButton(
                                        onPressed:
                                            _isSubmitting ? null : _handleReset,
                                        style: FilledButton.styleFrom(
                                          backgroundColor: Colors.transparent,
                                          disabledBackgroundColor:
                                              Colors.transparent,
                                          shadowColor: Colors.transparent,
                                        ),
                                        child: _isSubmitting
                                            ? const SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2.2,
                                                  valueColor:
                                                      AlwaysStoppedAnimation<
                                                          Color>(
                                                    AppColors.pureWhite,
                                                  ),
                                                ),
                                              )
                                            : const Text('Send reset link'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.lg),
                    TextButton.icon(
                      onPressed: widget.onBackToLogin,
                      icon: const Icon(Icons.arrow_back_rounded, size: 18),
                      label: const Text('Back to login'),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Flexible(
                          child: Text(
                            'Demo Auth Mode • No real emails are sent',
                            style: textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SuccessStateCard extends StatelessWidget {
  const _SuccessStateCard({
    super.key,
    required this.message,
    required this.onResend,
    required this.onBackToLogin,
  });

  final String message;
  final VoidCallback onResend;
  final VoidCallback onBackToLogin;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.success.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(
              color: AppColors.success.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.check_circle_outline_rounded,
                size: 22,
                color: AppColors.success,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  message,
                  style: textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        FilledButton(
          onPressed: onBackToLogin,
          child: const Text('Return to login'),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton(
          onPressed: onResend,
          child: const Text('Try another email'),
        ),
      ],
    );
  }
}
