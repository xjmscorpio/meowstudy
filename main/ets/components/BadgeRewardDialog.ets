// components/BadgeRewardDialog.ets
import { router } from '@kit.ArkUI';
import { CreamButton, GreenButton } from '../common/buttons';
import { currentTheme, getTextOnBg } from '../common/AppTheme';

@Component
export struct BadgeRewardDialog {
  @Prop badgeName: string;
  @Prop badgeIcon: string;
  @Prop badgeDesc: string;
  @Prop titleText: string = '获得新徽章';
  @Prop isNewBadge: boolean = true;  // ★ 新增：是否为新获得
  onClose?: () => void;
  onViewBadges?: () => void;
  onContinue?: () => void;
  @State badgeScale: number = 0.92;
  @State badgeOpacity: number = 0;
  @State badgeOffsetY: number = 0;
  private floatTimer: number = -1;

  aboutToAppear() {
    this.showReward();
  }

  aboutToDisappear() {
    this.clearTimers();
  }

  clearTimers() {
    if (this.floatTimer !== -1) {
      clearInterval(this.floatTimer);
      this.floatTimer = -1;
    }
  }

  handleViewBadges() {
    this.onClose?.();
    router.pushUrl({ url: 'pages/BadgesPage' });
  }

  handleContinue() {
    this.onContinue?.();
  }

  handleCloseBadge() {
    // ★ 收起勋章：直接关闭弹窗
    this.onClose?.();
  }

  showReward() {
    animateTo({ duration: 260, curve: Curve.EaseOut }, () => {
      this.badgeScale = 1;
      this.badgeOpacity = 1;
    });

    this.floatTimer = setInterval(() => {
      animateTo({ duration: 3500, curve: Curve.EaseInOut }, () => {
        this.badgeOffsetY = this.badgeOffsetY === 0 ? -8 : 0;
      });
    }, 3500);
  }

  build() {
    Stack() {
      // 半透明背景遮罩
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor(currentTheme.shadowStrong)
        .backdropBlur(16)
        .onClick(() => this.onClose?.())

      // 中央卡片
      Stack() {
        Image($rawfile('8_badges/bg.png'))
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover)
          .borderRadius(32)

        // ★ 勋章浮动层（只负责上下浮动）
        Stack() {
          Image($rawfile('8_badges/' + this.badgeIcon))
            .width(200)
            .objectFit(ImageFit.Contain)
            .scale({ x: this.badgeScale, y: this.badgeScale })
            .opacity(this.badgeOpacity)
        }
        .position({ x: '50%', y: '29%' })
        .translate({ x: '-50%', y: this.badgeOffsetY - 30 })

        Row({ space: 8 }) {
          Image($rawfile('8_badges/icon_branch.png'))
            .width(30).objectFit(ImageFit.Contain).margin({ right: 8 })
          Text(this.titleText)
            .fontSize(24).fontWeight(700).fontColor('#C8963E').letterSpacing(2)
          Image($rawfile('8_badges/icon_branch.png'))
            .width(30).objectFit(ImageFit.Contain).scale({ x: -1, y: 1 }).margin({ left: 6 })
        }
        .position({ x: '50%', y: '10%' }).translate({ x: '-50%', y: 0 })

        Text(this.badgeName)
          .fontSize(26)
          .fontWeight(700)
          .fontColor('#C8963E')
          .position({ x: '50%', y: '70%' })
          .translate({ x: '-50%', y: 0 })

        Row() {
          Image($rawfile('8_badges/icon_branch.png'))
            .width(18).objectFit(ImageFit.Contain).margin({ right: 18 })
          Text(this.badgeDesc)
            .fontSize(16).fontColor(currentTheme.textSecondary).letterSpacing(1)
          Image($rawfile('8_badges/icon_branch.png'))
            .width(18).objectFit(ImageFit.Contain).scale({ x: -1, y: 1 }).margin({ left: 16 })
        }
        .position({ x: '50%', y: '78%' }).translate({ x: '-50%', y: 0 })

        // ★ 底部按钮区：根据 isNewBadge 切换
        Row({ space: 14 }) {
          CreamButton('查看徽章', $rawfile('8_badges/icon_look.png'), (): void => this.handleViewBadges())
          if (this.isNewBadge) {
            // 新获得：继续任务
            GreenButton('继续任务', $rawfile('8_badges/icon_continue.png'), (): void => this.handleContinue())
          } else {
            // 查看已有：收起勋章
            GreenButton('收起勋章', $rawfile('8_badges/icon_continue.png'), (): void => this.handleCloseBadge())
          }
        }
        .position({ x: '50%', y: '84%' }).translate({ x: '-50%', y: 0 })
      }
      .width('90%')
      .constraintSize({ maxWidth: 420 })
      .aspectRatio(972 / 1618)
      .borderRadius(32)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.Transparent)
  }
}