import 'package:flutter/material.dart';
import '../utils/theme.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;
  final bool isOutlined;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? textColor;

  const CustomButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
    this.icon,
    this.backgroundColor,
    this.textColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ?? 
        (isOutlined ? Colors.transparent : AppTheme.primaryGreen);
    final fgColor = textColor ?? 
        (isOutlined ? AppTheme.primaryGreen : Colors.white);

    return Container(
      decoration: isOutlined 
        ? BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [
                AppTheme.primaryGreen.withOpacity(0.3),
                AppTheme.primaryPurple.withOpacity(0.3),
              ],
            ),
          )
        : BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: AppTheme.buttonGradient,
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryGreen.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isLoading)
                  Container(
                    width: 20,
                    height: 20,
                    margin: const EdgeInsets.only(right: 12),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(fgColor),
                    ),
                  )
                else if (icon != null) ...[
                  Icon(icon, color: fgColor, size: 20),
                  const SizedBox(width: 8),
                ],
                Text(
                  text,
                  style: TextStyle(
                    color: fgColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ControlButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final bool isActive;
  final String? label;
  final Color activeColor;
  final Color inactiveColor;

  const ControlButton({
    Key? key,
    required this.icon,
    required this.onPressed,
    this.isActive = true,
    this.label,
    this.activeColor = AppTheme.primaryGreen,
    this.inactiveColor = Colors.red,
  }) : super(key: key);

  @override
Widget build(BuildContext context) {
  final String? currentLabel = label;  // Локальная переменная для promotion
  
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: isActive 
            ? LinearGradient(
                colors: [
                  activeColor.withOpacity(0.2),
                  activeColor.withOpacity(0.1),
                ],
              )
            : LinearGradient(
                colors: [
                  inactiveColor.withOpacity(0.3),
                  inactiveColor.withOpacity(0.2),
                ],
              ),
          border: Border.all(
            color: isActive ? activeColor : inactiveColor,
            width: 2,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Icon(
                icon,
                color: isActive ? activeColor : inactiveColor,
                size: 28,
              ),
            ),
          ),
        ),
      ),
      if (currentLabel != null) ...[  // Используем локальную переменную
        const SizedBox(height: 4),
        Text(
          currentLabel,  // Теперь тип String, не String?
          style: TextStyle(
            color: isActive ? AppTheme.textSecondary : inactiveColor,
            fontSize: 12,
          ),
        ),
      ],
    ],
  );
}
}