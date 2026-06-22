// components/RewardDialog.ets
// 奖励弹窗 —— 学习/番茄钟/签到共用

import { currentTheme } from '../common/AppTheme';

@Component
export struct RewardDialog {
  @Prop rewardGlow: string = 'glow_common.png';
  @Prop rewardImage: string = 'default.png';
  @Prop rewardText: string = '';
  @Prop rewardRarity: string = '普通';
  @Prop rewardEffect: string = '';
  @Prop moodText: string = '';
  @Prop buttonText: string = '领取奖励';
  @Prop buttonColor: string = '#E8864A';
  onConfirm: () => void = () => {};

  getRarityColor(): string {
    switch (this.rewardRarity) {
      case '普通': return currentTheme.textTertiary;
      case '稀有': return currentTheme.primaryActive;
      case '史诗': return '#9B59B6';
      case '传说': return currentTheme.warning;
      default: return currentTheme.textTertiary;
    }
  }

  build() {
    Column() {
      Column() {
        Stack() {
          if (this.rewardText && this.rewardText !== '无') {
            Image($rawfile(`6_items/${this.rewardGlow}`))
              .width(260).height(260).objectFit(ImageFit.Contain)
            Image($rawfile(`6_items/${this.rewardImage}`))
              .width(120).height(120).objectFit(ImageFit.Contain)
          } else {
            Image($rawfile('4_study/study_fail.png'))
              .width(260).objectFit(ImageFit.Contain)
          }
        }
        .width(260).height(260)

        Column({ space: 10 }) {
          if (this.rewardText && this.rewardText !== '无') {
            Row() {
              Text(this.rewardText)
                .fontSize(20).fontWeight(700)
                .fontColor(currentTheme.textPrimary)
            }
            .padding({ left: 14, right: 14, top: 6, bottom: 6 })
            .backgroundColor(currentTheme.glassLight)
            .borderRadius(12)

            Row({ space: 12 }) {
              Row() {
                Text('稀有度')
                  .fontSize(11).fontColor(currentTheme.textSecondary)
                  .margin({ right: 4 })
                Text(this.rewardRarity)
                  .fontSize(12).fontWeight(600)
                  .fontColor(this.getRarityColor())
              }
              .padding({ left: 10, right: 10, top: 4, bottom: 4 })
              .backgroundColor(currentTheme.glassMedium)
              .borderRadius(8)

              Row() {
                Text('作用')
                  .fontSize(11).fontColor(currentTheme.textSecondary)
                  .margin({ right: 4 })
                Text(this.rewardEffect)
                  .fontSize(12).fontWeight(500)
                  .fontColor(currentTheme.textPrimary)
              }
              .padding({ left: 10, right: 10, top: 4, bottom: 4 })
              .backgroundColor(currentTheme.glassMedium)
              .borderRadius(8)
            }
          } else {
            Text('"喵？才刚开始呢，怎么就停啦？再坚持一会儿吧，至少学满 1 分钟才算完成哦~"')
              .fontSize(12).fontColor(currentTheme.textSecondary)
              .margin({ top: 4 })
          }
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .margin({ top: 24, bottom: 16 })

        Button(this.buttonText)
          .fontSize(16).fontWeight(600).fontColor('#FFFFFF')
          .width('90%').height(46)
          .backgroundColor(this.buttonColor)
          .borderRadius(currentTheme.radiusLarge)
          .shadow({ radius: 8, color: this.buttonColor + '30', offsetY: 4 })
          .onClick(() => { this.onConfirm(); })

        Row() {
          Text('喵币')
            .fontSize(12).fontColor(currentTheme.textSecondary)
          Image($rawfile('13_common/coin.png'))
            .width(14).height(14).objectFit(ImageFit.Contain)
            .margin({ right: 4 })
          Text(this.moodText)
            .fontSize(13).fontWeight(600)
            .fontColor(currentTheme.primaryActive)
            .margin({ left: 2 })
        }
        .padding({ left: 14, right: 14, top: 6, bottom: 6 })
        .backgroundColor(currentTheme.glassLight)
        .border({ width: 1, color: currentTheme.primaryActive })
        .borderRadius(20)
        .margin({ top: 14 })
      }
      .width('85%').padding(24).backgroundColor(currentTheme.surfaceFloating).borderRadius(20)
      .shadow({ radius: 16, color: currentTheme.shadowSoft })
    }
    .width('100%').height('100%').justifyContent(FlexAlign.Center)
    .backgroundColor(currentTheme.shadowStrong)
  }
}