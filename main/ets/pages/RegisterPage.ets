// RegisterPage.ets
// 注册页面 - 邮箱即用户名版

import { http } from '@kit.NetworkKit';
import { router } from '@kit.ArkUI';
import { BASE_URL, API } from '../common/Constants';

interface RegisterResponse {
  code: number;
  message: string;
  data: RegisterData;
}

interface RegisterData {
  user_id: number;
  email: string;
  need_activate: boolean;
}

@Entry
@Component
struct RegisterPage {
  @State nickname: string = '';
  @State password: string = '';
  @State passwordConfirm: string = '';
  @State emailInput: string = '';
  @State errorMessage: string = '';
  @State isLoading: boolean = false;
  @State showSuggestions: boolean = false;
  private emailSuffixes: string[] = ['@qq.com', '@163.com', '@gmail.com', '@outlook.com', '@126.com', '@foxmail.com'];
  @State filteredSuffixes: string[] = [];
  @State inviteCode: string = '';

  aboutToAppear(): void {}

  handleEmailChange(value: string): void {
    this.emailInput = value;
    const atIndex: number = value.indexOf('@');
    console.info('[Register] emailInput:', value, 'atIndex:', atIndex);
    if (atIndex >= 0) {
      const suffix: string = value.substring(atIndex).toLowerCase();
      console.info('[Register] suffix:', suffix);
      this.filteredSuffixes = this.emailSuffixes.filter(
        (s: string) => {
          const match: boolean = s.toLowerCase().startsWith(suffix) && s !== suffix;
          console.info('[Register] check:', s, 'match:', match);
          return match;
        }
      );
      console.info('[Register] filteredSuffixes:', this.filteredSuffixes);
      this.showSuggestions = this.filteredSuffixes.length > 0;
    } else {
      this.showSuggestions = false;
    }
  }

  selectSuffix(suffix: string): void {
    const atIndex: number = this.emailInput.indexOf('@');
    this.emailInput = this.emailInput.substring(0, atIndex) + suffix;
    this.showSuggestions = false;
  }

  async handleRegister(): Promise<void> {
    if (this.nickname.trim() === '') { this.errorMessage = '请输入昵称'; return; }
    if (this.password.trim() === '') { this.errorMessage = '请输入密码'; return; }
    if (this.password !== this.passwordConfirm) { this.errorMessage = '两次密码不一致'; return; }
    if (this.emailInput.trim() === '') { this.errorMessage = '请输入邮箱'; return; }
    if (this.emailInput.indexOf('@') < 0) { this.errorMessage = '邮箱格式不正确'; return; }

    this.isLoading = true;
    this.errorMessage = '';

    try {
      const httpRequest: http.HttpRequest = http.createHttp();
      const response = await httpRequest.request(
        BASE_URL + API.register,
        {
          method: http.RequestMethod.POST,
          header: { 'Content-Type': 'application/json' },
          extraData: JSON.stringify({
            nickname: this.nickname.trim(),
            username: this.emailInput.trim(),
            password: this.password,
            password_confirm: this.passwordConfirm,
            email: this.emailInput.trim(),
            invite_code: this.inviteCode.trim()
          })
        }
      );

      const result: RegisterResponse = JSON.parse(response.result as string) as RegisterResponse;
      httpRequest.destroy();

      if (result.code === 200) {
        const userId: number = result.data.user_id;
        router.replaceUrl({
          url: 'pages/ActivatePage',
          params: { user_id: userId, email: result.data.email }
        });
      } else {
        this.errorMessage = result.message || '注册失败，请重试';
      }
    } catch (err) {
      this.errorMessage = '无法连接服务器，请检查网络和后端';
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    Stack() {
      Column() {
        Text('创建账号')
          .fontSize(32).fontWeight(700).fontColor('#4A3728').letterSpacing(3)
          .margin({ top: 40 })

        Text('使用邮箱注册，加入喵学')
          .fontSize(14).fontColor('#A08672').margin({ top: 8 })

        Column({ space: 14 }) {
          TextInput({ placeholder: '昵称', text: this.nickname })
            .width('100%').height(50).fontSize(15).fontColor('#4A3728')
            .placeholderColor('#C4AFA0').backgroundColor('#F5EDE4').borderRadius(14)
            .padding({ left: 16, right: 16 })
            .onChange((value: string) => { this.nickname = value; this.errorMessage = ''; })

          // 邮箱输入 + 自动补全
          Column() {
            TextInput({ placeholder: '用户名（仅支持使用邮箱注册）', text: this.emailInput })
              .width('100%').height(50).fontSize(15).fontColor('#4A3728')
              .placeholderColor('#C4AFA0').backgroundColor('#F5EDE4').borderRadius(14)
              .padding({ left: 16, right: 16 })
              .onChange((value: string) => { this.handleEmailChange(value); this.errorMessage = ''; })

            if (this.showSuggestions) {
              Column() {
                ForEach(this.filteredSuffixes, (suffix: string) => {
                  Row() {
                    Text(suffix)
                      .fontSize(14).fontColor('#4A3728')
                      .padding({ left: 16, top: 10, bottom: 10 })
                  }
                  .width('100%')
                  .backgroundColor('#FFF')
                  .borderRadius(8)
                  .margin({ bottom: 2 })
                  .onClick(() => { this.selectSuffix(suffix); })
                })
              }
              .width('100%')
              .backgroundColor('#F5EDE4')
              .borderRadius(14)
              .padding(4)
              .margin({ top: 4 })
            }
          }
          .width('100%')

          TextInput({ placeholder: '密码', text: this.password })
            .width('100%').height(50).fontSize(15).fontColor('#4A3728')
            .placeholderColor('#C4AFA0').type(InputType.Password)
            .backgroundColor('#F5EDE4').borderRadius(14)
            .padding({ left: 16, right: 16 })
            .onChange((value: string) => { this.password = value; this.errorMessage = ''; })

          TextInput({ placeholder: '确认密码', text: this.passwordConfirm })
            .width('100%').height(50).fontSize(15).fontColor('#4A3728')
            .placeholderColor('#C4AFA0').type(InputType.Password)
            .backgroundColor('#F5EDE4').borderRadius(14)
            .padding({ left: 16, right: 16 })
            .onChange((value: string) => { this.passwordConfirm = value; this.errorMessage = ''; })

          TextInput({ placeholder: '邀请码（选填）', text: this.inviteCode })
            .width('100%').height(50).fontSize(15).fontColor('#4A3728')
            .placeholderColor('#C4AFA0').backgroundColor('#F5EDE4').borderRadius(14)
            .padding({ left: 16, right: 16 })
            .onChange((value: string) => { this.inviteCode = value; })
        }
        .width('100%').margin({ top: 24, bottom: 24 })

        Button(this.isLoading ? '注册中...' : '注册')
          .width('100%').height(50).fontSize(16).fontWeight(600)
          .fontColor(Color.White).backgroundColor('#E8864A').borderRadius(14)
          .enabled(!this.isLoading)
          .onClick(() => { this.handleRegister(); })

        if (this.errorMessage !== '') {
          Text(this.errorMessage).fontSize(12).fontColor('#D4756B').margin({ top: 16 })
        }

        Row() {
          Text('已有账号？').fontSize(13).fontColor('#A08672')
          Text('去登录').fontSize(13).fontWeight(600).fontColor('#E8864A')
            .padding({ top: 4, bottom: 4})
            .onClick(() => { router.back(); })
        }
        .justifyContent(FlexAlign.Center).margin({ top: 28 })

        Blank()
      }
      .width('100%').height('100%').padding({ left: 36, right: 36, top: 60 })
      .backgroundColor('#FEF9F3')

      Row() {
        Image($rawfile('1_login/welcome_cat.png')).width('100%').objectFit(ImageFit.Contain)
      }
      .width('100%').position({ x: 0, y: '100%' }).translate({ x: 0, y: '-100%' })
      .hitTestBehavior(HitTestMode.Transparent)
    }
    .width('100%').height('100%')
  }
}