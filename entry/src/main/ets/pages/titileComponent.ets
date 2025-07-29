import router from '@ohos.router';

// 自定义标题栏组件（移除了@Entry）
@Entry
@Component
export struct CustomTitle {
  @Prop title: string = '默认标题';
  @Prop showBack: boolean = true;

  build() {
    Row() {
      if (this.showBack) {
        // 使用系统图标代替自定义图标
        Image($r('app.media.back'))
          .width(24)
          .height(24)
          .margin({ left: 16 })
          .onClick(() => {
            router.back();
          })
      }

      Text(this.title)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .margin({ left: this.showBack ? 16 : 32 })
        .textAlign(TextAlign.Center)
        .flexGrow(1)
    }
    .width('100%')
    .height(48)
    .alignItems(VerticalAlign.Center)
    .backgroundColor('#FFFFFF')
  }
}

