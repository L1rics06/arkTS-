import router from '@ohos.router';

@Builder
export function mainBuilder(){
  ChatMainScreen()
}

@Component
struct ChatItem {
  @Prop name: string
  @Prop message: string
  @Prop time: string
  @Prop avatar: Resource = $r('app.media.Shiki') // 添加头像属性

  build() {
    Row() {
      // 左侧用户头像 - 使用传入的头像
      Image(this.avatar)
        .width(48)
        .height(48)
        .margin({ right: 12 })
        .borderRadius(24)

      Column() {
        // 消息发送人名字和时间（左对齐名字，右对齐时间）
        Row() {
          // 名字左对齐
          Text(this.name)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .textAlign(TextAlign.Start)
            .layoutWeight(1)  // 占据剩余空间确保时间右对齐

          // 时间右对齐
          Text(this.time)
            .fontSize(12)
            .fontColor('#999999')
        }
        .width('100%')
        .margin({ bottom: 4 })

        // 消息内容左对齐
        Text(this.message)
          .fontSize(14)
          .fontColor('#666666')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .textAlign(TextAlign.Start)
          .width('100%')
      }
      .layoutWeight(1)
    }
    .padding(12)
    .borderColor('#EEEEEE')
    .borderWidth({ bottom: 1 })
    .width('100%')
    .onClick(() => {
      // 跳转到聊天详情页面 - 使用新的路由API
      router.pushUrl({
        url: 'pages/ChatDetail',
        params: {
          name: this.name
        }
      })
    })
  }
}

@Entry
@Component
struct ChatMainScreen {
  pageInfos: NavPathStack = new NavPathStack()

  @State currentTab: string = '消息'

  build() {
    NavDestination() {
      Column() {
        // 顶部标题栏 - 左上角有用户头像
        Row() {
          // 左上角用户头像 - 统一使用mako
          Image($r('app.media.mako'))
            .width(32)
            .height(32)
            .borderRadius(16)
            .margin({ left: 8 })

          // 标题居中
          Text('Letschat')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)

          // 右侧图标
          Row() {
            Image($r("app.media.camera"))
              .width(24)
              .height(24)
              .margin({ right: 16 })

            Image($r("app.media.add_up"))
              .width(24)
              .height(24)
              .margin({ right: 8 })
          }
        }
        .padding(8)
        .backgroundColor('#FFFFFF')
        .alignItems(VerticalAlign.Center)

        // 消息列表
        List() {
          ListItem() {
            ChatItem({ 
              name: '陈美玲', 
              message: '项目进度报告已经整理完毕，请查收', 
              time: '09:45',
              avatar: $r('app.media.avatar1')
            })
          }

          ListItem() {
            ChatItem({ 
              name: '王志远', 
              message: '新的设计方案已经上传到共享文件夹', 
              time: '09:45',
              avatar: $r('app.media.avatar2')
            })
          }

          ListItem() {
            ChatItem({ 
              name: '产品研发群', 
              message: '张总：今天下午 3 点开产品评审会', 
              time: '09:30',
              avatar: $r('app.media.group')
            })
          }

          ListItem() {
            ChatItem({ 
              name: '刘建国', 
              message: '客户反馈的问题已经解决了', 
              time: '昨天',
              avatar: $r('app.media.avatar3')
            })
          }

          ListItem() {
            ChatItem({ 
              name: '赵晓华', 
              message: '周报已经发送到您的邮箱', 
              time: '昨天',
              avatar: $r('app.media.avatar4')
            })
          }
        }
        .layoutWeight(1)
        .divider({ strokeWidth: 0.5, color: '#EEEEEE' })


      }
      .width('100%')
      .height('100%')
      .backgroundColor('#FFFFFF')
    }
    .hideTitleBar(true)
    .hideBackButton(true)
    .hideToolBar( true)
    .onReady((context:NavDestinationContext)=>{
      this.pageInfos=context.pathStack
    })
  }
}