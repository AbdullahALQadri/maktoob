part of 'app_text_field.dart';

class _AppTextFieldState extends State<AppTextField> {
  /// A phone number, an email or a web address: written left to right.
  bool get _latin =>
      widget.keyboardType == TextInputType.phone ||
      widget.keyboardType == TextInputType.emailAddress ||
      widget.keyboardType == TextInputType.url;

  bool _obscureText = true;
  late FocusNode _focusNode;
  bool _isFocused = false;

  bool _ownsNode = false;

  @override
  void initState() {
    super.initState();
    _ownsNode = widget.focusNode == null;
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      final oldNode = _focusNode;
      final shouldDisposeOldNode = _ownsNode;

      oldNode.removeListener(_handleFocusChange);

      _ownsNode = widget.focusNode == null;
      _focusNode = widget.focusNode ?? FocusNode();
      _focusNode.addListener(_handleFocusChange);

      // Defer disposal to allow framework to finish updating child widgets
      if (shouldDisposeOldNode) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          oldNode.dispose();
        });
      }
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    if (_ownsNode) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  void _handleFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.labelText != null) ...[
          Text(
            widget.labelText!,
            style: TextStyle(
              fontFamily: AppStrings.fontFamily,
              fontSize: context.dynamicWidth(0.035),
              fontWeight: FontWeight.w500,
              color: context.textTertiary,
            ),
          ),
          SizedBox(height: context.dynamicHeight(0.01)),
        ],
        TextFormField(
          controller: widget.controller,
          focusNode: _focusNode,
          initialValue: widget.controller == null ? widget.initialValue : null,
          keyboardType: widget.keyboardType,
          // Numbers and addresses read left to right in Arabic too (+970…).
          textDirection: _latin ? TextDirection.ltr : null,
          textInputAction: widget.textInputAction,
          validator: widget.validator,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onSubmitted,
          onTap: widget.onTap,
          obscureText: widget.isPassword ? _obscureText : false,
          readOnly: widget.readOnly,
          enabled: widget.enabled,
          autofocus: widget.autofocus,
          maxLines: widget.isPassword ? 1 : widget.maxLines,
          minLines: widget.minLines,
          maxLength: widget.maxLength,
          textAlign: widget.textAlign,
          inputFormatters: widget.inputFormatters,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          cursorColor: AppColors.primaryColor,
          style: TextStyle(
            fontFamily: AppStrings.fontFamily,
            fontSize: context.dynamicWidth(0.04),
            fontWeight: FontWeight.w400,
            color: context.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintTextDirection: _latin ? TextDirection.ltr : null,
            hintStyle: TextStyle(
              fontFamily: AppStrings.fontFamily,
              fontSize: context.dynamicWidth(0.04),
              fontWeight: FontWeight.w400,
              color: context.hintColor,
            ),
            errorText: widget.errorText,
            helperText: widget.helperText,
            helperStyle: TextStyle(
              fontFamily: AppStrings.fontFamily,
              fontSize: context.dynamicWidth(0.029),
              color: context.iconSecondary,
            ),
            counterText: widget.showCounter ? null : '',
            filled: true,
            fillColor: widget.fillColor ?? context.inputFill,
            contentPadding: widget.contentPadding ??
                EdgeInsets.symmetric(
                  horizontal: context.dynamicWidth(0.04),
                  vertical: context.dynamicHeight(0.02),
                ),
            prefixIcon: _buildPrefixIcon(context),
            suffixIcon: _buildSuffixIcon(context),
            border: _buildBorder(context, context.borderColor),
            enabledBorder: _buildBorder(context, widget.borderColor ?? context.borderColor),
            focusedBorder: _buildBorder(
              context,
              widget.focusedBorderColor ?? AppColors.primaryColor,
              width: 1.5,
            ),
            errorBorder: _buildBorder(context, AppColors.red500),
            focusedErrorBorder: _buildBorder(context, AppColors.red500, width: 1.5),
            disabledBorder: _buildBorder(context, context.borderColor),
          ),
        ),
      ],
    );
  }

  Widget? _buildPrefixIcon(BuildContext context) {
    if (widget.prefix != null) {
      return Padding(
        padding: EdgeInsetsDirectional.only(
          start: context.dynamicWidth(0.029),
          end: context.dynamicWidth(0.021),
        ),
        child: widget.prefix,
      );
    }
    if (widget.prefixIcon != null) {
      return Padding(
        padding: EdgeInsetsDirectional.only(
          start: context.dynamicWidth(0.029),
          end: context.dynamicWidth(0.021),
        ),
        child: Icon(
          widget.prefixIcon,
          size: context.dynamicWidth(0.056),
          color: _isFocused ? AppColors.primaryColor : context.iconDefault,
        ),
      );
    }
    return null;
  }

  Widget? _buildSuffixIcon(BuildContext context) {
    if (widget.isPassword) {
      return GestureDetector(
        onTap: () {
          setState(() {
            _obscureText = !_obscureText;
          });
        },
        child: Padding(
          padding: EdgeInsetsDirectional.only(end: context.dynamicWidth(0.029)),
          child: Icon(
            _obscureText ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            size: context.dynamicWidth(0.056),
            color: context.iconDefault,
          ),
        ),
      );
    }
    if (widget.suffix != null) {
      return GestureDetector(
        onTap: widget.onSuffixTap,
        child: Padding(
          padding: EdgeInsetsDirectional.only(end: context.dynamicWidth(0.029)),
          child: widget.suffix,
        ),
      );
    }
    if (widget.suffixIcon != null) {
      return GestureDetector(
        onTap: widget.onSuffixTap,
        child: Padding(
          padding: EdgeInsetsDirectional.only(end: context.dynamicWidth(0.029)),
          child: Icon(
            widget.suffixIcon,
            size: context.dynamicWidth(0.056),
            color: context.iconDefault,
          ),
        ),
      );
    }
    return null;
  }

  OutlineInputBorder _buildBorder(BuildContext context, Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(context.dynamicWidth(0.029)),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
