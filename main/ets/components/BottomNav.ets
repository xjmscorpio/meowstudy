// components/BottomNav.ets
// 底部导航栏，支持毛玻璃效果（鸿蒙6风格）

import { router } from '@kit.ArkUI';
import { currentTheme, getTextOnBg } from '../common/AppTheme';


@Component
export struct BottomNav {
  @Prop activePage: string = 'home';
  onPageChange?: (page: string) => void;

  @Builder
  navItem(icon: Resource, text: string, page: string) {
    Row() {
      Image(icon)
        .width(24)
        .height(24)
        .objectFit(ImageFit.Contain)
        .fillColor(this.activePage === page ? currentTheme.textPrimary : currentTheme.textTertiary)

      if (this.activePage === page) {
        Text(text)
          .fontSize(14)
          .fontWeight(700)
          .fontColor(getTextOnBg(currentTheme.isDark, currentTheme.textPrimary))
          .margin({ left: 6 })
      }
    }
    .justifyContent(FlexAlign.Center)
    .alignItems(VerticalAlign.Center)
    .height(44)
    .padding({
      left: this.activePage === page ? 18 : 12,
      right: this.activePage === page ? 18 : 12
    })
    .backgroundColor(this.activePage === page ? currentTheme.primary : Color.Transparent)
    .backdropBlur(this.activePage === page ? 4 : 0)
    .borderRadius(currentTheme.radiusLarge)
    .onClick(() => {
      if (this.activePage !== page && this.onPageChange) {
        this.onPageChange(page);
      }
    })
  }

  build() {
    Row() {
      this.navItem($rawfile('12_nav/nav_home.png'), '首页', 'home');
      this.navItem($rawfile('12_nav/nav_task.png'), '任务', 'tasks');
      this.navItem($rawfile('12_nav/nav_pomodoro.png'), '专注', 'pomodoro');
      this.navItem($rawfile('12_nav/nav_achievement.png'), '成就', 'achievements');
      this.navItem($rawfile('12_nav/nav_profile.png'), '我的', 'profile');
    }
    .width('100%')
    .height(70)
    .backgroundColor(currentTheme.tabBarBg)
    .backdropBlur(20)
    .border({ width: { top: 0.5 }, color: currentTheme.divider })
    .shadow({ radius: 8, color: currentTheme.shadowSoft, offsetY: -2 })
    .padding({ left: 8, right: 8 })
    .justifyContent(FlexAlign.SpaceEvenly)
  }
}