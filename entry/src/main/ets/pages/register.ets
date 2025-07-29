import { NetworkUtil } from './NetworkUtil'; // 导入网络通讯组件
import { RegisterInfo } from './NetworkUtil'; // 导入注册信息类型
import { ResponseDao } from './NetworkUtil'; // 导入响应数据类型
import { appState } from './AppState'; // 导入全局状态管理
import { photoAccessHelper } from "@kit.MediaLibraryKit";//导入上传图片方式

import prompt from '@ohos.prompt';
import router from '@ohos.router';

@Builder
export function registerBuilder() {
  Register()
}

@Component
struct Register {
  pageInfos: NavPathStack = new NavPathStack();
  @State avatar: string = ''; //预览头像地址
  @State nickname: string = '';
  @State email: string = '';
  @State password: string = '';
  @State confirmPassword: string = '';
  @State isLoading: boolean = false;
  @State errorMessage: string = '';
  @State buttonRotation: number = 0;

  selectOptions: photoAccessHelper.PhotoSelectOptions = {
    MIMEType: photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE,
    maxSelectNumber: 1,
    isPhotoTakingSupported: true
  }

  build() {
    NavDestination() {
      Column() {
        // 顶部导航栏
        Row() {
          Button() {
            Image($r('app.media.back'))
              .width(24)
              .height(24)
          }
          .width(48)
          .height(48)
          .backgroundColor(Color.Transparent)
          .onClick(() => {
            this.pageInfos.popToName("start", null, false);
          })

          Text('注册账号')
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)

          Blank().width(48)
        }
        .width('100%')
        .height(60)
        .padding({ left: 12, right: 12 })
        .border({ width: 0.5, color: '#f1f1f1' })

        // 主体内容区域
        Scroll() {
          Column() {
            // 错误消息显示
            if (this.errorMessage) {
              Text(this.errorMessage)
                .fontSize(14)
                .fontColor('#FF3B30')
                .margin({ bottom: 16 })
                .textAlign(TextAlign.Center)
                .width('100%')
            }

            // 头像上传
            Column() {
              Button({type:ButtonType.Circle,stateEffect:true}) {
                if(this.avatar == ''){
                  Image($r('app.media.camera'))
                    .width(48)
                    .height(48)
                }else{
                  Image(this.avatar).width(96).height(96).borderRadius(48)
                }
              }
              .width(96)
              .height(96)
              .borderRadius(48)
              .backgroundColor('#f5f5f5')
              .opacity(0.9)
              .onClick(() => {
                //获取图片
                const photoPiker = new photoAccessHelper.PhotoViewPicker()
                photoPiker.select(this.selectOptions).then((result) =>{
                  console.log('result ',JSON.stringify(result))
                  if(result.photoUris.length > 0){
                    this.avatar = result.photoUris[0]

                  }
                })
              })

              Text('点击上传头像')
                .fontSize(14)
                .margin({ top: 6 })
                .fontColor('#999999')
            }
            .margin({ top: 20, bottom: 24 })
            .alignItems(HorizontalAlign.Center)
            .width('100%')

            // 表单区
            Column() {
              // 用户名输入
              Row() {
                Image($r('app.media.name'))
                  .width(24)
                  .height(24)
                TextInput({ text: $$this.nickname, placeholder: '请输入用户名' })
                  .layoutWeight(1)
                  .margin({ left: 16 })
                  .fontSize(16)
                  .backgroundColor(Color.Transparent)
                  .onChange(value => this.nickname = value)
              }
              .height(52)
              .padding({ left: 16, right: 16 })
              .backgroundColor('#fafafa')
              .borderRadius(12)
              .margin({ bottom: 12 })

              // 邮箱输入
              Row() {
                Image($r('app.media.email'))
                  .width(24)
                  .height(24)
                TextInput({ text: $$this.email, placeholder: '请输入邮箱' })
                  .layoutWeight(1)
                  .margin({ left: 16 })
                  .fontSize(16)
                  .backgroundColor(Color.Transparent)
                  .onChange(value => this.email = value)
              }
              .height(52)
              .padding({ left: 16, right: 16 })
              .backgroundColor('#fafafa')
              .borderRadius(12)
              .margin({ bottom: 12 })

              // 密码输入
              Row() {
                Image($r('app.media.password'))
                  .width(24)
                  .height(24)
                TextInput({ text: $$this.password, placeholder: '请设置密码' })
                  .layoutWeight(1)
                  .margin({ left: 16 })
                  .fontSize(16)
                  .backgroundColor(Color.Transparent)
                  .type(InputType.Password)
                  .onChange(value => this.password = value)
              }
              .height(52)
              .padding({ left: 16, right: 16 })
              .backgroundColor('#fafafa')
              .borderRadius(12)
              .margin({ bottom: 12 })

              // 再次输入密码
              Row() {
                Image($r('app.media.password'))
                  .width(24)
                  .height(24)
                TextInput({ text: $$this.confirmPassword, placeholder: '请再次输入密码' })
                  .layoutWeight(1)
                  .margin({ left: 16 })
                  .fontSize(16)
                  .backgroundColor(Color.Transparent)
                  .type(InputType.Password)
                  .onChange(value => this.confirmPassword = value)
              }
              .height(52)
              .padding({ left: 16, right: 16 })
              .backgroundColor('#fafafa')
              .borderRadius(12)
              .margin({ bottom: 12 })

              // 注册按钮
              Button(this.isLoading ? '' : '注册', { type: ButtonType.Normal })
                .width('100%')
                .height(52)
                .margin({ top: 16, bottom: 10 })
                .backgroundColor('#4F46E5')
                .opacity(this.isLoading ? 0.7 : 1)
                .enabled(!this.isLoading)
                .borderRadius(12)
                .onClick(() => {
                  this.handleRegister();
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

              // 登录链接
              Row() {
                Text('已有账号？')
                  .fontSize(14)
                  .fontColor('#999999')
                Button() {
                  Text('立即登录')
                    .fontSize(14)
                    .fontColor('#4F46E5')
                    .fontWeight(FontWeight.Medium)
                }
                .backgroundColor(Color.Transparent)
                .margin({ left: 8 })
                .onClick(() => {
                  this.pageInfos.replacePathByName("start", null, false);
                })
              }
              .margin({ top: 12 })
              .justifyContent(FlexAlign.Center)
            }
            .width('90%')
            .padding({ left: 20, right: 20 })
          }
          .width('100%')
          .padding({ top: 20, bottom: 20 })
        }
        .layoutWeight(1)
        .backgroundColor('#FFFFFF')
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

  // 处理注册请求
  private async handleRegister() {
    // 验证输入
    this.errorMessage = '';

    if (!this.nickname.trim() || !this.email.trim() ||
      !this.password.trim() || !this.confirmPassword.trim()) {
      this.errorMessage = '请填写所有必填字段';
      return;
    }

    if (this.password !== this.confirmPassword) {
      this.errorMessage = '两次输入的密码不一致';
      return;
    }

    // 检查邮箱格式
    const emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!emailPattern.test(this.email)) {
      this.errorMessage = '请输入有效的邮箱地址';
      return;
    }

    // 检查密码长度
    if (this.password.length < 6) {
      this.errorMessage = '密码长度至少为6位';
      return;
    }

    // 开始注册
    this.isLoading = true;

    // 按钮旋转动画
    animateTo({
      iterations: -1, // 无限循环
      duration: 1000
    }, () => {
      this.buttonRotation = 360;
    });

    try {
      // 准备注册数据
      const registerData: RegisterInfo = {
        email: this.email,
        nickname: this.nickname,
        gender: '男', // 根据实际需求修改，这里使用固定值
        password1: this.password,
        password2: this.confirmPassword,
        avatar:this.avatar
      };

      // 调用网络通讯组件的注册方法
      const response = await NetworkUtil.requestRegister(registerData,registerData.avatar);

      // 处理响应
      if (response.registerResult.code === 'S1') {
        // 注册成功
        prompt.showToast({
          message: '注册成功！',
          duration: 2000
        });
          this.pageInfos.popToName("start", null, false);

      } else {
        // 注册失败
        this.errorMessage = response.registerResult.message || '注册失败，请稍后重试';
      }
    } catch (error) {
      console.error('注册请求失败:', JSON.stringify(error));
      this.errorMessage = '注册失败，请检查网络连接';
    } finally {
      this.isLoading = false;
      this.buttonRotation = 0;
    }
  }
}