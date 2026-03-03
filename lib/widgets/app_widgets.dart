import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/themes/app_theme.dart';

class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const PrimaryButton({super.key, required this.text, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: AppComponentStyles.primaryButtonStyle,
        child: Text(text, style: AppTextStyles.buttonText),
      ),
    );
  }
}

class HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final double iconSize;
  final Color iconColor;

  const HeaderIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.iconSize = 20,
    this.iconColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: AppComponentStyles.headerIconButtonDecoration,
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Icon(icon, size: iconSize, color: iconColor),
        onPressed: onPressed,
      ),
    );
  }
}

class SimpleBackButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Color color;
  final IconData icon;
  final double iconSize;

  const SimpleBackButton({
    super.key,
    required this.onPressed,
    this.color = AppColors.textDark,
    this.icon = Icons.arrow_back_rounded,
    this.iconSize = 22,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: 'Back',
      style: IconButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: const Size(40, 40),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: Icon(icon, color: color, size: iconSize),
    );
  }
}

class CompactDetailHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final Color iconColor;
  final IconData backIcon;
  final double horizontalPadding;
  final double titleFontSize;
  final Widget? trailing;

  const CompactDetailHeader({
    super.key,
    required this.title,
    this.onBack,
    this.iconColor = AppColors.textDark,
    this.backIcon = Icons.arrow_back_rounded,
    this.horizontalPadding = 24,
    this.titleFontSize = 22,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final headerHeight = MediaQuery.of(context).padding.top + kToolbarHeight;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: SizedBox(
        height: headerHeight,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SimpleBackButton(
                  onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                  color: iconColor,
                  icon: backIcon,
                ),
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.title.copyWith(
                      fontSize: titleFontSize,
                    ),
                  ),
                ),
                trailing ?? const SizedBox(width: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PlainPageHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final double titleFontSize;
  final EdgeInsetsGeometry padding;

  const PlainPageHeader({
    super.key,
    required this.title,
    this.onBack,
    this.titleFontSize = 28,
    this.padding = const EdgeInsets.fromLTRB(20, 10, 20, 12),
  });

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: padding,
          child: Row(
            children: [
              SimpleBackButton(
                onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.title.copyWith(fontSize: titleFontSize),
                ),
              ),
              const SizedBox(width: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class PageListBody extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsetsGeometry padding;

  const PageListBody({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.fromLTRB(20, 4, 20, 24),
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ListView(padding: padding, children: children),
    );
  }
}

class PageScrollBody extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const PageScrollBody({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 4, 20, 24),
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SingleChildScrollView(padding: padding, child: child),
    );
  }
}

class DetailTextCard extends StatelessWidget {
  final String title;
  final String body;

  const DetailTextCard({super.key, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: AppComponentStyles.elevatedCardDecoration(radius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.title.copyWith(fontSize: 17, height: 1.15),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: AppTextStyles.subtitle.copyWith(
              color: AppColors.textDark,
              fontSize: 13,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class DetailIconTextCard extends StatelessWidget {
  final String title;
  final String details;
  final IconData icon;

  const DetailIconTextCard({
    super.key,
    required this.title,
    required this.details,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: AppComponentStyles.elevatedCardDecoration(radius: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: AppComponentStyles.iconContainerDecoration(
              color: AppColors.primaryBlue,
            ),
            child: Icon(icon, color: AppColors.primaryBlue, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.title.copyWith(
                    fontSize: 17,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  details,
                  style: AppTextStyles.subtitle.copyWith(
                    color: AppColors.textDark,
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SearchPageTopBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onFilterTap;
  final VoidCallback? onBack;
  final String hintText;
  final bool autofocus;

  const SearchPageTopBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onFilterTap,
    this.onBack,
    this.hintText = 'Search...',
    this.autofocus = true,
  });

  @override
  Widget build(BuildContext context) {
    final hintColor = AppColors.textGrey.withValues(alpha: 0.55);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Row(
        children: [
          SimpleBackButton(
            onPressed: onBack ?? () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              decoration: AppComponentStyles.elevatedCardDecoration(radius: 16),
              child: TextField(
                autofocus: autofocus,
                controller: controller,
                onChanged: onChanged,
                style: AppTextStyles.inputText,
                decoration: InputDecoration(
                  hintText: hintText,
                  hintStyle: AppTextStyles.hintText.copyWith(color: hintColor),
                  prefixIcon: Icon(Icons.search_rounded, color: hintColor),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 40,
            height: 40,
            decoration: AppComponentStyles.elevatedCardDecoration(radius: 12),
            child: IconButton(
              onPressed: onFilterTap,
              icon: const Icon(
                Icons.tune_rounded,
                color: AppColors.textDark,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SearchResultsHeader extends StatelessWidget {
  final String title;
  final int resultCount;

  const SearchResultsHeader({
    super.key,
    required this.title,
    required this.resultCount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTextStyles.title.copyWith(fontSize: 22)),
        Text(
          '$resultCount Results',
          style: AppTextStyles.subtitle.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.primaryBlue,
          ),
        ),
      ],
    );
  }
}

class SearchEmptyStateCard extends StatelessWidget {
  final String message;

  const SearchEmptyStateCard({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: AppComponentStyles.elevatedCardDecoration(),
      child: Text(message, style: AppTextStyles.subtitle),
    );
  }
}

class SearchResultCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String supportingText;
  final String status;
  final VoidCallback onTap;

  const SearchResultCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.supportingText,
    required this.status,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppComponentStyles.elevatedCardDecoration(radius: 16),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.title.copyWith(fontSize: 18),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      status.toUpperCase(),
                      style: AppTextStyles.subtitle.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.subtitle.copyWith(
                    color: AppColors.textDark,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  supportingText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.subtitle.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GradientPageHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? leading;
  final Widget? trailing;
  final Widget? bottom;
  final EdgeInsetsGeometry padding;

  const GradientPageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.leading,
    this.trailing,
    this.bottom,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
  });

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF16A6B3), Color(0xFF0F908E)],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: padding,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (leading != null) ...[
                        leading!,
                        const SizedBox(height: 14),
                      ],
                      Text(
                        title,
                        style: AppTextStyles.title.copyWith(
                          fontSize: 26,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: AppTextStyles.subtitle.copyWith(
                          fontSize: 14,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                      if (bottom != null) ...[
                        const SizedBox(height: 16),
                        bottom!,
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 10), trailing!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CustomTextField extends StatefulWidget {
  final String hintText;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final bool obscureText;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool readOnly;
  final VoidCallback? onTap;

  const CustomTextField({
    super.key,
    required this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.controller,
    this.keyboardType,
    this.maxLines = 1,
    this.readOnly = false,
    this.onTap,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late bool _obscureText;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscureText;
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      focusNode: _focusNode,
      onTap: widget.onTap,
      controller: widget.controller,
      keyboardType: widget.keyboardType,
      obscureText: _obscureText,
      maxLines: widget.maxLines,
      readOnly: widget.readOnly,
      style: AppTextStyles.inputText,
      cursorColor: AppColors.primaryBlue,
      decoration: AppComponentStyles.inputDecoration(
        hintText: widget.hintText,
        prefixIcon: widget.prefixIcon != null
            ? Icon(widget.prefixIcon, color: AppColors.iconColor)
            : null,
        suffixIcon: widget.obscureText
            ? IconButton(
                icon: Icon(
                  _obscureText
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: AppColors.iconColor,
                ),
                onPressed: () {
                  setState(() {
                    _obscureText = !_obscureText;
                  });
                },
              )
            : (widget.suffixIcon != null
                  ? Icon(widget.suffixIcon, color: AppColors.iconColor)
                  : null),
      ),
    );
  }
}
