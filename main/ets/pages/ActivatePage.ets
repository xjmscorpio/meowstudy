// pages/ActivatePage.ets
// 邮箱激活页面

import { http } from '@kit.NetworkKit';
import { router } from '@kit.ArkUI';
import { BASE_URL, formatCount } from '../common/Constants';

interface ActivateResponse {
  code: number;
  message: string;
}

interface ResendResponse {
  code: number;
  message: string;
  data: ResendData;
}

interface ResendData {
  user_id: number;
  email: string;
}

@Entry
@Component
struct ActivatePage {
  @State activationCode: string = '';
  @State errorMessage: string = '';
  @State successMessage: string = '';
  @State isLoading: boolean = false;
  @State countdown: number = 0;

  private userId: number = 0;
  private userEmail: string = '';

  aboutToAppear(): void {
    const params: Record<string, Object> = router.getParams() as Record<string, Object>;
    if (params) {
      this.userId = (params['user_id'] as number) || 0;
      this.userEmail = (params['email'] as string) || '';
    }
  }

  async handleActivate(): Promise<void> {
    if (this.activationCode.trim() === '') {
      this.errorMessage = '请输入激活码';
      return;
    }

    this.isLoading = true;
    this.errorMessage = '';
    this.successMessage = '';

    try {
      const httpRequest: http.HttpRequest = http.createHttp();
      const response = await httpRequest.request(
        BASE_URL + '/api/activate',
        {
          method: http.RequestMethod.POST,
          header: { 'Content-Type': 'application/json' },
          extraData: JSON.stringify({
            user_id: this.userId,
            code: this.activationCode.trim()
          })
        }
      );

      const result: ActivateResponse = JSON.parse(response.result as string) as ActivateResponse;
      httpRequest.destroy();

      if (result.code === 200) {
        this.successMessage = '激活成功！即将跳转登录页...';
        setTimeout(() => {
          router.replaceUrl({ url: 'pages/LoginPage' });
        }, 1500);
      } else {
        this.errorMessage = result.message || '激活失败';
      }
    } catch (err) {
      this.errorMessage = '网络错误，请重试';
    } finally {
      this.isLoading = false;
    }
  }

  async handleResend(): Promise<void> {
    if (this.countdown > 0) return;

    this.errorMessage = '';
    this.successMessage = '';

    try {
      const httpRequest: http.HttpRequest = http.createHttp();
      const response = await httpRequest.request(
        BASE_URL + '/api/resend-activation',
        {
          method: http.RequestMethod.POST,
          header: { 'Content-Type': 'application/json' },
          extraData: JSON.stringify({ email: this.userEmail })
        }
      );

      const result: ResendResponse = JSON.parse(response.result as string) as ResendResponse;
      httpRequest.destroy();

      if (result.code === 200) {
        this.successMessage = '激活码已重新发送，请查收邮件';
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
    }
  }

  build() {
    Stack() {
      Column() {
        Text('验证邮箱').fontSize(32).fontWeight(700).fontColor('#4A3728').letterSpacing(3).margin({ top: 40 })
        Text('激活码已发送至').fontSize(14).fontColor('#A08672').margin({ top: 8 })
        Text(this.userEmail).fontSize(14).fontWeight(600).fontColor('#E8864A').margin({ top: 4 })
        Text('请查收邮件并输入激活码').fontSize(14).fontColor('#A08672').margin({ top: 4 })

        Column({ space: 14 }) {
          TextInput({ placeholder: '6位激活码', text: this.activationCode })
            .width('100%').height(50).fontSize(16).fontColor('#4A3728')
            .placeholderColor('#C4AFA0').backgroundColor('#F5EDE4').borderRadius(14)
            .maxLength(6).type(InputType.Number)
            .padding({ left: 16, right: 16 })
            .onChange((value: string) => { this.activationCode = value; this.errorMessage = ''; })
        }
        .width('100%').margin({ top: 24, bottom: 24 })

        // 在"验证激活"按钮所在 Row 中，两个按钮对称排列
        Row({ space: 12 }) {
          Button('返回注册')
            .layoutWeight(1).height(50).fontSize(16).fontWeight(600)
            .fontColor('#E8864A').backgroundColor('#F5EDE4').borderRadius(14)
            .onClick(() => { router.back(); })
          Button(this.isLoading ? '验证中...' : '验证激活')
            .layoutWeight(1).height(50).fontSize(16).fontWeight(600)
            .fontColor(Color.White).backgroundColor('#E8864A').borderRadius(14)
            .enabled(!this.isLoading)
            .onClick(() => { this.handleActivate(); })
        }
        .width('100%')

        if (this.errorMessage !== '') {
          Text(this.errorMessage).fontSize(12).fontColor('#D4756B').margin({ top: 16 })
        }

        if (this.successMessage !== '') {
          Text(this.successMessage).fontSize(12).fontColor('#6FA77A').margin({ top: 16 })
        }

        Row() {
          Text('没收到邮件？').fontSize(13).fontColor('#A08672')
          Text(this.countdown > 0 ? `${this.countdown}s后重新发送` : '重新发送')
            .fontSize(13).fontWeight(600)
            .fontColor(this.countdown > 0 ? '#C4AFA0' : '#E8864A')
            .onClick(() => { this.handleResend(); })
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