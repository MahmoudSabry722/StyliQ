import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/locale/app_strings.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/styliq_colors.dart';
import '../../../core/widgets/styliq_widgets.dart';
import '../../profile/cubit/profile_cubit.dart';
import '../auth_error_text.dart';
import '../cubit/auth_cubit.dart';
import '../post_auth_navigation.dart';
import '../widgets/auth_error_banner.dart';

/// Email Verification (Figma: Email Verification Screen, node 30-610).
class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  final _digits = List.generate(6, (_) => TextEditingController());
  final _focus  = List.generate(6, (_) => FocusNode());
  int _resendSeconds = 48;
  bool _canResend = false;
  bool _resendPending = false;
  Timer? _timer;

  String get _code => _digits.map((d) => d.text).join();

  @override
  void initState() {
    super.initState();
    _startCountdown();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        maybeReadCubit<AuthCubit>(context)?.clearError();
      }
    });
  }

  void _startCountdown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_resendSeconds > 0) {
          _resendSeconds--;
        } else {
          _canResend = true;
          timer.cancel();
        }
      });
    });
  }

  void _resend() {
    if (!_canResend) return;
    final cubit = context.read<AuthCubit>();
    if (cubit.state.status == AuthStatus.submitting) return;
    cubit.clearError();
    _resendPending = true;
    cubit.resendEmailVerification();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final d in _digits) {
      d.dispose();
    }
    for (final f in _focus) {
      f.dispose();
    }
    super.dispose();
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
            const Center(child: _MailEmblem()),
            const SizedBox(height: 24),
            Text(
              l10n.tr('Verify Your Email', 'تحقّق من بريدك الإلكتروني'),
              textAlign: TextAlign.center,
              style: l10n.style(
                  AppTextStyles.displayMedium.copyWith(color: c.textPrimary)),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.tr(
                'We have sent a 6-digit verification code to your email address:',
                'أرسلنا رمز تحقق مكوناً من ٦ أرقام إلى بريدك الإلكتروني:',
              ),
              textAlign: TextAlign.center,
              style: l10n
                  .style(AppTextStyles.body.copyWith(color: c.textSecondary)),
            ),
            const SizedBox(height: 14),
            Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        (maybeWatchCubit<ProfileCubit>(context)
                                    ?.state
                                    .profile
                                    .email ??
                                '')
                            .trim(),
                        style: AppTextStyles.bodyStrong
                            .copyWith(color: c.textPrimary),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Text(
                        l10n.tr('CHANGE EMAIL', 'تغيير البريد'),
                        style: l10n.caps
                            .copyWith(fontSize: 10, color: c.accentStrong),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(6, (i) {
                  final filled = _digits[i].text.isNotEmpty;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: i < 5 ? 6 : 0),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 48),
                        child: AspectRatio(
                          aspectRatio: 48 / 58,
                          child: Container(
                            decoration: BoxDecoration(
                              color: filled ? c.surface : c.card,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: filled ? c.accentStrong : c.border,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: TextField(
                              controller: _digits[i],
                              focusNode: _focus[i],
                              textAlign: TextAlign.center,
                              maxLength: 1,
                              keyboardType: TextInputType.number,
                              style: AppTextStyles.headlineSerif
                                  .copyWith(color: c.textPrimary),
                              decoration: const InputDecoration(
                                counterText: '',
                                filled: false,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                              ),
                              onChanged: (v) {
                                setState(() {});
                                if (v.isNotEmpty && i < 5) {
                                  _focus[i + 1].requestFocus();
                                }
                                if (v.isEmpty && i > 0) {
                                  _focus[i - 1].requestFocus();
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.verified_user_outlined,
                    size: 14, color: c.accentStrong),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    l10n.tr(
                      'Encrypted verification token sent via Atelier Vault',
                      'تم إرسال رمز تحقق مشفر عبر خزنة الأتيليه',
                    ),
                    style: l10n.style(
                        AppTextStyles.body.copyWith(color: c.textSecondary)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Icon(Icons.schedule, size: 14, color: c.iconSecondary),
                const SizedBox(width: 6),
                Text(
                  l10n.tr('Resend code in ', 'إعادة الإرسال خلال '),
                  style: l10n.style(
                      AppTextStyles.body.copyWith(color: c.textSecondary)),
                ),
                Text(
                  _canResend
                      ? l10n.tr('Ready', 'جاهز')
                      : '00:${_resendSeconds.toString().padLeft(2, '0')}',
                  style: l10n.style(
                      AppTextStyles.label.copyWith(color: c.accentStrong)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Center(
              child: GestureDetector(
                onTap: _canResend ? _resend : null,
                child: Text(
                  l10n.tr('Resend Verification Email', 'إعادة إرسال رسالة التحقق'),
                  style: l10n.style(AppTextStyles.link.copyWith(
                    color: _canResend ? c.accentStrong : c.textSecondary,
                    decoration: TextDecoration.none,
                  )),
                ),
              ),
            ),
            const SizedBox(height: 22),
            BlocConsumer<AuthCubit, AuthState>(
              listenWhen: (previous, current) =>
                  previous.status != current.status ||
                  previous.error != current.error,
              listener: (context, state) {
                if (state.status == AuthStatus.authenticated) {
                  _resendPending = false;
                  continueAfterAuth(context);
                  return;
                }
                if (_resendPending &&
                    state.status == AuthStatus.idle &&
                    !state.hasError) {
                  _resendPending = false;
                  setState(() {
                    _resendSeconds = 48;
                    _canResend = false;
                  });
                  _startCountdown();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.tr(
                        'Verification email sent. Please check your inbox.',
                        'تم إرسال رسالة التحقق. يرجى تفقد بريدك الإلكتروني.',
                      )),
                    ),
                  );
                } else if (state.status == AuthStatus.failure) {
                  _resendPending = false;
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
                          ? l10n.tr('Verifying…', 'جارٍ التحقق…')
                          : l10n.tr('Verify & Continue', 'تحقّق وتابع'),
                      showArrow: true,
                      onPressed: state.status != AuthStatus.submitting
                          ? () => context.read<AuthCubit>().verifyEmailCode(_code)
                          : null,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 22),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.tr('Need assistance? ', 'هل تحتاج مساعدة؟ '),
                  style: l10n.style(
                      AppTextStyles.body.copyWith(color: c.textSecondary)),
                ),
                Text(
                  l10n.tr('Contact StyliQ Concierge',
                      'تواصل مع كونسيرج StyliQ'),
                  style: l10n.style(
                      AppTextStyles.label.copyWith(color: c.accentStrong)),
                ),
                const SizedBox(width: 4),
                Icon(Icons.headset_mic_outlined,
                    size: 14, color: c.accentStrong),
              ],
            ),
            const SizedBox(height: 18),
            Center(
              child: Text(
                l10n.tr('HAUTE COUTURE AI  •  MAISON DE STYLISME',
                    'أزياء ذكية رفيعة • دار تنسيق StyliQ'),
                textAlign: TextAlign.center,
                style: l10n.style(TextStyle(
                  fontFamily: AppTextStyles.sans,
                  fontSize: 10,
                  letterSpacing: 2,
                  color: c.accent,
                )),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _MailEmblem extends StatelessWidget {
  const _MailEmblem();

  @override
  Widget build(BuildContext context) {
    final c = StyliQColors.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(color: c.surface, shape: BoxShape.circle),
          child: Center(
            child: Icon(Icons.mail_outline, size: 36, color: c.accentStrong),
          ),
        ),
        PositionedDirectional(
          top: -4,
          end: -4,
          child: CircleAvatar(
            radius: 13,
            backgroundColor: c.chipBg,
            child: Icon(Icons.auto_awesome, size: 13, color: c.accentStrong),
          ),
        ),
        PositionedDirectional(
          bottom: 2,
          start: -8,
          child: CircleAvatar(
            radius: 11,
            backgroundColor: c.card,
            child: Icon(Icons.chevron_left, size: 14, color: c.textPrimary),
          ),
        ),
      ],
    );
  }
}
