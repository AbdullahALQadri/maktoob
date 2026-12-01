part of 'register_screen.dart';

class _OtpVerificationDialogState extends State<_OtpVerificationDialog> {
  /// Lets the part that draws this dialog rebuild it.
  void _change(VoidCallback change) => setState(change);

  final _pinController = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _resendTimer;
  int _resendSeconds = 60;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  void _startResendTimer() {
    _resendSeconds = 60;
    _canResend = false;
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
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

  void _verifyOtp() {
    if (_pinController.text.length == 6) {
      context.read<AuthCubit>().verifyOtp(
        login: widget.phone,
        otp: _pinController.text,
        loginAfterVerify: widget.signInAfterVerify,
      );
    }
  }

  void _resendOtp() {
    if (_canResend) {
      context.read<AuthCubit>().resendOtp(login: widget.phone, purpose: 'registration');
      _startResendTimer();
      _pinController.clear();
    }
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _pinController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _buildView(context);
}

/// Static data for registration form.
class _RegisterData {
  static const governorates = [
    'Gaza',
    'North Gaza',
    'Deir al-Balah',
    'Khan Younis',
    'Rafah',
    'Jerusalem',
    'Ramallah and al-Bireh',
    'Bethlehem',
    'Hebron',
    'Jericho',
    'Nablus',
    'Jenin',
    'Tulkarm',
    'Qalqilya',
    'Salfit',
    'Tubas',
    'Other',
  ];

  static const governoratesAr = [
    'غزة',
    'شمال غزة',
    'دير البلح',
    'خان يونس',
    'رفح',
    'القدس',
    'رام الله والبيرة',
    'بيت لحم',
    'الخليل',
    'أريحا',
    'نابلس',
    'جنين',
    'طولكرم',
    'قلقيلية',
    'سلفيت',
    'طوباس',
    'أخرى',
  ];
}
