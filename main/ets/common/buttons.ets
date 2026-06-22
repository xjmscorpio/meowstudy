// buttons.ets
// 全局治愈系按钮样式，可跨页面复用

// 白色副按钮（查看徽章）
@Builder
export function CreamButton(text: string, icon: Resource, onClick?: () => void): void {
  Stack({ alignContent: Alignment.Top }) {
    Row()
      .width('100%')
      .height('100%')
      .borderRadius(16)
      .backgroundColor('#DCC8AA')
      .margin({ top: 2 })

    Row({ space: 6 }) {
      Image(icon)
        .width(24)
        .opacity(0.75)

      Text(text)
        .fontSize(14)
        .fontWeight(700)
        .fontColor('#8D6B49')
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .justifyContent(FlexAlign.Center)
    .alignItems(VerticalAlign.Center)
    .width('100%')
    .height('100%')
    .linearGradient({
      direction: GradientDirection.Bottom,
      colors: [
        ['#FFFDF8', 0.0],
        ['#F9F1E3', 1.0]
      ]
    })
    .border({ width: 1.5, color: '#E9D8BC' })
    .borderRadius(16)
    .shadow({ radius: 8, color: 'rgba(110,80,40,0.15)', offsetY: 3 })

    Column()
      .width('92%')
      .height('5%')
      .borderRadius(12)
      .backgroundColor('rgba(255,255,255,0.38)')
      .margin({ top: 3 })
  }
  .width(130)
  .height(46)
  .onClick(onClick)   // 绑定回调
}

// 绿色主按钮（继续任务）
@Builder
export function GreenButton(text: string, icon: Resource, onClick?: () => void): void {
  Stack({ alignContent: Alignment.Top }) {
    Row()
      .width('100%')
      .height('100%')
      .borderRadius(16)
      .backgroundColor('#6E8D38')
      .margin({ top: 2 })

    Row({ space: 6 }) {
      Image(icon)
        .width(24)
        .fillColor(Color.White)

      Text(text)
        .fontSize(14)
        .fontWeight(700)
        .fontColor(Color.White)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .justifyContent(FlexAlign.Center)
    .alignItems(VerticalAlign.Center)
    .width('100%')
    .height('100%')
    .linearGradient({
      direction: GradientDirection.Bottom,
      colors: [
        ['#A9C766', 0.0],
        ['#89A84A', 1.0]
      ]
    })
    .borderRadius(16)
    .border({ width: 1.5, color: 'rgba(255,255,255,0.18)' })
    .shadow({ radius: 8, color: 'rgba(70,90,30,0.2)', offsetY: 3 })

    Column()
      .width('92%')
      .height('5%')
      .borderRadius(12)
      .backgroundColor('rgba(255,255,255,0.16)')
      .margin({ top: 1 })
  }
  .width(130)
  .height(46)
  .onClick(onClick)   // 绑定回调
}