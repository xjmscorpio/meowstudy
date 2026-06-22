// FamilyPage.ets
// 家庭管理页面 - Pro 专属

import { router, promptAction } from '@kit.ArkUI';
import { http } from '@kit.NetworkKit';
import { preferences } from '@kit.ArkData';
import { currentTheme } from '../common/AppTheme';
import { BASE_URL, formatCount } from '../common/Constants';

interface FamilyMember {
  id: number;
  nickname: string;
  avatar: string;
  signature: string;
}

@Entry
@Component
struct FamilyPage {
  @State members: FamilyMember[] = [];
  @State isLoading: boolean = true;
  @State showAddModal: boolean = false;
  @State newNickname: string = '';

  async getToken(): Promise<string> {
    try {
      let prefs = await preferences.getPreferences(getContext(), 'user_info');
      return await prefs.get('token', '') as string;
    } catch (err) {
      return '';
    }
  }

  async loadFamily() {
    this.isLoading = true;
    try {
      const token = await this.getToken();
      const httpRequest = http.createHttp();
      const res = await httpRequest.request(BASE_URL + '/api/family', {
        method: http.RequestMethod.GET,
        header: { 'Authorization': 'Bearer ' + token }
      });
      const result: Record<string, Object> = JSON.parse(res.result as string) as Record<string, Object>;
      httpRequest.destroy();
      if (result.code === 200 && result.data) {
        const data = result.data as Record<string, Object>;
        this.members = (data.family as FamilyMember[]) || [];
      }
    } catch (e) {
      console.error('[Family] load error:', JSON.stringify(e));
    } finally {
      this.isLoading = false;
    }
  }

  async addMember() {
    const nickname = this.newNickname.trim();
    if (!nickname) {
      promptAction.showToast({ message: '请输入昵称' });
      return;
    }
    try {
      const token = await this.getToken();
      const httpRequest = http.createHttp();
      const res = await httpRequest.request(BASE_URL + '/api/family/add', {
        method: http.RequestMethod.POST,
        header: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + token },
        extraData: JSON.stringify({ nickname: nickname })
      });
      const result: Record<string, Object> = JSON.parse(res.result as string) as Record<string, Object>;
      httpRequest.destroy();
      if (result.code === 200) {
        this.showAddModal = false;
        this.newNickname = '';
        this.loadFamily();
        promptAction.showToast({ message: '添加成功' });
      } else {
        promptAction.showToast({ message: (result.message as string) || '添加失败' });
      }
    } catch (e) {
      promptAction.showToast({ message: '网络错误' });
    }
  }

  async deleteMember(member: FamilyMember) {
    AlertDialog.show({
      title: '确认删除',
      message: `确定要删除【${member.nickname}】的学习数据吗？此操作不可恢复。`,
      autoCancel: false,
      alignment: DialogAlignment.Center,
      buttons: [
        { value: '取消', fontColor: currentTheme.textSecondary, action: () => {} },
        {
          value: '删除',
          fontColor: '#FFFFFF',
          backgroundColor: '#FF3B30',
          action: async () => {
            try {
              const token = await this.getToken();
              const httpRequest = http.createHttp();
              const res = await httpRequest.request(BASE_URL + '/api/family/delete', {
                method: http.RequestMethod.POST,
                header: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + token },
                extraData: JSON.stringify({ sub_user_id: member.id })
              });
              httpRequest.destroy();
              this.loadFamily();
              promptAction.showToast({ message: '已删除' });
            } catch (e) {
              promptAction.showToast({ message: '网络错误' });
            }
          }
        }
      ]
    });
  }

  @Builder
  MemberAvatar(avatar: string) {
    if (avatar && avatar !== 'default' && avatar !== 'default.png') {
      if (avatar.startsWith('http') || avatar.includes('/')) {
        Image(BASE_URL + '/static/avatars/' + avatar)
          .width(40).height(40).borderRadius(20)
      } else {
        Image($rawfile(`10_avatars/${avatar}`))
          .width(40).height(40).borderRadius(20)
      }
    } else {
      Image($rawfile('10_avatars/default.png'))
        .width(40).height(40).borderRadius(20)
    }
  }

  aboutToAppear(): void {
    this.loadFamily();
  }

  build() {
    Stack() {
      Column() {
        if (this.isLoading) {
          Column() {
            LoadingProgress().width(48).height(48).color(currentTheme.primaryActive)
          }.width('100%').height('100%').justifyContent(FlexAlign.Center)
        } else {
          Scroll() {
            Column({ space: 12 }) {
              // 返回
              Row() {
                Image($rawfile('13_common/close.png'))
                  .width(36).height(36).objectFit(ImageFit.Contain)
                  .margin({ top: 16, right: 16 })
                  .onClick(() => { router.back(); })
              }.width('100%').justifyContent(FlexAlign.End)

              // 标题
              Text('家庭管理')
                .fontSize(22).fontWeight(FontWeight.Bold).fontColor(currentTheme.textPrimary)
                .margin({ top: 8, bottom: 4 })

              Text('Pro 专属功能，最多添加 4 个家庭成员')
                .fontSize(13).fontColor(currentTheme.textSecondary)

              // 成员列表
              Column({ space: 8 }) {
                ForEach(this.members, (member: FamilyMember) => {
                  Row() {
                    this.MemberAvatar(member.avatar)
                    Column({ space: 4 }) {
                      Text(member.nickname).fontSize(15).fontWeight(600).fontColor(currentTheme.textPrimary)
                      if (member.signature) {
                        Text(member.signature).fontSize(11).fontColor(currentTheme.textSecondary).maxLines(1)
                      }
                    }.alignItems(HorizontalAlign.Start).margin({ left: 12 }).layoutWeight(1)

                    Column({ space: 4 }) {
                      Image($rawfile('13_common/icon_del.png'))
                        .width(18).height(18).objectFit(ImageFit.Contain)
                        .fillColor(currentTheme.textSecondary)
                      Text('删除')
                        .fontSize(10).fontColor(currentTheme.textSecondary)
                    }
                    .alignItems(HorizontalAlign.Center)
                    .onClick(() => { this.deleteMember(member); })
                  }
                  .width('100%').padding({ left: 14, right: 14, top: 12, bottom: 12 })
                  .backgroundColor(currentTheme.glassMedium).borderRadius(currentTheme.radiusLarge)
                })
              }
              .width('92%').alignSelf(ItemAlign.Center).margin({ top: 16 })

              // 添加按钮
              if (this.members.length < 4) {
                Button('＋ 添加家庭成员')
                  .width('92%').height(46)
                  .fontSize(15).fontColor(currentTheme.primaryActive)
                  .backgroundColor(currentTheme.glassLight).borderRadius(currentTheme.radiusMedium)
                  .border({ width: 1, color: currentTheme.primaryActive, style: BorderStyle.Dashed })
                  .margin({ top: 12 })
                  .onClick(() => { this.showAddModal = true; })
              } else {
                Text('已达到上限（4个）')
                  .fontSize(13).fontColor(currentTheme.textTertiary).margin({ top: 12 })
              }

              Blank().height(20)
            }.width('100%')
          }
          .scrollBar(BarState.Off).layoutWeight(1)
        }
      }
      .width('100%').height('100%')
      .linearGradient({
        direction: GradientDirection.Top,
        colors: [[currentTheme.bgPrimary, 0.0], [currentTheme.bgTertiary, 1.0]]
      })

      // ====== 添加弹窗 ======
      if (this.showAddModal) {
        Column() {
          Column() {
            Text('添加家庭成员').fontSize(18).fontWeight(700).fontColor(currentTheme.textPrimary).margin({ bottom: 16 })
            TextInput({ placeholder: '请输入昵称', text: this.newNickname })
              .fontColor(currentTheme.textPrimary).placeholderColor(currentTheme.textTertiary)
              .onChange((v: string) => { this.newNickname = v; })
              .width('100%').margin({ bottom: 20 }).backgroundColor(currentTheme.bgCircle).borderRadius(8)
            Row() {
              Button('取消')
                .fontColor(currentTheme.textSecondary).backgroundColor(currentTheme.bgCircle)
                .layoutWeight(1).height(46)
                .onClick(() => { this.showAddModal = false; })
              Button('确定')
                .fontColor('#FFFFFF').backgroundColor(currentTheme.primaryActive)
                .layoutWeight(1).height(46).margin({ left: 12 })
                .onClick(() => { this.addMember(); })
            }.width('100%')
          }
          .width('85%').padding(24).backgroundColor(currentTheme.surfaceFloating).borderRadius(24)
        }
        .width('100%').height('100%').justifyContent(FlexAlign.Center)
        .backgroundColor(currentTheme.shadowStrong)
        .zIndex(100)
        .onClick(() => { this.showAddModal = false; })
      }
    }
    .width('100%').height('100%')
  }
}