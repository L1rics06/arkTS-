import router from '@ohos.router';



interface ChatItem {
  id: string
  name: string
  avatar: Resource
  lastMsg: string
  time: string
  unread: number
}


@Component
export struct  MainPage {
  // 响应式会话列表，初始为空，后续通过接口获取
  @State chatList: ChatItem[] = []

  aboutToAppear() {
    // 后端未写，先用本地静态数据
    this.chatList = [
      { id: '1', name: '陈美玲',  avatar: $r('app.media.avatar1'), lastMsg: '项目进度报告已经整理完毕，请查收', time: '10:30', unread: 1 },
      { id: '2', name: '王志远',  avatar: $r('app.media.avatar2'), lastMsg: '新的设计方案已经上传到共享文件夹', time: '09:45', unread: 0 },
      { id: '3', name: '产品研发群', avatar: $r('app.media.group'), lastMsg: '张总：今天下午3点开产品评审会', time: '09:30', unread: 3 },
      { id: '4', name: '刘建国',  avatar: $r('app.media.avatar3'), lastMsg: '客户反馈的问题已经解决了', time: '昨天', unread: 0 },
      { id: '5', name: '赵晓华',  avatar: $r('app.media.avatar4'), lastMsg: '周报已经发送到您的邮箱', time: '昨天', unread: 0 }
    ]
  }

  build() {
    Column() {
      // 搜索栏
      Row() {
        Image($r("app.media.search_for"))
          .width(20)
          .height(20)
          .fillColor('#999999')
          .margin({ left: 12 })

        TextInput({ placeholder: '搜索' })
          .layoutWeight(1)
          .height(36)
          .fontSize(14)
          .backgroundColor(Color.Transparent)
          .padding({ left: 8 })
      }
      .width('100%')
      .height(40)
      .backgroundColor('#FFFFFF')
      .borderRadius(20)
      .margin({ top: 8, left: 16, right: 16 })

      // 会话列表
      List({ space: 0 }) {
        ForEach(this.chatList, (item: ChatItem) => {
          ListItem() {
            Row() {
              // 头像 + 未读红点
              Stack() {
                Image(item.avatar)
                  .width(48)
                  .height(48)
                  .borderRadius(24)

                if (item.unread > 0) {
                  Text(item.unread > 99 ? '99+' : `${item.unread}`)
                    .fontSize(10)
                    .fontColor(Color.White)
                    .backgroundColor('#FF3B30')
                    .borderRadius(10)
                    .padding({ left: 5, right: 5, top: 2, bottom: 2 })
                    .position({ right: -4, top: -4 })
                }
              }
              .margin({ right: 12 })

              // 右侧文本
              Column() {
                Row() {
                  Text(item.name)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .layoutWeight(1)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })

                  Text(item.time)
                    .fontSize(12)
                    .fontColor('#999999')
                }

                Text(item.lastMsg)
                  .fontSize(14)
                  .fontColor('#666666')
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .margin({ top: 4 })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
            }
            .width('100%')
            .padding({ top: 12, bottom: 12, left: 16, right: 16 })
            .backgroundColor(Color.White)
            .onClick(() => {
              router.pushUrl({
                url: 'pages/ChatDetail',
                params: { id: item.id }
              })
            })
          }
        }, (item: ChatItem) => item.id)
      }
      .width('100%')
      .layoutWeight(1)
      .divider({ strokeWidth: 0.5, color: '#F0F0F0' })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8F8F8')
  }
}