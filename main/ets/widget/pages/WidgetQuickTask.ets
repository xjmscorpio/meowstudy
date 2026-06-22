// WidgetQuickTask.ets

@Entry
@Component
struct WidgetQuickTask {
  @LocalStorageProp("taskId") taskId: number = 0;
  @LocalStorageProp("taskSubject") taskSubject: string = '';
  @LocalStorageProp("taskName") taskName: string = '';
  @LocalStorageProp("taskMinutes") taskMinutes: number = 0;

  getSubjectIcon(subject: string): string {
    const map: Record<string, string> = {
      '语文': 'chinese.png',
      '数学': 'math.png',
      '英语': 'english.png',
      '物理': 'physics.png',
      '化学': 'chemistry.png',
      '生物': 'biology.png',
      '地理': 'geography.png',
      '历史': 'history.png',
      '道法': 'politics.png',
      '科学': 'science.png',
      '编程': 'computer.png',
      '美术': 'art.png',
      '音乐': 'music.png',
      '体育': 'pe.png',
      '练字': 'write.png',
      '考试': 'exam.png'
    };
    return map[subject] || 'default.png';
  }

  build() {
    Stack() {
      if (this.taskId > 0) {
        // ==================== 有任务状态 ====================
        // ==================== 有任务状态 ====================
        Stack() {
          // 第一层：浅色渐变背景（替换深色）
          Column()
            .width('100%')
            .height('100%')
            .linearGradient({
              angle: 135,
              colors: [
                ['#F5F0EB', 0],
                ['#EDE6DF', 0.4],
                ['#E5DDD5', 0.7],
                ['#D5CCC2', 1]
              ]
            })

          // 第二层：卡片内容
          Column() {
            // 1. 顶部：科目图标 + 科目名称
            Row() {
              Image($rawfile('3_tasks/subjects/' + this.getSubjectIcon(this.taskSubject)))
                .width(44)
                .height(44)
                .objectFit(ImageFit.Contain)

              Text(this.taskSubject)
                .fontSize(16)
                .fontWeight(600)
                .fontColor('#3D2E1E')  // ⭐ 深褐
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .alignSelf(ItemAlign.End)
                .margin({ left: 8 })
            }
            .width('100%')
            .padding({ left: 16, top: 12 })
            .alignItems(VerticalAlign.Bottom)

            // 2. 中间：任务名称
            Column({ space: 2 }) {
              Text(this.taskName)
                .fontSize(13)
                .fontWeight(400)
                .fontColor('#6B5D4E')  // ⭐ 中灰褐
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .textAlign(TextAlign.Start)
                .width('100%')
            }
            .padding({ left: 16, right: 16 })
            .layoutWeight(1)
            .alignSelf(ItemAlign.Start)
            .justifyContent(FlexAlign.Center)

            // 底部：开始按钮
            Row() {
              Row({ space: 6 }) {
                Image($rawfile('16_card/start_icon.png'))
                  .width(20)
                  .height(20)
                  .objectFit(ImageFit.Contain)
                Text('开始任务')
                  .fontSize(13)
                  .fontColor('#3D2E1E')  // ⭐ 深褐
                  .fontWeight(500)
              }
              .padding({ left: 20, right: 20, top: 8, bottom: 8 })
              .backgroundColor('rgba(61, 46, 30, 0.10)')  // ⭐ 浅色半透明
              .borderRadius(20)
              .onClick(() => {
                postCardAction(this, {
                  action: 'router',
                  bundleName: 'com.example.meowstudy',
                  abilityName: 'EntryAbility',
                  uri: 'pages/StudyPage',
                  params: {
                    task_id: this.taskId,
                    subject: this.taskSubject,
                    task_name: this.taskName,
                    target_minutes: this.taskMinutes
                  }
                });
              })
            }
            .width('100%')
            .justifyContent(FlexAlign.Center)
            .padding({ left: 16, right: 16, bottom: 16 })
          }
          .width('100%')
          .height('100%')
        }
        .width('100%')
        .height('100%')
        .borderRadius(16)
        .onClick(() => {
          postCardAction(this, {
            action: 'router',
            bundleName: 'com.example.meowstudy',
            abilityName: 'EntryAbility',
            uri: 'pages/MainPage',
            params: { selectedTab: 'tasks' }
          });
        })

      } else {
        // ==================== 无任务状态 ====================
        Stack() {
          Image($rawfile('16_card/relax.png'))
            .width('100%')
            .height('100%')
            .objectFit(ImageFit.Fill)

          Text('当前没有未开始的任务')
            .fontSize(12)
            .fontWeight(400)
            .fontColor('#1d3a36')
            .textAlign(TextAlign.Center)
            .width('100%')
            .position({ x: 0, y: '100%' })
            .translate({ x: 0, y: -30 })
        }
        .width('100%')
        .height('100%')
        .borderRadius(16)
        .onClick(() => {
          postCardAction(this, {
            action: 'router',
            bundleName: 'com.example.meowstudy',
            abilityName: 'EntryAbility',
            uri: 'pages/MainPage',
            params: { selectedTab: 'tasks' }
          });
        })
      }
    }
    .width('100%')
    .height('100%')
  }
}