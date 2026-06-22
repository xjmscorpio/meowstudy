// pages/ForgotPasswordPage.ets
// 忘记密码页面

import { http } from '@kit.NetworkKit';
import { router } from '@kit.ArkUI';
import { BASE_URL, formatCount } from '../common/Constants';

interface ForgotResult {
  code: number;
  message: string;
  data: ForgotData;
}

interface ForgotData {
  user_id: number;
  email: string;
}

interface ResetResult {
  code: number;
  message: string;
}

@Entry
@Component
struct ForgotPasswordPage {
  @State emailInput: string = '';
  @State verificationCode: string = '';
  @State newPassword: string = '';
  @State confirmPassword: string = '';
  @State step: number = 1;
  @State errorMessage: string = '';
  @State successMessage: string = '';
  @State isLoading: boolean = false;
  @State countdown: number = 0;
  @State showSuggestions: boolean = false;
  private userId: number = 0;
  private emailSuffixes: string[] = ['@qq.com', '@163.com', '@gmail.com', '@outlook.com', '@126.com', '@foxmail.com'];
  @State filteredSuffixes: string[] = [];

  handleEmailChange(value: string): void {
    this.emailInput = value;
    const atIndex: number = value.indexOf('@');
    if (atIndex >= 0) {
      const suffix: string = value.substring(atIndex).toLowerCase();
      if (suffix.length > 0) {
        this.filteredSuffixes = this.emailSuffixes.filter(
          (s: string) => s.toLowerCase().startsWith(suffix) && s !== suffix
        );
      } else {
        this.filteredSuffixes = [...this.emailSuffixes];
      }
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

  async handleSendCode(): Promise<void> {
    if (this.emailInput.trim() === '') {
      this.errorMessage = '请输入邮箱';
      return;
    }

    this.isLoading = true;
    this.errorMessage = '';

    try {
      const httpRequest: http.HttpRequest = http.createHttp();
      const response = await httpRequest.request(
        BASE_URL + '/api/forgot-password',
        {
          method: http.RequestMethod.POST,
          header: { 'Content-Type': 'application/json' },
          extraData: JSON.stringify({ email: this.emailInput.trim() })
        }
      );

      const result: ForgotResult = JSON.parse(response.result as string) as ForgotResult;
      httpRequest.destroy();

      if (result.code === 200) {
        this.userId = result.data.user_id;
        this.step = 2;
        this.successMessage = '验证码已发送至邮箱';
        this.countdown = 60;
        const timer: number = setInterval(() => {
          this.countdown--;
          if (this.countdown <= 0) {
            clearInterval(timer);
          }
        }, 1000);
      } else {
        this.errorMessage = result.message || '发送失败';
      }
    } catch (err) {
      this.errorMessage = '网络错误，请重试';
    } finally {
      this.isLoading = false;
    }
  }

  async handleReset(): Promise<void> {
    if (this.verificationCode.trim() === '') {
      this.errorMessage = '请输入验证码';
      return;
    }
    if (this.newPassword.trim() === '') {
      this.errorMessage = '请输入新密码';
      return;
    }
    if (this.newPassword !== this.confirmPassword) {
      this.errorMessage = '两次密码不一致';
      return;
    }
    if (this.newPassword.length < 6) {
      this.errorMessage = '密码长度至少6位';
      return;
    }

    this.isLoading = true;
    this.errorMessage = '';

    try {
      const httpRequest: http.HttpRequest = http.createHttp();
      const response = await httpRequest.request(
        BASE_URL + '/api/reset-password',
        {
          method: http.RequestMethod.POST,
          header: { 'Content-Type': 'application/json' },
          extraData: JSON.stringify({
            user_id: this.userId,
            code: this.verificationCode.trim(),
            new_password: this.newPassword
          })
        }
      );

      const result: ResetResult = JSON.parse(response.result as string) as ResetResult;
      httpRequest.destroy();

      if (result.code === 200) {
        this.successMessage = '密码重置成功！即将跳转登录页...';
        setTimeout(() => {
          router.replaceUrl({ url: 'pages/LoginPage' });
        }, 1500);
      } else {
        this.errorMessage = result.message || '重置失败';
      }
    } catch (err) {
      this.errorMessage = '网络错误，请重试';
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    Stack() {
      Column() {
        Text('找回密码')
          .fontSize(32).fontWeight(700).fontColor('#4A3728').letterSpacing(3).margin({ top: 40 })

        if (this.step === 1) {
          Text('请输入注册时使用的邮箱')
            .fontSize(14).fontColor('#A08672').margin({ top: 8, bottom: 24 })

          Column() {
            TextInput({ placeholder: '邮箱（如 example@qq.com）', text: this.emailInput })
              .width('100%').height(50).fontSize(15).fontColor('#4A3728')
              .placeholderColor('#C4AFA0').backgroundColor('#F5EDE4').borderRadius(14)
              .padding({ left: 16, right: 16 })
              .onChange((value: string) => { this.handleEmailChange(value); this.errorMessage = ''; })

            if (this.showSuggestions) {
              Column() {
                ForEach(this.filteredSuffixes, (suffix: string) => {
                  Row() {
                    Text(suffix).fontSize(14).fontColor('#4A3728')
                      .padding({ left: 16, top: 10, bottom: 10 })
                  }
                  .width('100%').backgroundColor('#FFF').borderRadius(8).margin({ bottom: 2 })
                  .onClick(() => { this.selectSuffix(suffix); })
                })
              }
              .width('100%').backgroundColor('#F5EDE4').borderRadius(14).padding(4).margin({ top: 4 })
            }
          }
          .width('100%').margin({ bottom: 24 })

          Row({ space: 12 }) {
            Button('返回登录')
              .layoutWeight(1).height(50).fontSize(16).fontWeight(600)
              .fontColor('#E8864A').backgroundColor('#F5EDE4').borderRadius(14)
              .onClick(() => { router.back(); })
            Button(this.isLoading ? '发送中...' : '发送验证码')
              .layoutWeight(1).height(50).fontSize(16).fontWeight(600)
              .fontColor(Color.White).backgroundColor('#E8864A').borderRadius(14)
              .enabled(!this.isLoading)
              .onClick(() => { this.handleSendCode(); })
          }
          .width('100%')
        } else {
          Text('验证码已发送，请输入')
            .fontSize(14).fontColor('#A08672').margin({ top: 8, bottom: 24 })

          Column({ space: 14 }) {
            TextInput({ placeholder: '6位验证码', text: this.verificationCode })
              .width('100%').height(50).fontSize(15).fontColor('#4A3728')
              .placeholderColor('#C4AFA0').backgroundColor('#F5EDE4').borderRadius(14)
              .maxLength(6).type(InputType.Number)
              .padding({ left: 16, right: 16 })
              .onChange((value: string) => { this.verificationCode = value; this.errorMessage = ''; })

            TextInput({ placeholder: '新密码（至少6位）', text: this.newPassword })
              .width('100%').height(50).fontSize(15).fontColor('#4A3728')
              .placeholderColor('#C4AFA0').type(InputType.Password)
              .backgroundColor('#F5EDE4').borderRadius(14)
              .padding({ left: 16, right: 16 })
              .onChange((value: string) => { this.newPassword = value; this.errorMessage = ''; })

            TextInput({ placeholder: '确认新密码', text: this.confirmPassword })
              .width('100%').height(50).fontSize(15).fontColor('#4A3728')
              .placeholderColor('#C4AFA0').type(InputType.Password)
              .backgroundColor('#F5EDE4').borderRadius(14)
              .padding({ left: 16, right: 16 })
              .onChange((value: string) => { this.confirmPassword = value; this.errorMessage = ''; })
          }
          .width('100%').margin({ bottom: 24 })

          Row({ space: 12 }) {
            Button('上一步')
              .layoutWeight(1).height(50).fontSize(16).fontWeight(600)
              .fontColor('#E8864A').backgroundColor('#F5EDE4').borderRadius(14)
              .onClick(() => { this.step = 1; })
            Button(this.isLoading ? '重置中...' : '重置密码')
              .layoutWeight(1).height(50).fontSize(16).fontWeight(600)
              .fontColor(Color.White).backgroundColor('#E8864A').borderRadius(14)
              .enabled(!this.isLoading)
              .onClick(() => { this.handleReset(); })
          }
          .width('100%')

          Row() {
            Text('没收到验证码？').fontSize(13).fontColor('#A08672')
            Text(this.countdown > 0 ? `${this.countdown}s后重新发送` : '重新发送')
              .fontSize(13).fontWeight(600)
              .fontColor(this.countdown > 0 ? '#C4AFA0' : '#E8864A')
              .onClick(() => { this.handleSendCode(); })
          }
          .justifyContent(FlexAlign.Center).margin({ top: 16 })
        }

        if (this.errorMessage !== '') {
          Text(this.errorMessage).fontSize(12).fontColor('#D4756B').margin({ top: 16 })
        }
        if (this.successMessage !== '') {
          Text(this.successMessage).fontSize(12).fontColor('#6FA77A').margin({ top: 16 })
        }

        Blank()
      }
      .width('100%').height('100%').padding({ left: 36, right: 36, top: 60 }).backgroundColor('#FEF9F3')

      Row() {
        Image($rawfile('1_login/welcome_cat.png')).width('100%').objectFit(ImageFit.Contain)
      }
      .width('100%').position({ x: 0, y: '100%' }).translate({ x: 0, y: '-100%' }).hitTestBehavior(HitTestMode.Transparent)
    }
    .width('100%').height('100%')
  }
}