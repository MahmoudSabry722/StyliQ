import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/locale/app_strings.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/styliq_colors.dart';
import '../../../core/widgets/styliq_widgets.dart';
import '../auth_error_text.dart';
import '../cubit/auth_cubit.dart';
import '../domain/auth_error.dart';
import '../widgets/auth_error_banner.dart';

/// Forgot / Reset Password (Figma: Forgot Password Screen, node 30-520).
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();
  bool _resetPending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        maybeReadCubit<AuthCubit>(context)?.clearError();
      }
    });
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    final cubit = context.read<AuthCubit>();
    cubit.clearError();
    final email = _email.text.trim();
    if (email.isEmpty) {
      cubit.reportLocalError(AuthErrorCode.emptyEmail);
      return;
    }
    _resetPending = true;
    cubit.sendPasswordReset(email);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          children: [
            const SizedBox(height: 8),
            const StyliQTopBar(),
            const SizedBox(height: 28),
            Center(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration:
                        BoxDecoration(color: c.surface, shape: BoxShape.circle),
                    child: Center(
                      child: Icon(Icons.lock_person_outlined,
                          size: 34, color: c.accentStrong),
                    ),
                  ),
                  PositionedDirectional(
                    top: -2,
                    end: -2,
                    child: CircleAvatar(
                      radius: 13,
                      backgroundColor: c.accentStrong,
                      child: Icon(Icons.add, size: 14, color: c.onAccent),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lock_outline, size: 12, color: c.accentStrong),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      l10n.tr('STYLIQ VAULT ACCESS', 'دخول خزنة StyliQ'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: l10n.caps.copyWith(color: c.accentStrong),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.tr('Reset Password', 'إعادة تعيين كلمة المرور'),
              textAlign: TextAlign.center,
              style: l10n.style(
                  AppTextStyles.displayMedium.copyWith(color: c.textPrimary)),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.tr(
                'Enter your registered email address and we\'ll send you a secure link and code to recover your account.',
                'أدخل بريدك الإلكتروني المسجّل وسنرسل لك رابطاً ورمزاً آمناً لاستعادة حسابك.',
              ),
              textAlign: TextAlign.center,
              style: l10n
                  .style(AppTextStyles.body.copyWith(color: c.textSecondary)),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: c.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AtelierField(
                    label: l10n.tr('Email Address', 'البريد الإلكتروني'),
                    hint: 'curator@styli-q.com',
                    icon: Icons.mail_outline,
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.verified_user_outlined,
                            size: 16, color: c.accentStrong),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.tr(
                              'Encrypted authentication link expires in 15 minutes. High-fashion wardrobe privacy guaranteed.',
                              'ينتهي رابط المصادقة المشفّر خلال ١٥ دقيقة. خصوصية خزانتك مضمونة بالكامل.',
                            ),
                            style: l10n.style(AppTextStyles.body
                                .copyWith(color: c.textSecondary)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            BlocConsumer<AuthCubit, AuthState>(
              listenWhen: (previous, current) =>
                  previous.status != current.status ||
                  previous.error != current.error,
              listener: (context, state) {
                if (_resetPending &&
                    state.status == AuthStatus.idle &&
                    !state.hasError) {
                  _resetPending = false;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.tr(
                        'Password reset link sent. Check your inbox.',
                        'تم إرسال رابط إعادة تعيين كلمة المرور. تفقد بريدك الإلكتروني.',
                      )),
                    ),
                  );
                } else if (state.status == AuthStatus.failure) {
                  _resetPending = false;
                }
              },
              builder: (context, state) {
                final error = state.error;
                return Column(
                  children: [
                    if (error != null)
                      AuthErrorBanner(message: authErrorText(l10n, error)),
                    PillButton(
                      label: state.status == AuthStatus.submitting
                          ? l10n.tr('Sending…', 'جارٍ الإرسال…')
                          : l10n.tr('Send Reset Link', 'إرسال رابط الاستعادة'),
                      showArrow: true,
                      onPressed: state.status != AuthStatus.submitting
                          ? _submit
                          : null,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      'assets/images/auth_fit.jpg',
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Container(width: 64, height: 64, color: c.accent),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.tr('CONCIERGE PROTECTION', 'حماية الكونسيرج'),
                          style: l10n.caps.copyWith(color: c.accentStrong),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.tr('Preserving Your Curation',
                              'حفظ تنسيقاتك الخاصة'),
                          style: l10n.style(AppTextStyles.headlineSerif
                              .copyWith(color: c.textPrimary)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.tr(
                            'Personalized AI measurements and virtual archiving stay sealed.',
                            'تبقى مقاساتك الذكية وأرشيفك الرقمي محفوظين بأمان.',
                          ),
                          style: l10n.style(AppTextStyles.body
                              .copyWith(color: c.textSecondary)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.tr('Remember your password? ', 'تذكّرت كلمة المرور؟ '),
                  style: l10n.style(
                      AppTextStyles.body.copyWith(color: c.textSecondary)),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Text(
                    l10n.tr('Back to Login', 'العودة لتسجيل الدخول'),
                    style: l10n.style(
                        AppTextStyles.link.copyWith(color: c.textPrimary)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.headset_mic_outlined,
                    size: 14, color: c.accentStrong),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    l10n.tr(
                      'Need personal assistance? Contact StyliQ Concierge',
                      'تحتاج مساعدة شخصية؟ تواصل مع كونسيرج StyliQ',
                    ),
                    style: l10n.style(
                        AppTextStyles.body.copyWith(color: c.textSecondary)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
