// WidgetCard.ets

@Entry
@Component
struct WidgetCard {
  @LocalStorageProp("streakDays") streakDays: number = 0;

  build() {
    Stack() {
      Text(this.streakDays.toString())
        .fontSize(40)
        .fontWeight(700)
        .fontColor('#FF6B35')
        .position({ x: '25%', y: 0 })
        .translate({ x: '-50%', y: 38 })
        .textAlign(TextAlign.End)                              // ⭐ 右对齐
        .width(56)                                            // ⭐ 固定宽度

    }
    .width('100%')
    .height('100%')
    .backgroundImage($rawfile('16_card/checkin_card.png'))
    .backgroundImageSize(ImageSize.Cover)
    .borderRadius(16)
    .onClick(() => {
      postCardAction(this, {
        action: 'router',
        bundleName: 'com.example.meowstudy',
        abilityName: 'EntryAbility',
        uri: 'pages/MainPage'
      });
    })
  }
}