// AppTheme.ets
// 全新主题系统（情绪化设计体系）

export const DEFAULT_THEME_KEY: string = 'SeaSaltTheme';

export interface ThemeConfig {
  key: string;
  displayName: string;
  description: string;
  isDark: boolean;
  bgPrimary: string;
  bgSecondary: string;
  bgTertiary: string;
  bgCircle: string;
  surface: string;
  surfaceElevated: string;
  surfaceFloating: string;
  glassLight: string;
  glassMedium: string;
  glassHeavy: string;
  primary: string;
  primaryHover: string;
  primaryActive: string;
  textPrimary: string;
  textSecondary: string;
  textTertiary: string;
  textInverse: string;
  borderLight: string;
  borderMedium: string;
  divider: string;
  shadowSoft: string;
  shadowMedium: string;
  shadowStrong: string;
  shadowRadiusSmall: number;
  shadowRadiusMedium: number;
  shadowRadiusLarge: number;
  glowWarm: string;
  glowCool: string;
  success: string;
  warning: string;
  danger: string;
  navBarBg: string;
  tabBarBg: string;
  navIcon: string;
  navIconActive: string;
  radiusSmall: number;
  radiusMedium: number;
  radiusLarge: number;
  radiusXLarge: number;
}

// ======================================================
// Theme 1：海盐芝士（免费·默认）
// ======================================================
export const SeaSaltTheme: ThemeConfig = {
  key: 'SeaSaltTheme',
  displayName: '海盐芝士',
  description: '清爽干净的蓝白配色，像海风拂过书页',
  isDark: true,
  bgPrimary: '#F5F7FA',
  bgSecondary: '#EEF2F7',
  bgTertiary: '#E4E9F0',
  bgCircle: '#DCE3EC',

  surface: '#FFFFFF',
  surfaceElevated: '#FCFDFE',
  surfaceFloating: 'rgba(255,255,255,0.92)',

  glassLight: 'rgba(255,255,255,0.55)',
  glassMedium: 'rgba(255,255,255,0.72)',
  glassHeavy: 'rgba(255,255,255,0.88)',

  primary: '#5B9BD5',
  primaryHover: '#4A8CC7',
  primaryActive: '#3B7CB8',

  textPrimary: '#2C3E50',
  textSecondary: '#6B8299',
  textTertiary: '#A0B4C8',
  textInverse: '#FFFFFF',

  borderLight: 'rgba(80,100,140,0.08)',
  borderMedium: 'rgba(80,100,140,0.16)',
  divider: 'rgba(80,100,140,0.6)',

  shadowSoft: 'rgba(80,100,140,0.06)',
  shadowMedium: 'rgba(80,100,140,0.10)',
  shadowStrong: 'rgba(0,0,0,0.35)',
  shadowRadiusSmall: 6,
  shadowRadiusMedium: 14,
  shadowRadiusLarge: 24,

  glowWarm: 'rgba(200,220,240,0.25)',
  glowCool: 'rgba(180,210,240,0.35)',

  success: '#6DBF7A',
  warning: '#E8A44C',
  danger: '#E07B6E',

  navBarBg: 'rgba(245,247,250,0.84)',
  tabBarBg: 'rgba(255,255,255,0.90)',
  navIcon: 'rgba(44,62,80,0.55)',
  navIconActive: '#5B9BD5',

  radiusSmall: 12,
  radiusMedium: 18,
  radiusLarge: 28,
  radiusXLarge: 36
};

// ======================================================
// Theme 2：深夜暖灯（免费）
// ======================================================
export const NightLampTheme: ThemeConfig = {
  key: 'NightLampTheme',
  displayName: '深夜暖灯',
  description: '深夜台灯下，猫咪安静陪伴学习',
  isDark: true,

  bgPrimary: '#23262C',
  bgSecondary: '#1E2127',
  bgTertiary: '#181B20',
  bgCircle: '#2E3540',

  surface: '#2C3138',
  surfaceElevated: '#343941',
  surfaceFloating: '#3A404A',

  glassLight: 'rgba(58,64,74,0.82)',
  glassMedium: 'rgba(58,64,74,0.90)',
  glassHeavy: 'rgba(58,64,74,0.98)',

  primary: '#D4883C',
  primaryHover: '#C77A30',
  primaryActive: '#B86B28',

  textPrimary: '#F5E7D0',
  textSecondary: '#D8C5A5',
  textTertiary: '#B49C78',
  textInverse: '#1A1D24',

  borderLight: 'rgba(255,255,255,0.05)',
  borderMedium: 'rgba(255,255,255,0.10)',
  divider: 'rgba(255,255,255,0.6)',

  shadowSoft: 'rgba(0,0,0,0.18)',
  shadowMedium: 'rgba(0,0,0,0.28)',
  shadowStrong: 'rgba(0,0,0,0.42)',
  shadowRadiusSmall: 8,
  shadowRadiusMedium: 18,
  shadowRadiusLarge: 32,

  glowWarm: 'rgba(244,194,122,0.10)',
  glowCool: 'rgba(120,140,255,0.04)',

  success: '#7FB98A',
  warning: '#F4C27A',
  danger: '#D9897D',

  navBarBg: '#1E2127',
  tabBarBg: '#23262C',
  navIcon: 'rgba(74,111,165,0.55)',
  navIconActive: '#D4883C',

  radiusSmall: 12,
  radiusMedium: 18,
  radiusLarge: 28,
  radiusXLarge: 36
};

// ======================================================
// Theme 3：晨光奶油（VIP）
// ======================================================
export const MorningCreamTheme: ThemeConfig = {
  key: 'MorningCreamTheme',
  displayName: '晨光奶油',
  description: '像清晨阳光照进房间一样温暖柔和',
  isDark: false,

  bgPrimary: '#FFFDF9',
  bgSecondary: '#FFF8F1',
  bgTertiary: '#F8F1E7',
  bgCircle: '#E8E0D5',

  surface: '#FFFFFF',
  surfaceElevated: '#FFFCF8',
  surfaceFloating: 'rgba(255,255,255,0.92)',

  glassLight: 'rgba(255,255,255,0.55)',
  glassMedium: 'rgba(255,255,255,0.72)',
  glassHeavy: 'rgba(255,255,255,0.88)',

  primary: '#F2B56B',
  primaryHover: '#EAA556',
  primaryActive: '#D98C4B',

  textPrimary: '#4A4036',
  textSecondary: '#8A7B6A',
  textTertiary: '#B6AA9E',
  textInverse: '#FFFFFF',

  borderLight: 'rgba(120,100,80,0.08)',
  borderMedium: 'rgba(120,100,80,0.16)',
  divider: 'rgba(120,100,80,0.6)',

  shadowSoft: 'rgba(120,110,100,0.06)',
  shadowMedium: 'rgba(120,110,100,0.10)',
  shadowStrong: 'rgba(120,110,100,0.16)',
  shadowRadiusSmall: 6,
  shadowRadiusMedium: 14,
  shadowRadiusLarge: 24,

  glowWarm: 'rgba(255,220,180,0.35)',
  glowCool: 'rgba(255,255,255,0.45)',

  success: '#7DBB8A',
  warning: '#F4B860',
  danger: '#E58B7B',

  navBarBg: 'rgba(255,253,249,0.82)',
  tabBarBg: 'rgba(255,255,255,0.90)',
  navIcon: 'rgba(74,64,54,0.55)',
  navIconActive: '#F2B56B',

  radiusSmall: 12,
  radiusMedium: 18,
  radiusLarge: 28,
  radiusXLarge: 36
};

// ======================================================
// Theme 4：森林小屋（VIP）
// ======================================================
export const ForestCabinTheme: ThemeConfig = {
  key: 'ForestCabinTheme',
  displayName: '森林小屋',
  description: '像抱着猫咪在森林木屋里安静看书',
  isDark: true,

  bgPrimary: '#F6F5F1',
  bgSecondary: '#EEF1EA',
  bgTertiary: '#E5EADF',
  bgCircle: '#E2E8DF',

  surface: '#FFFFFF',
  surfaceElevated: '#FAFBF8',
  surfaceFloating: 'rgba(255,255,255,0.90)',

  glassLight: 'rgba(255,255,255,0.52)',
  glassMedium: 'rgba(255,255,255,0.68)',
  glassHeavy: 'rgba(255,255,255,0.86)',

  primary: '#7BA27A',
  primaryHover: '#6D946C',
  primaryActive: '#5F8D68',

  textPrimary: '#3F463F',
  textSecondary: '#6E776E',
  textTertiary: '#A2AAA2',
  textInverse: '#FFFFFF',

  borderLight: 'rgba(80,100,80,0.08)',
  borderMedium: 'rgba(80,100,80,0.16)',
  divider: 'rgba(80,100,80,0.6)',

  shadowSoft: 'rgba(80,100,80,0.06)',
  shadowMedium: 'rgba(80,100,80,0.10)',
  shadowStrong: 'rgba(80,100,80,0.5)',
  shadowRadiusSmall: 6,
  shadowRadiusMedium: 14,
  shadowRadiusLarge: 24,

  glowWarm: 'rgba(210,190,160,0.18)',
  glowCool: 'rgba(190,220,200,0.24)',

  success: '#6FA77A',
  warning: '#D9A45B',
  danger: '#C97D6A',

  navBarBg: 'rgba(246,245,241,0.84)',
  tabBarBg: 'rgba(255,255,255,0.88)',
  navIcon: 'rgba(63,70,63,0.55)',
  navIconActive: '#7BA27A',

  radiusSmall: 12,
  radiusMedium: 18,
  radiusLarge: 28,
  radiusXLarge: 36
};

// ======================================================
// Theme 5：极简纯白（VIP）
// ======================================================
export const MinimalWhiteTheme: ThemeConfig = {
  key: 'MinimalWhiteTheme',
  displayName: '极简纯白',
  description: '干净利落、大留白，适合效率型界面',
  isDark: false,

  bgPrimary: '#FFFFFF',
  bgSecondary: '#F8F8F8',
  bgTertiary: '#F0F0F0',
  bgCircle: '#EBEBEB',

  surface: '#FFFFFF',
  surfaceElevated: '#FCFCFC',
  surfaceFloating: 'rgba(255,255,255,0.92)',

  glassLight: 'rgba(255,255,255,0.55)',
  glassMedium: 'rgba(255,255,255,0.75)',
  glassHeavy: 'rgba(255,255,255,0.92)',

  primary: '#fce680',
  primaryHover: '#fce068',
  primaryActive: '#58b75c',

  textPrimary: '#593919',
  textSecondary: '#8E8E93',
  textTertiary: '#B0B0B0',
  textInverse: '#593919',

  borderLight: 'rgba(0,0,0,0.06)',
  borderMedium: 'rgba(0,0,0,0.10)',
  divider: 'rgba(0,0,0,0.6)',

  shadowSoft: 'rgba(0,0,0,0.04)',
  shadowMedium: 'rgba(0,0,0,0.06)',
  shadowStrong: 'rgba(0,0,0,0.10)',
  shadowRadiusSmall: 6,
  shadowRadiusMedium: 10,
  shadowRadiusLarge: 20,

  glowWarm: 'rgba(255,190,122,0.12)',
  glowCool: 'rgba(255,255,255,0.30)',

  success: '#58b75c',
  warning: '#fce680',
  danger: '#FF3B30',

  navBarBg: 'rgba(255,255,255,0.82)',
  tabBarBg: 'rgba(255,255,255,0.90)',
  navIcon: 'rgba(89,57,25,0.55)',
  navIconActive: '#58b75c',

  radiusSmall: 12,
  radiusMedium: 18,
  radiusLarge: 22,
  radiusXLarge: 28
};

// ======================================================
// Theme 6：雨天书屋（VIP）
// ======================================================
export const RainyStudyTheme: ThemeConfig = {
  key: 'RainyStudyTheme',
  displayName: '雨天书屋',
  description: '像雨天坐在窗边安静学习一样沉静温柔',
  isDark: true,

  bgPrimary: '#ECEFF3',
  bgSecondary: '#E3E8EE',
  bgTertiary: '#D8DFE7',
  bgCircle: '#C9D2DC',

  surface: '#F7F9FC',
  surfaceElevated: '#FFFFFF',
  surfaceFloating: 'rgba(247,249,252,0.94)',

  glassLight: 'rgba(255,255,255,0.50)',
  glassMedium: 'rgba(255,255,255,0.72)',
  glassHeavy: 'rgba(255,255,255,0.90)',

  primary: '#7C9AB0',
  primaryHover: '#6F8EA5',
  primaryActive: '#5F7D94',

  textPrimary: '#4A5563',
  textSecondary: '#7B8794',
  textTertiary: '#A3ADB8',
  textInverse: '#FFFFFF',

  borderLight: 'rgba(100,120,140,0.08)',
  borderMedium: 'rgba(100,120,140,0.16)',
  divider: 'rgba(100,120,140,0.60)',

  shadowSoft: 'rgba(80,90,110,0.05)',
  shadowMedium: 'rgba(80,90,110,0.10)',
  shadowStrong: 'rgba(0,0,0,0.35)',
  shadowRadiusSmall: 8,
  shadowRadiusMedium: 18,
  shadowRadiusLarge: 30,

  glowWarm: 'rgba(255,220,180,0.08)',
  glowCool: 'rgba(170,190,220,0.18)',

  success: '#6F9E87',
  warning: '#D8A56D',
  danger: '#C9857A',

  navBarBg: 'rgba(236,239,243,0.88)',
  tabBarBg: 'rgba(247,249,252,0.92)',
  navIcon: 'rgba(74,85,99,0.55)',
  navIconActive: '#7C9AB0',

  radiusSmall: 12,
  radiusMedium: 20,
  radiusLarge: 30,
  radiusXLarge: 40
};

// ======================================================
// Theme 7：樱花奶昔（VIP）
// ======================================================
export const SakuraMilkshakeTheme: ThemeConfig = {
  key: 'SakuraMilkshakeTheme',
  displayName: '樱花奶昔',
  description: '春天樱花氛围，温柔治愈，少女感十足',
  isDark: false,

  bgPrimary: '#FFF8FA',
  bgSecondary: '#FFF1F5',
  bgTertiary: '#FCE7EE',
  bgCircle: '#F7DDEE',

  surface: '#FFFFFF',
  surfaceElevated: '#FFF7FB',
  surfaceFloating: 'rgba(255,255,255,0.92)',

  glassLight: 'rgba(255,255,255,0.55)',
  glassMedium: 'rgba(255,255,255,0.72)',
  glassHeavy: 'rgba(255,255,255,0.88)',

  primary: '#F5A9B8',
  primaryHover: '#EC95A8',
  primaryActive: '#E27F95',

  textPrimary: '#6A4D57',
  textSecondary: '#A17C89',
  textTertiary: '#CBA3B2',
  textInverse: '#FFFFFF',

  borderLight: 'rgba(120,100,100,0.08)',
  borderMedium: 'rgba(120,100,100,0.16)',
  divider: 'rgba(120,100,100,0.6)',

  shadowSoft: 'rgba(120,100,100,0.06)',
  shadowMedium: 'rgba(120,100,100,0.10)',
  shadowStrong: 'rgba(120,100,100,0.16)',
  shadowRadiusSmall: 6,
  shadowRadiusMedium: 14,
  shadowRadiusLarge: 24,

  glowWarm: 'rgba(255,190,200,0.35)',
  glowCool: 'rgba(255,230,240,0.45)',

  success: '#7DBB8A',
  warning: '#F4B860',
  danger: '#E58B7B',

  navBarBg: 'rgba(255,248,250,0.82)',
  tabBarBg: 'rgba(255,255,255,0.90)',
  navIcon: 'rgba(106,77,87,0.55)',
  navIconActive: '#F5A9B8',

  radiusSmall: 12,
  radiusMedium: 18,
  radiusLarge: 28,
  radiusXLarge: 36
};

// ======================================================
// Theme 8：焦糖拿铁（VIP）
// ======================================================
export const CaramelLatteTheme: ThemeConfig = {
  key: 'CaramelLatteTheme',
  displayName: '焦糖拿铁',
  description: '咖啡馆氛围，木质暖棕，高级温暖感',
  isDark: true,

  bgPrimary: '#FAF6F0',
  bgSecondary: '#F3ECE2',
  bgTertiary: '#E8DDCF',
  bgCircle: '#E2D6C8',

  surface: '#FFFDFC',
  surfaceElevated: '#FEFBF7',
  surfaceFloating: 'rgba(255,255,255,0.92)',

  glassLight: 'rgba(255,255,255,0.55)',
  glassMedium: 'rgba(255,255,255,0.72)',
  glassHeavy: 'rgba(255,255,255,0.88)',

  primary: '#B7794B',
  primaryHover: '#A96A3E',
  primaryActive: '#965A31',

  textPrimary: '#4A3528',
  textSecondary: '#8C7363',
  textTertiary: '#B59A87',
  textInverse: '#FFFFFF',

  borderLight: 'rgba(120,100,80,0.08)',
  borderMedium: 'rgba(120,100,80,0.16)',
  divider: 'rgba(120,100,80,0.6)',

  shadowSoft: 'rgba(80,60,50,0.06)',
  shadowMedium: 'rgba(80,60,50,0.10)',
  shadowStrong: 'rgba(80,60,50,0.16)',
  shadowRadiusSmall: 6,
  shadowRadiusMedium: 14,
  shadowRadiusLarge: 24,

  glowWarm: 'rgba(220,180,150,0.35)',
  glowCool: 'rgba(200,180,160,0.25)',

  success: '#6DBF7A',
  warning: '#F4B860',
  danger: '#E07B6E',

  navBarBg: 'rgba(250,246,240,0.82)',
  tabBarBg: 'rgba(255,255,255,0.90)',
  navIcon: 'rgba(74,53,40,0.55)',
  navIconActive: '#B7794B',

  radiusSmall: 12,
  radiusMedium: 18,
  radiusLarge: 28,
  radiusXLarge: 36
};

// ======================================================
// Theme 9：薰衣草浅紫（VIP）
// ======================================================
export const LavenderLightTheme: ThemeConfig = {
  key: 'LavenderLightTheme',
  displayName: '薰衣草浅紫',
  description: '梦幻浅紫配色，温柔明亮，适合白天使用',
  isDark: true,

  bgPrimary: '#FBFAFF',
  bgSecondary: '#F1EEFC',
  bgTertiary: '#E8E2F8',
  bgCircle: '#DCCFF3',

  surface: '#FFFFFF',
  surfaceElevated: '#FCFBFF',
  surfaceFloating: 'rgba(255,255,255,0.92)',

  glassLight: 'rgba(255,255,255,0.55)',
  glassMedium: 'rgba(255,255,255,0.72)',
  glassHeavy: 'rgba(255,255,255,0.88)',

  primary: '#9C7AF2',
  primaryHover: '#8D69EA',
  primaryActive: '#7C58DA',

  textPrimary: '#4A4361',
  textSecondary: '#7D7399',
  textTertiary: '#B0A7C8',
  textInverse: '#FFFFFF',

  borderLight: 'rgba(100,90,140,0.08)',
  borderMedium: 'rgba(100,90,140,0.16)',
  divider: 'rgba(100,90,140,0.6)',

  shadowSoft: 'rgba(80,70,130,0.06)',
  shadowMedium: 'rgba(80,70,130,0.10)',
  shadowStrong: 'rgba(80,70,130,0.16)',
  shadowRadiusSmall: 6,
  shadowRadiusMedium: 14,
  shadowRadiusLarge: 24,

  glowWarm: 'rgba(250,230,255,0.25)',
  glowCool: 'rgba(220,220,255,0.35)',

  success: '#7DBB8A',
  warning: '#F4B860',
  danger: '#E58B7B',

  navBarBg: 'rgba(251,250,255,0.82)',
  tabBarBg: 'rgba(255,255,255,0.90)',
  navIcon: 'rgba(74,67,97,0.55)',
  navIconActive: '#9C7AF2',

  radiusSmall: 12,
  radiusMedium: 18,
  radiusLarge: 28,
  radiusXLarge: 36
};

// ======================================================
// Theme 10：薰衣草暗紫（VIP）
// ======================================================
export const LavenderDarkTheme: ThemeConfig = {
  key: 'LavenderDarkTheme',
  displayName: '薰衣草暗紫',
  description: '夜间暗紫配色，神秘梦幻，深夜学习适用',
  isDark: true,

  bgPrimary: '#1E1A29',
  bgSecondary: '#2A2536',
  bgTertiary: '#332E44',
  bgCircle: '#3C3452',

  surface: '#2C2738',
  surfaceElevated: '#34303F',
  surfaceFloating: '#3A3648',

  glassLight: 'rgba(58,56,70,0.82)',
  glassMedium: 'rgba(58,56,70,0.90)',
  glassHeavy: 'rgba(58,56,70,0.98)',

  primary: '#9C7AF2',
  primaryHover: '#8D69EA',
  primaryActive: '#7C58DA',

  textPrimary: '#E8E2F8',
  textSecondary: '#B8B3D0',
  textTertiary: '#9C93C0',
  textInverse: '#1E1A29',

  borderLight: 'rgba(150,140,200,0.08)',
  borderMedium: 'rgba(150,140,200,0.16)',
  divider: 'rgba(180,170,220,0.6)',

  shadowSoft: 'rgba(0,0,0,0.18)',
  shadowMedium: 'rgba(0,0,0,0.28)',
  shadowStrong: 'rgba(0,0,0,0.42)',
  shadowRadiusSmall: 6,
  shadowRadiusMedium: 14,
  shadowRadiusLarge: 24,

  glowWarm: 'rgba(250,230,255,0.10)',
  glowCool: 'rgba(180,180,255,0.04)',

  success: '#7DBB8A',
  warning: '#F4B860',
  danger: '#E58B7B',

  navBarBg: '#2A2536',
  tabBarBg: '#1E1A29',
  navIcon: 'rgba(232,226,248,0.55)',
  navIconActive: '#9C7AF2',

  radiusSmall: 12,
  radiusMedium: 18,
  radiusLarge: 28,
  radiusXLarge: 36
};

// ======================================================
// Theme Map
// ======================================================
export const THEME_MAP: Record<string, ThemeConfig> = {
  "SeaSaltTheme": SeaSaltTheme,
  "NightLampTheme": NightLampTheme,
  "MorningCreamTheme": MorningCreamTheme,
  "ForestCabinTheme": ForestCabinTheme,
  "MinimalWhiteTheme": MinimalWhiteTheme,
  "RainyStudyTheme": RainyStudyTheme,
  "SakuraMilkshakeTheme": SakuraMilkshakeTheme,
  "CaramelLatteTheme": CaramelLatteTheme,
  "LavenderLightTheme": LavenderLightTheme,
  "LavenderDarkTheme": LavenderDarkTheme,
};

// ======================================================
// 当前主题（由 DEFAULT_THEME_KEY 决定默认值）
// ======================================================
const defaultThemeConfig: ThemeConfig = THEME_MAP[DEFAULT_THEME_KEY];

export let currentTheme: ThemeConfig = {
  key: defaultThemeConfig.key,
  displayName: defaultThemeConfig.displayName,
  description: defaultThemeConfig.description,
  isDark: defaultThemeConfig.isDark,
  bgPrimary: defaultThemeConfig.bgPrimary,
  bgSecondary: defaultThemeConfig.bgSecondary,
  bgTertiary: defaultThemeConfig.bgTertiary,
  bgCircle: defaultThemeConfig.bgCircle,
  surface: defaultThemeConfig.surface,
  surfaceElevated: defaultThemeConfig.surfaceElevated,
  surfaceFloating: defaultThemeConfig.surfaceFloating,
  glassLight: defaultThemeConfig.glassLight,
  glassMedium: defaultThemeConfig.glassMedium,
  glassHeavy: defaultThemeConfig.glassHeavy,
  primary: defaultThemeConfig.primary,
  primaryHover: defaultThemeConfig.primaryHover,
  primaryActive: defaultThemeConfig.primaryActive,
  textPrimary: defaultThemeConfig.textPrimary,
  textSecondary: defaultThemeConfig.textSecondary,
  textTertiary: defaultThemeConfig.textTertiary,
  textInverse: defaultThemeConfig.textInverse,
  borderLight: defaultThemeConfig.borderLight,
  borderMedium: defaultThemeConfig.borderMedium,
  divider: defaultThemeConfig.divider,
  shadowSoft: defaultThemeConfig.shadowSoft,
  shadowMedium: defaultThemeConfig.shadowMedium,
  shadowStrong: defaultThemeConfig.shadowStrong,
  shadowRadiusSmall: defaultThemeConfig.shadowRadiusSmall,
  shadowRadiusMedium: defaultThemeConfig.shadowRadiusMedium,
  shadowRadiusLarge: defaultThemeConfig.shadowRadiusLarge,
  glowWarm: defaultThemeConfig.glowWarm,
  glowCool: defaultThemeConfig.glowCool,
  success: defaultThemeConfig.success,
  warning: defaultThemeConfig.warning,
  danger: defaultThemeConfig.danger,
  navBarBg: defaultThemeConfig.navBarBg,
  tabBarBg: defaultThemeConfig.tabBarBg,
  navIcon: defaultThemeConfig.navIcon,
  navIconActive: defaultThemeConfig.navIconActive,
  radiusSmall: defaultThemeConfig.radiusSmall,
  radiusMedium: defaultThemeConfig.radiusMedium,
  radiusLarge: defaultThemeConfig.radiusLarge,
  radiusXLarge: defaultThemeConfig.radiusXLarge
};

// ======================================================
// 切换主题
// ======================================================
export function switchTheme(themeKey: string): void {
  const target: ThemeConfig | undefined = THEME_MAP[themeKey];
  if (target !== undefined) {
    currentTheme.key = target.key;
    currentTheme.displayName = target.displayName;
    currentTheme.description = target.description;
    currentTheme.isDark = target.isDark;

    currentTheme.bgPrimary = target.bgPrimary;
    currentTheme.bgSecondary = target.bgSecondary;
    currentTheme.bgTertiary = target.bgTertiary;
    currentTheme.bgCircle = target.bgCircle;

    currentTheme.surface = target.surface;
    currentTheme.surfaceElevated = target.surfaceElevated;
    currentTheme.surfaceFloating = target.surfaceFloating;

    currentTheme.glassLight = target.glassLight;
    currentTheme.glassMedium = target.glassMedium;
    currentTheme.glassHeavy = target.glassHeavy;

    currentTheme.primary = target.primary;
    currentTheme.primaryHover = target.primaryHover;
    currentTheme.primaryActive = target.primaryActive;

    currentTheme.textPrimary = target.textPrimary;
    currentTheme.textSecondary = target.textSecondary;
    currentTheme.textTertiary = target.textTertiary;
    currentTheme.textInverse = target.textInverse;

    currentTheme.borderLight = target.borderLight;
    currentTheme.borderMedium = target.borderMedium;
    currentTheme.divider = target.divider;

    currentTheme.shadowSoft = target.shadowSoft;
    currentTheme.shadowMedium = target.shadowMedium;
    currentTheme.shadowStrong = target.shadowStrong;

    currentTheme.shadowRadiusSmall = target.shadowRadiusSmall;
    currentTheme.shadowRadiusMedium = target.shadowRadiusMedium;
    currentTheme.shadowRadiusLarge = target.shadowRadiusLarge;

    currentTheme.glowWarm = target.glowWarm;
    currentTheme.glowCool = target.glowCool;

    currentTheme.success = target.success;
    currentTheme.warning = target.warning;
    currentTheme.danger = target.danger;

    currentTheme.navBarBg = target.navBarBg;
    currentTheme.tabBarBg = target.tabBarBg;
    currentTheme.navIcon = target.navIcon;
    currentTheme.navIconActive = target.navIconActive;

    currentTheme.radiusSmall = target.radiusSmall;
    currentTheme.radiusMedium = target.radiusMedium;
    currentTheme.radiusLarge = target.radiusLarge;
    currentTheme.radiusXLarge = target.radiusXLarge;
  }
}

// ======================================================
// 工具函数：根据主题深浅获取文字颜色
// ======================================================
export function getTextOnBg(isDark: boolean, textPrimaryColor: string): string {
  return isDark ? '#FFFFFF' : textPrimaryColor;
}