// pages/WebPage.ets
import { router } from '@kit.ArkUI';
import { webview } from '@kit.ArkWeb';

@Entry
@Component
struct WebPage {
  @State title: string = '';
  @State url: string = '';

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, string>;
    if (params) {
      this.title = params['title'] || '';
      this.url = params['url'] || '';
    }
  }

  build() {
    Column() {
      Row() {
        Image($rawfile('13_common/close.png'))
          .width(24).height(24).margin({ left: 16 })
          .onClick(() => { router.back(); })
        Text(this.title).fontSize(18).fontWeight(600).layoutWeight(1).textAlign(TextAlign.Center)
        Row().width(24).height(24).margin({ right: 16 })
      }
      .width('100%').height(48).alignItems(VerticalAlign.Center)

      Web({ src: this.url, controller: new webview.WebviewController() })
        .width('100%').layoutWeight(1)
    }
    .width('100%').height('100%')
    .backgroundColor('#FFFFFF')
  }
}