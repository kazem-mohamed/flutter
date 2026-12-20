import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/constants.dart';
import '../providers/app_providers.dart';
import '../widgets/common.dart';
import 'discovery_screens.dart';

/// يختار شاشة البداية أو الدخول أو الرئيسية حسب حالة الحساب.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.ready) return const SplashScreen();
    if (auth.user == null) return const AuthScreen();
    return const MainShell();
  }
}

/// شاشة انتظار قصيرة أثناء فحص الجلسة المحفوظة.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                Theme.of(context).brightness == Brightness.dark
                    ? 'desgine/cue-mark-dark.svg'
                    : 'desgine/cue-mark-light.svg',
                width: 112,
              ),
              const SizedBox(height: AppSpacing.xxl),
              const CircularProgressIndicator(),
            ],
          ),
        ),
      );
}

/// نموذج مشترك لتسجيل الدخول وإنشاء الحساب.
class AuthScreen extends StatefulWidget {
  final bool register;
  const AuthScreen({super.key, this.register = false});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

/// يحتفظ بقيم النموذج ويتحقق منها قبل إرسالها إلى AuthProvider.
class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(), _email = TextEditingController();
  final _password = TextEditingController(), _confirm = TextEditingController();
  bool _showPassword = false;
  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  /// يتحقق من الحقول، ينفّذ العملية، ثم يفتح الصفحة الرئيسية عند النجاح.
  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final success = widget.register
        ? await auth.register(_name.text, _email.text, _password.text)
        : await auth.login(_email.text, _password.text);
    if (!mounted) return;
    if (!success) {
      showMessage(context, auth.error ?? 'حاول تاني.');
      return;
    }
    // يضيف رسالة ترحيب للحساب الجديد دون تعطيل الدخول إذا فشل حفظها.
    if (widget.register) {
      try {
        await context.read<NotificationsProvider>().add(
              auth.user!.id,
              'أهلًا بيك في Cue',
              'جاهز لأول سهرة سينما؟ اختار فيلمك واحجز مكانك.',
            );
      } catch (_) {
        /* Account creation succeeded; keep navigation available. */
      }
      if (!mounted) return;
    }
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.main, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: PageFrame(
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSpacing.huge),
                  SvgPicture.asset(
                    Theme.of(context).brightness == Brightness.dark
                        ? 'desgine/cue-logo-dark.svg'
                        : 'desgine/cue-logo-light.svg',
                    width: 126,
                  ),
                  const SizedBox(height: AppSpacing.huge),
                  Text(
                    widget.register ? 'ابدأ حكايتك' : 'رجعت تنوّر الشاشة',
                    style: Theme.of(context).textTheme.displayMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    widget.register
                        ? 'اعمل حسابك واحجز مقعدك في دقائق.'
                        : 'سجّل دخولك وكمل رحلتك للسينما.',
                    style: TextStyle(color: context.colors.secondaryText),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  if (widget.register) ...[
                    _fieldLabel(context, 'الاسم'),
                    TextFormField(
                      controller: _name,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        hintText: 'اسمك الكامل',
                      ),
                      validator: (v) => (v?.trim().length ?? 0) < 3
                          ? 'اكتب اسم من ٣ أحرف على الأقل.'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  _fieldLabel(context, 'الإيميل'),
                  TextFormField(
                    controller: _email,
                    textInputAction: TextInputAction.next,
                    keyboardType: TextInputType.emailAddress,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      hintText: 'name@example.com',
                    ),
                    validator: (v) => RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                            .hasMatch(v?.trim() ?? '')
                        ? null
                        : 'اكتب إيميل كامل، مثل name@example.com',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _fieldLabel(context, 'كلمة المرور'),
                  TextFormField(
                    controller: _password,
                    obscureText: !_showPassword,
                    textInputAction: widget.register
                        ? TextInputAction.next
                        : TextInputAction.done,
                    onFieldSubmitted: (_) {
                      if (!widget.register) _submit();
                    },
                    decoration: InputDecoration(
                      hintText: '٦ أحرف على الأقل',
                      suffixIcon: IconButton(
                        tooltip: _showPassword
                            ? 'إخفاء كلمة المرور'
                            : 'إظهار كلمة المرور',
                        onPressed: () =>
                            setState(() => _showPassword = !_showPassword),
                        icon: Icon(
                          _showPassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                      ),
                    ),
                    validator: (v) => (v?.length ?? 0) < 6
                        ? 'اكتب كلمة مرور من ٦ أحرف على الأقل.'
                        : null,
                  ),
                  if (widget.register) ...[
                    const SizedBox(height: AppSpacing.md),
                    _fieldLabel(context, 'تأكيد كلمة المرور'),
                    TextFormField(
                      controller: _confirm,
                      obscureText: !_showPassword,
                      decoration: const InputDecoration(
                        hintText: 'أعد كتابة كلمة المرور',
                      ),
                      validator: (v) => v != _password.text
                          ? 'كلمتا المرور مش متطابقتين.'
                          : null,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xxl),
                  PrimaryButton(
                    widget.register ? 'إنشاء حساب' : 'تسجيل الدخول',
                    onPressed: _submit,
                    loading: auth.loading,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.pushReplacementNamed(
                        context,
                        widget.register ? AppRoutes.login : AppRoutes.register,
                      ),
                      child: Text(
                        widget.register
                            ? 'عندك حساب؟ سجّل دخول'
                            : 'لسه معندكش حساب؟ اعمل حساب',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// يرسم عنوانًا موحدًا فوق حقول النموذج.
  Widget _fieldLabel(BuildContext context, String label) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
        child: Text(
          label,
          style: TextStyle(
            color: context.colors.secondaryText,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
}
