import router from '@ohos.router';
@Builder
export function pagesBuilder(){
  ResetNewPassword()
}

@Component
struct ResetNewPassword {
  @State newPassword: string = ''
  @State confirmPassword: string = ''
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
            this.pageInfos.pushPathByName("ForgetPassword",null,false);
          })

          Text('重设密码')
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)

          Blank().width(48) // 占位保持居中
        }
        .width('100%')
        .height(56)
        .padding({ left: 12, right: 12 })
        .border({ width: 0.5, color: '#f1f1f1' })

        // Logo和提示
        Column() {
          Image($r('app.media.logo'))
            .width(80)
            .height(80)
            .margin({ bottom: 16 })

          Text('请设置您的新密码')
            .fontSize(16)
            .fontColor('#666666')
        }
        .margin({ top: 40, bottom: 32 })
        .alignItems(HorizontalAlign.Center)

        // 表单区域
        Column() {
          // 新密码输入框
          TextInput({ placeholder: '请输入新密码', text: this.newPassword })
            .width('100%')
            .height(48)
            .backgroundColor(Color.White)
            .borderRadius(12)
            .padding({ left: 16, right: 16 })
            .fontSize(16)
            .type(InputType.Password)
            .border({ width: 1, color: '#E5E7EB' })
            .onChange((value: string) => {
              this.newPassword = value
            })
            .margin({ bottom: 16 })

          // 确认密码输入框
          TextInput({ placeholder: '请再次输入新密码', text: this.confirmPassword })
            .width('100%')
            .height(48)
            .backgroundColor(Color.White)
            .borderRadius(12)
            .padding({ left: 16, right: 16 })
            .fontSize(16)
            .type(InputType.Password)
            .border({ width: 1, color: '#E5E7EB' })
            .onChange((value: string) => {
              this.confirmPassword = value
            })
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
          .opacity(this.newPassword && this.confirmPassword ? 1 : 0.6)
          .enabled(!!this.newPassword && !!this.confirmPassword)
          .onClick(() => {
            if (this.newPassword !== this.confirmPassword) {
              console.log('两次密码输入不一致')
              return
            }
            console.log('新密码已提交:', this.newPassword)
            // 提交逻辑
          })
        }
        .width('80%')
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F8F8F8')
      .justifyContent(FlexAlign.Start)
      .alignItems(HorizontalAlign.Center)
    }
    .hideTitleBar(true)
    .onReady((context:NavDestinationContext)=>{
      this.pageInfos=context.pathStack
    })

  }
}
