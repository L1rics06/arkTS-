import router from '@ohos.router';

@Builder
export function pagesBuilder(){
  ResetPassword()
}


// ResetPassword.ets
@Component
struct ResetPassword {
  @State count: number = 60
  @State isCounting: boolean = false
  @State email: string = ''
  @State code: string = ''
  pageInfos: NavPathStack = new NavPathStack()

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
            this.pageInfos.popToName('start', null, false)
          })

          Text('找回密码')
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)

          Blank().width(48) // 占位，保持标题居中
        }
        .width('100%')
        .height(56)
        .padding({ left: 12, right: 12 })
        .border({ width: 0.5, color: '#f1f1f1' })

        // Logo和标题
        Column() {
          Image($r('app.media.logo'))
            .width(80)
            .height(80)
            .margin({ bottom: 16 })

          Text('请输入邮箱和验证码')
            .fontSize(16)
            .fontColor('#666666')
        }
        .margin({ top: 40, bottom: 32 })
        .alignItems(HorizontalAlign.Center)

        // 表单区域
        Column() {
          // 邮箱输入
          Column() {
            TextInput({ placeholder: '请输入邮箱地址', text: this.email })
              .width('100%')
              .height(48)
              .backgroundColor(Color.White)
              .borderRadius(12)
              .padding({ left: 16, right: 16 })
              .fontSize(16)
              .onChange((value: string) => {
                this.email = value
              })
          }
          .margin({ bottom: 16 })

          // 验证码输入
          Row() {
            TextInput({ placeholder: '请输入验证码', text: this.code })
              .layoutWeight(1)
              .height(48)
              .backgroundColor(Color.White)
              .borderRadius(12)
              .padding({ left: 16 })
              .fontSize(16)
              .type(InputType.Number)
              .onChange((value: string) => {
                this.code = value
              })

            Button(this.isCounting ? `${this.count}秒后重试` : '获取验证码') {
              Text(this.isCounting ? `${this.count}秒后重试` : '获取验证码')
                .fontSize(14)
                .fontColor('#007AFF')
            }
            .height(40)
            .padding({ left: 12, right: 12 })
            .backgroundColor('#F5F5F5')
            .borderRadius(20)
            .margin({ left: 8 })
            .enabled(!this.isCounting)
            .opacity(this.isCounting ? 0.6 : 1)
            .onClick(() => {
              this.startCountdown()
            })
          }
          .width('100%')
          .margin({ bottom: 24 })

          // 提交按钮
          Button() {
            Text('提交')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor(Color.White)
          }
          .width('100%')
          .height(48)
          .backgroundColor('#007AFF')
          .borderRadius(12)

          .onClick(() => {
            this.pageInfos.replacePathByName("ResetNewPassword",null,false)
          })
        }
        .width('80%')
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F8F8F8')
    }
    .hideTitleBar(true)
    .onReady((context:NavDestinationContext)=>{
      this.pageInfos=context.pathStack
    })
  }

  // 验证码倒计时
  startCountdown() {
    this.isCounting = true
    this.count = 60

    let intervalId = setInterval(() => {
      this.count--

      if (this.count <= 0) {
        clearInterval(intervalId)
        this.isCounting = false
      }
    }, 1000)
  }
}
