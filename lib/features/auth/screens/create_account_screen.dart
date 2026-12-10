import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/data/mock_profile.dart';
import '../../../core/locale/app_strings.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/styliq_colors.dart';
import '../../../core/widgets/styliq_widgets.dart';
import '../auth_error_text.dart';
import '../cubit/auth_cubit.dart';
import '../domain/auth_error.dart';
import '../post_auth_navigation.dart';
import '../widgets/auth_error_banner.dart';

/// Create Account (Figma: Create Account Screen, node 30-393).
class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _agree = false;
  bool _hidePassword = true;

  @override
  void initState() {
    super.initState();
    _password.addListener(_onPasswordChanged);
  }

  void _onPasswordChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _password.removeListener(_onPasswordChanged);
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    final cubit = context.read<AuthCubit>();
    cubit.clearError();
    final name = _name.text.trim();
    final email = _email.text.trim();

    if (name.isEmpty) {
      cubit.reportLocalError(AuthErrorCode.emptyName);
      return;
    }
    if (email.isEmpty) {
      cubit.reportLocalError(AuthErrorCode.emptyEmail);
      return;
    }
    if (_password.text.isEmpty) {
      cubit.reportLocalError(AuthErrorCode.emptyPassword);
      return;
    }
    if (_confirm.text.isNotEmpty && _password.text != _confirm.text) {
      cubit.reportLocalError(AuthErrorCode.passwordMismatch);
      return;
    }

    MockProfile.name = name;
    MockProfile.email = email;
    cubit.createAccount(name, email, _password.text);
  }

  int get _strength {
    final p = _password.text;
    if (p.isEmpty) return 0;
    var s = 1;
    if (p.length >= 8) s++;
    if (RegExp(r'[0-9]').hasMatch(p) && RegExp(r'[a-zA-Z]').hasMatch(p)) s++;
    if (RegExp(r'[^a-zA-Z0-9]').hasMatch(p)) s++;
    if (p.length >= 14) s++;
    return s;
  }

  @override
  Widget build(BuildContext context) {
    final l10n     = AppL10n.of(context);
    final c        = StyliQColors.of(context);
    final strength = _strength;
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          children: [
            const SizedBox(height: 8),
            const StyliQTopBar(),
            const SizedBox(height: 20),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ChipPill(
                  label: l10n.tr('ATELIER ACCESS', 'دخول الأتيليه')),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.tr('Create Your Atelier Profile', 'أنشئ ملفك في الأتيليه'),
              style: l10n.style(
                  AppTextStyles.displayMedium.copyWith(color: c.textPrimary)),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.tr(
                'Begin curating your smart wardrobe and bespoke outfit looks.',
                'ابدأ تنسيق خزانتك الذكية وإطلالاتك المخصصة.',
              ),
              style: l10n
                  .style(AppTextStyles.body.copyWith(color: c.textSecondary)),
            ),
            const SizedBox(height: 24),
            AtelierField(
              label: l10n.tr('Full Name', 'الاسم الكامل'),
              hint: l10n.tr('e.g. Elena Rostova', 'مثال: سارة المنصور'),
              icon: Icons.person_outline,
              controller: _name,
            ),
            const SizedBox(height: 16),
            AtelierField(
              label: l10n.tr('Email Address', 'البريد الإلكتروني'),
              hint: 'e.g. elena@example.com',
              icon: Icons.alternate_email,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            AtelierField(
              label: l10n.tr('Password', 'كلمة المرور'),
              hint: 'FashionCurator2025!',
              icon: Icons.lock_outline,
              controller: _password,
              obscure: _hidePassword,
              trailing: IconButton(
                icon: Icon(
                  _hidePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 19,
                  color: c.iconSecondary,
                ),
                onPressed: () =>
                    setState(() => _hidePassword = !_hidePassword),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                ...List.generate(
                  5,
                  (i) => Expanded(
                    child: Container(
                      height: 5,
                      margin: EdgeInsetsDirectional.only(end: i < 4 ? 5 : 0),
                      decoration: BoxDecoration(
                        color: i < strength ? c.accentStrong : c.border,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  strength >= 4
                      ? l10n.tr('STRONG', 'قوية')
                      : (strength >= 2
                          ? l10n.tr('FAIR', 'متوسطة')
                          : l10n.tr('WEAK', 'ضعيفة')),
                  style: l10n.caps
                      .copyWith(color: c.textSecondary, fontSize: 10),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AtelierField(
              label: l10n.tr('Confirm Password', 'تأكيد كلمة المرور'),
              hint: 'FashionCurator2025!',
              icon: Icons.verified_user_outlined,
              controller: _confirm,
              obscure: _hidePassword,
              trailing: IconButton(
                icon: Icon(
                  _hidePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 19,
                  color: c.iconSecondary,
                ),
                onPressed: () =>
                    setState(() => _hidePassword = !_hidePassword),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Checkbox(
                    value: _agree,
                    onChanged: (v) => setState(() => _agree = v ?? false),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6)),
                    side: BorderSide(color: c.border, width: 1.4),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: l10n.style(
                          AppTextStyles.body.copyWith(color: c.textSecondary)),
                      children: [
                        TextSpan(
                            text: l10n.tr('I agree to StyliQ ', 'أوافق على ')),
                        TextSpan(
                          text: l10n.tr(
                              'Terms of Service', 'شروط خدمة StyliQ'),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.underline,
                            color: c.textPrimary,
                          ),
                        ),
                        TextSpan(text: l10n.tr(' and ', ' و')),
                        TextSpan(
                          text: l10n.tr('Privacy Policy', 'سياسة الخصوصية'),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.underline,
                            color: c.textPrimary,
                          ),
                        ),
                        const TextSpan(text: '.'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            BlocConsumer<AuthCubit, AuthState>(
              listenWhen: (previous, current) =>
                  previous.status != current.status ||
                  previous.error != current.error,
              listener: (context, state) {
                if (state.status == AuthStatus.authenticated) {
                  continueAfterAuth(context);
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
                          ? l10n.tr('Creating…', 'جارٍ الإنشاء…')
                          : l10n.tr('Create Account', 'إنشاء حساب'),
                      showArrow: true,
                      onPressed: _agree && state.status != AuthStatus.submitting
                          ? _submit
                          : null,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.tr('Already have an account? ', 'لديك حساب بالفعل؟ '),
                  style: l10n.style(
                      AppTextStyles.body.copyWith(color: c.textSecondary)),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pushNamed('/login'),
                  child: Text(
                    l10n.tr('Log In', 'تسجيل الدخول'),
                    style: l10n.style(
                        AppTextStyles.link.copyWith(color: c.textPrimary)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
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
                      'assets/images/auth_tailored.jpg',
                      width: 52,
                      height: 52,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Container(width: 52, height: 52, color: c.accent),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Icon(Icons.auto_awesome,
                              size: 12, color: c.accentStrong),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              l10n.tr('BESPOKE WARDROBE AI',
                                  'ذكاء خزانة الملابس المخصص'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: l10n.caps.copyWith(color: c.accentStrong),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 4),
                        Text(
                          l10n.tr(
                            'Hyper-personalized styling suited to your silhouette',
                            'تنسيق فائق التخصيص يلائم إطلالتك وقوامك',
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
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
