import '../../core/locale/app_strings.dart';
import 'domain/auth_error.dart';

/// Localized, user-facing copy for every [AuthErrorCode].
String authErrorText(AppL10n l10n, AuthErrorCode code) {
  switch (code) {
    case AuthErrorCode.emptyName:
      return l10n.tr('Enter your full name.', 'اكتبي اسمك الكامل.');
    case AuthErrorCode.emptyEmail:
      return l10n.tr('Enter your email address.', 'اكتبي البريد الإلكتروني.');
    case AuthErrorCode.emptyPassword:
      return l10n.tr('Enter your password.', 'اكتبي كلمة المرور.');
    case AuthErrorCode.passwordMismatch:
      return l10n.tr(
        'The two passwords do not match.',
        'كلمتا المرور غير متطابقتين.',
      );
    case AuthErrorCode.invalidEmail:
      return l10n.tr(
        'This email address is not valid.',
        'البريد الإلكتروني غير صحيح.',
      );
    case AuthErrorCode.wrongPassword:
      return l10n.tr(
        'Wrong password. Check it and try again.',
        'كلمة المرور غلط. راجعيها وحاولي تاني.',
      );
    case AuthErrorCode.userNotFound:
      return l10n.tr(
        'No account with this email. Create one first.',
        'مفيش حساب بالبريد ده. اعلمي حساب جديد الأول.',
      );
    case AuthErrorCode.emailAlreadyInUse:
      return l10n.tr(
        'This email already has an account. Log in instead.',
        'البريد ده عليه حساب بالفعل. سجّلي الدخول بدل كده.',
      );
    case AuthErrorCode.weakPassword:
      return l10n.tr(
        'Password is too weak: use at least 6 characters.',
        'كلمة المرور ضعيفة: ٦ حروف على الأقل.',
      );
    case AuthErrorCode.tooManyRequests:
      return l10n.tr(
        'Too many attempts. Wait a minute and try again.',
        'محاولات كتير. استني دقيقة وحاولي تاني.',
      );
    case AuthErrorCode.network:
      return l10n.tr(
        'No internet connection. Check it and try again.',
        'مفيش اتصال بالإنترنت. راجعيه وحاولي تاني.',
      );
    case AuthErrorCode.userDisabled:
      return l10n.tr(
        'This account has been disabled.',
        'الحساب ده متوقف.',
      );
    case AuthErrorCode.unknown:
      return l10n.tr(
        'Something went wrong. Try again.',
        'حصل خطأ. حاولي تاني.',
      );
  }
}
