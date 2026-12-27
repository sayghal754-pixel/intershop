import 'dart:math';

/// С этой ширины экрана включается «десктопная» раскладка сайта.
const wideLayoutWidth = 720.0;

const _maxContentWidth = 1200.0;

/// Боковой отступ, при котором содержимое стоит по центру широкого экрана.
double pagePadding(double width) => max(16, (width - _maxContentWidth) / 2);
