// LoginPage.ets - 更新后的登录页面
import router from '@ohos.router';
import { NetworkUtil, LoginInfo, ResponseDao, IUserDao } from './NetworkUtil';
import { appState } from './AppState';
import prompt from '@ohos.prompt';

@Builder
export function startBuilder() {
  LoginPage()
}

@Component
struct LoginPage {
  @State username: string = '';
  @State password: string = '';
  @State logoScale: number = 0.8;
  @State logoOpacity: number = 0;
  @State formOpacity: number = 0;
  @State formOffsetY: number = 30;
  @State isLoading: boolean = false;
  @State buttonRotation: number = 0;
  @State errorMessage: string = '';
  pageInfos: NavPathStack = new NavPathStack();

  aboutToAppear() {
    // 检查是否已登录


    // Logo入场动画
    animateTo({
      duration: 600,
      curve: Curve.EaseOut
    }, () => {
      this.logoScale = 1;
      this.logoOpacity = 1;
    });

    // 表单渐显动画
    setTimeout(() => {
      animateTo({
        duration: 500,
        curve: Curve.EaseOut
      }, () => {
        this.formOpacity = 1;
        this.formOffsetY = 0;
      });
    }, 300);
  }

  // 处理登录请求
  private async handleLogin() {
    // 验证输入
    if (!this.username.trim() || !this.password.trim()) {
      this.errorMessage = '邮箱和密码不能为空';
      return;
    }

    // 检查邮箱格式
    const emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!emailPattern.test(this.username)) {
      this.errorMessage = '请输入有效的邮箱地址';
      return;
    }

    // 清除之前的错误信息
    this.errorMessage = '';
    this.isLoading = true;

    // 按钮旋转动画
    animateTo({
      iterations: -1, // 无限循环
      duration: 1000
    }, () => {
      this.buttonRotation = 360;
    });

    try {
      // 准备登录数据
      const loginData: LoginInfo = {
        email: this.username,
        password: this.password
      };

      // 调用网络通讯组件的登录方法
      const response: ResponseDao<IUserDao> = await NetworkUtil.requestLogin(loginData);

      // 处理响应
      if (response.code === 'S1') {
        console.log('登录成功，用户昵称:', response.data.userInfo.nickname);

        // 保存用户信息到全局状态
        appState.setUserData(response);

        // 显示成功提示
        prompt.showToast({
          message: '登录成功!',
          duration: 2000
        });

        // 跳转到主页面
        setTimeout(() => {
            this.pageInfos.replacePathByName("tabs",null, false)
        }, 1500);
      } else {
        this.errorMessage = response.message || '登录失败，请检查邮箱和密码';
      }
    } catch (error) {
      console.error('登录请求失败:', error);
      this.errorMessage = '登录失败，请检查网络连接';
    } finally {
      this.isLoading = false;
      this.buttonRotation = 0;
    }
  }

  build() {
    NavDestination() {
      Column() {
        // 顶部Logo和欢迎语
        Column() {
          Image($r('app.media.logo'))
            .width(80)
            .height(80)
            .margin({ bottom: 16 })
            .scale({ x: this.logoScale, y: this.logoScale })
            .opacity(this.logoOpacity)
            .animation({ duration: 600, curve: Curve.EaseOut })

          Text('欢迎回来')
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .margin({ bottom: 8 })
            .opacity(this.logoOpacity)
            .animation({ duration: 600, delay: 100, curve: Curve.EaseOut })

          Text('请登录您的账号')
            .fontSize(16)
            .fontColor('#666666')
            .opacity(this.logoOpacity)
            .animation({ duration: 600, delay: 200, curve: Curve.EaseOut })
        }
        .margin({ top: 60, bottom: 40 })
        .alignItems(HorizontalAlign.Center)

        // 错误消息显示
        if (this.errorMessage) {
          Text(this.errorMessage)
            .fontSize(14)
            .fontColor('#FF3B30')
            .margin({ bottom: 16 })
            .opacity(this.formOpacity)
            .animation({ duration: 300, curve: Curve.EaseOut })
        }

        // 表单区域
        Column() {
          // 邮箱输入框
          Column() {
            TextInput({ placeholder: '请输入邮箱' })
              .width('100%')
              .height(48)
              .backgroundColor(Color.White)
              .borderRadius(12)
              .padding({ left: 16, right: 16 })
              .fontSize(16)
              .onChange(value => {
                this.username = value;
              })
          }
          .margin({ bottom: 24 })

          // 密码输入框
          Column() {
            TextInput({ placeholder: '请输入密码' })
              .width('100%')
              .height(48)
              .backgroundColor(Color.White)
              .borderRadius(12)
              .padding({ left: 16, right: 16 })
              .fontSize(16)
              .type(InputType.Password)
              .onChange(value => {
                this.password = value;
              })

            Row() {
              Blank()
              Text('忘记密码？')
                .fontSize(14)
                .fontColor('#0066CC')
                .onClick(() => {
                  this.pageInfos.pushPathByName("ForgetPassword", null, false)
                })
                .margin({ top: 16 })
            }
            .width('100%')
          }
          .margin({ bottom: 16 })

          // 登录按钮
          Button(this.isLoading ? '' : '登录', { type: ButtonType.Capsule })
            .width('100%')
            .height(48)
            .backgroundColor('#007AFF')
            .fontColor(Color.White)
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .opacity(this.username && this.password ? 1 : 0.6)
            .enabled(!!this.username && !!this.password && !this.isLoading)
            .onClick(() => {
              this.handleLogin();
            })
            .overlay(
              this.isLoading ?
                () => {
                  LoadingProgress()
                    .width(24)
                    .height(24)
                    .color(Color.White)
                    .rotate({ x: 0, y: 0, z: 1, angle: this.buttonRotation })
                    .animation({ duration: 1000, iterations: -1 })
                } : null
            )
        }
        .width('80%')
        .opacity(this.formOpacity)
        .translate({ y: this.formOffsetY })
        .animation({ duration: 500, curve: Curve.EaseOut })

        // 底部注册和其他登录方式
        Column() {
          // 注册账号
          Button('注册新账号', { type: ButtonType.Normal })
            .width('80%')
            .height(40)
            .backgroundColor(Color.Transparent)
            .fontColor('#007AFF')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .borderColor('#007AFF')
            .borderWidth(1)
            .borderRadius(20)
            .margin({ bottom: 20 })
            .onClick(() => {
              this.pageInfos.pushPathByName("register", null, false)
            })

          // 其他登录方式分隔线
          Row() {
            Divider()
              .layoutWeight(1)
              .color('#E0E0E0')
              .height(1)

            Text('其他登录方式')
              .fontSize(12)
              .fontColor('#999999')
              .margin({ left: 12, right: 12 })

            Divider()
              .layoutWeight(1)
              .color('#E0E0E0')
              .height(1)
          }
          .width('80%')
          .margin({ bottom: 20 })

          // 社交登录图标
          Row() {
            Button() {
              Image($r('app.media.qq'))
                .width(24)
                .height(24)
            }
            .width(48)
            .height(48)
            .backgroundColor('#F5F5F5')
            .borderRadius(24)
            .margin({ right: 24 })

            Button() {
              Image($r('app.media.wechat'))
                .width(24)
                .height(24)
            }
            .width(48)
            .height(48)
            .backgroundColor('#F5F5F5')
            .borderRadius(24)
          }
          .justifyContent(FlexAlign.Center)
        }
        .margin({ top: 24 })
        .alignItems(HorizontalAlign.Center)
        .width('100%')
        .opacity(this.formOpacity)
        .animation({ duration: 500, delay: 300, curve: Curve.EaseOut })
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F8F8F8')
    }
    .onReady((context: NavDestinationContext) => {
      this.pageInfos = context.pathStack;
    })
    .hideTitleBar(true)
  }
}