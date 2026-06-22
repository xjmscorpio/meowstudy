// pages/ProPage.ets
// 猫咪伴学 Pro 页面

import { router } from '@kit.ArkUI';
import { currentTheme } from '../common/AppTheme';
import { VipManager } from '../common/VipManager';

@Entry
@Component
struct ProPage {
  @State selectedPlan: number = 1;
  @State isLoading: boolean = false;

  build() {
    Stack() {
      Image($rawfile('13_common/close.png'))
        .width(36).height(36).objectFit(ImageFit.Contain)
        .position({ x: '100%', y: 16 }).translate({ x: -52, y: 0 })
        .zIndex(10)
        .onClick(() => { router.back(); })

      Column() {
        Scroll() {
          Column({ space: 20 }) {
            // ====== 大图1：顶部标题 + 家庭卖点 ======
            Image($rawfile('14_propage/pro_banner_1.png'))
              .width('100%')
              .objectFit(ImageFit.Contain)
              .borderRadius(currentTheme.radiusLarge)
              .alignSelf(ItemAlign.Center)
              .margin({ top: 0  })

            // ====== 大图2：功能网格 ======
            Image($rawfile('14_propage/pro_banner_2.png'))
              .width('100%')
              .objectFit(ImageFit.Contain)
              .borderRadius(currentTheme.radiusLarge)
              .alignSelf(ItemAlign.Center)
              .margin({ top: -20 })

            // ====== 付费方案 ======
            Row({ space: 12 }) {
              Column({ space: 6 }) {
                Text('月付').fontSize(15).fontWeight(600).fontColor(currentTheme.textPrimary)
                Row() {
                  Text('¥4.9').fontSize(22).fontWeight(700).fontColor(currentTheme.textPrimary)
                  Text('/月').fontSize(11).fontColor(currentTheme.textSecondary).margin({ left: 2 })
                }.alignItems(VerticalAlign.Bottom)
                Text('适合短期体验').fontSize(10).fontColor(currentTheme.textTertiary).margin({ top: 2 })
              }
              .layoutWeight(1).height(100)
              .padding({ top: 16, bottom: 16, left: 8, right: 8 })
              .backgroundColor(this.selectedPlan === 0 ? currentTheme.glassMedium : '#FFFFFF')
              .borderRadius(currentTheme.radiusLarge)
              .border({ width: this.selectedPlan === 0 ? 2 : 0, color: currentTheme.primaryActive })
              .alignItems(HorizontalAlign.Center).justifyContent(FlexAlign.Center)
              .onClick(() => { this.selectedPlan = 0; })

              Stack({ alignContent: Alignment.TopStart }) {
                Column({ space: 6 }) {
                  Text('年付').fontSize(15).fontWeight(600).fontColor(currentTheme.textPrimary)
                  Row() {
                    Text('¥49').fontSize(22).fontWeight(700).fontColor(currentTheme.textPrimary)
                    Text('/年').fontSize(11).fontColor(currentTheme.textSecondary).margin({ left: 2 })
                  }.alignItems(VerticalAlign.Bottom)
                  Text('每月仅 ¥4.1').fontSize(10).fontColor(currentTheme.textTertiary).margin({ top: 2 })
                }
                .width("100%").height(100)
                .padding({ top: 16, bottom: 16, left: 8, right: 8 })
                .backgroundColor(this.selectedPlan === 1 ? currentTheme.glassMedium : '#FFFFFF')
                .borderRadius(currentTheme.radiusLarge)
                .border({ width: this.selectedPlan === 1 ? 2 : 0, color: currentTheme.primaryActive })
                .alignItems(HorizontalAlign.Center).justifyContent(FlexAlign.Center)
                .onClick(() => { this.selectedPlan = 1; })

                Text('超值选择')
                  .fontSize(9).fontWeight(600).fontColor('#FFFFFF')
                  .backgroundColor('#FF6B35')
                  .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                  .borderRadius({ topLeft: 10, bottomRight: 10 })
              }
              .layoutWeight(1)
            }
            .width('92%').alignSelf(ItemAlign.Center).justifyContent(FlexAlign.Center)

            Button(this.isLoading ? '处理中...' : (this.selectedPlan === 0 ? '¥4.9 开启 Pro 陪伴' : '¥49 开启 Pro 陪伴'))
              .width('92%').height(52)
              .fontSize(16).fontWeight(600).fontColor('#FFFFFF')
              .backgroundColor(currentTheme.primaryActive).borderRadius(14)
              .enabled(!this.isLoading)
              .onClick(async () => {
                this.isLoading = true;
                let success: boolean = await VipManager.activate();
                this.isLoading = false;
                if (success) {
                  AlertDialog.show({
                    message: 'Pro 已激活，有效期30天',
                    alignment: DialogAlignment.Center,
                    buttons: [{
                      value: '好的',
                      fontColor: currentTheme.primaryActive,
                      action: () => {
                        router.replaceUrl({
                          url: 'pages/MainPage',
                          params: { selectedTab: 'profile', refreshProfile: true }
                        });
                      }
                    }]
                  });
                } else {
                  AlertDialog.show({
                    message: '支付功能暂未开放，敬请期待',
                    alignment: DialogAlignment.Center,
                    buttons: [{
                      value: '好的',
                      fontColor: currentTheme.primaryActive,
                      action: () => {}
                    }]
                  });
                }
              })

            Text('订阅即表示同意《用户协议》与《隐私政策》')
              .fontSize(11).fontColor(currentTheme.textTertiary)

            Blank()
          }
          .width('100%')
        }
        .scrollBar(BarState.Off).layoutWeight(1).align(Alignment.Top)
      }
      .width('100%').height('100%')
    }
    .width('100%').height('100%')
    .backgroundColor('#FDF0D7')
  }
}