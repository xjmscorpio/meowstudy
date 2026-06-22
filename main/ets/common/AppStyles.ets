// AppStyles.ets
// 全局样式常量
import { currentTheme } from './AppTheme';

// ======================================================
// 接口定义
// ======================================================
interface ColorSet {
  primary: string;
  primaryShadow: string;
  bgStart: string;
  bgEnd: string;
  cardBg: string;
  inputBg: string;
  errorBg: string;
  errorText: string;
  grayText: string;
  darkText: string;
  white: string;
}

interface RadiusSet {
  card: number;
  input: number;
  button: number;
}

interface FontSizeSet {
  input: number;
  button: number;
  switchLink: number;
  error: number;
}

interface ShadowStyle {
  radius: number;
  color: string;
  offsetY: number;
}

interface ShadowGroup {
  button: ShadowStyle;
  card: ShadowStyle;
}

interface ShadowConfig {
  radius: number;
  color: string;
  offsetY: number;
}

interface PaddingConfig {
  left: number;
  right: number;
  top: number;
  bottom: number;
}

// ======================================================
// 颜色常量
// ======================================================
export const COLORS: ColorSet = {
  primary: '#FF8C00',
  primaryShadow: '#FF8C0040',
  bgStart: '#FEF9F3',
  bgEnd: '#F5E9DA',
  cardBg: 'rgba(255, 255, 255, 0.7)',
  inputBg: '#F8F8F8',
  errorBg: '#FFF0F0',
  errorText: '#DC2626',
  grayText: '#8E8E93',
  darkText: '#1C1C1E',
  white: '#FFFFFF',
};

// ======================================================
// 圆角常量
// ======================================================
export const RADIUS: RadiusSet = {
  card: 20,
  input: 14,
  button: 25,
};

// ======================================================
// 字体大小常量
// ======================================================
export const FONT_SIZE: FontSizeSet = {
  input: 15,
  button: 17,
  switchLink: 13,
  error: 13,
};

// ======================================================
// 阴影常量
// ======================================================
export const SHADOW: ShadowGroup = {
  button: {
    radius: 16,
    color: COLORS.primaryShadow,
    offsetY: 6
  },
  card: {
    radius: 40,
    color: currentTheme.shadowSoft,
    offsetY: 2
  },
};

// ======================================================
// 按钮样式常量类
// ======================================================
export class ButtonStyleConstants {
  static readonly baseFontSize: number = 17;
  static readonly baseFontWeight: number = 600;
  static readonly baseBorderRadius: number = 25;
  static readonly baseWidth: string = '100%';
  static readonly baseHeight: number = 50;
  static readonly baseShadow: ShadowConfig = {
    radius: 16,
    color: '#FF8C0040',
    offsetY: 6
  };

  static readonly primaryFontColor: string = '#FFFFFF';
  static readonly primaryBgColor: string = '#FF8C00';

  static readonly secondaryFontColor: string = '#6E6E73';
  static readonly secondaryBgColor: string = '#F0F0F0';

  static readonly swipeFontSize: number = 12;
  static readonly swipeBorderRadius: number = 10;
  static readonly startFontSize: number = 12;
  static readonly startBorderRadius: number = 10;
  static readonly startPadding: PaddingConfig = {
    left: 12,
    right: 12,
    top: 4,
    bottom: 4
  };

  static readonly editColor: string = '#34C759';
  static readonly deleteColor: string = '#FF3B30';
  static readonly startColor: string = '#FF8C00';
  static readonly whiteText: string = '#FFFFFF';
}

// ======================================================
// 背景渐变函数
// ======================================================
export function getHomeGradient(): Array<[string, number]> {
  return [
    [currentTheme.bgPrimary, 0.0],
    [currentTheme.bgTertiary, 1.0]
  ];
}