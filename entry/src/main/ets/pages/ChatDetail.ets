import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { photoAccessHelper } from "@kit.MediaLibraryKit";//导入图片选择功能

// 消息类型定义
interface Message {
  id: string;
  content: string;
  time: string;
  isFromMe: boolean;
  type: 'text' | 'image' | 'voice';
  imageUrl?: string; // 图像URL
}

// 联系人信息接口
interface ContactInfo {
  name: string;
  avatar: Resource;
  messages: Message[];
}

@Builder
export function ChatDetailBuilder() {
  ChatDetail()
}

@Entry
@Component
struct ChatDetail {
  @State chatName: string = '聊天'
  @State inputText: string = ''
  @State messages: Message[] = []
  @State showMoreOptions: boolean = false
  @State selectedMessage: Message | null = null
  @State longPressTimer: number = 0
  @State contactAvatar: Resource = $r('app.media.Shiki') // 对方头像

  // 图片选择配置
  selectOptions: photoAccessHelper.PhotoSelectOptions = {
    MIMEType: photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE,
    maxSelectNumber: 9, // 最多选择9张图片
    isPhotoTakingSupported: true
  }

  // 联系人数据
  contactData: Record<string, ContactInfo> = {
    '陈美玲': {
      name: '陈美玲',
      avatar: $r('app.media.avatar1'),
      messages: [
        { id: '1', content: '项目进度报告已经整理完毕，请查收', time: '09:30', isFromMe: false, type: 'text' },
        { id: '2', content: '好的，我马上查看', time: '09:31', isFromMe: true, type: 'text' },
        { id: '3', content: '报告很详细，谢谢！', time: '09:32', isFromMe: false, type: 'text' }
      ]
    },
    '王志远': {
      name: '王志远',
      avatar: $r('app.media.avatar2'),
      messages: [
        { id: '1', content: '新的设计方案已经上传到共享文件夹', time: '09:45', isFromMe: false, type: 'text' },
        { id: '2', content: '收到，我来看看', time: '09:46', isFromMe: true, type: 'text' },
        { id: '3', content: '设计很有创意，继续保持', time: '09:47', isFromMe: false, type: 'text' }
      ]
    },
    '产品研发群': {
      name: '产品研发群',
      avatar: $r('app.media.group'),
      messages: [
        { id: '1', content: '张总：今天下午 3 点开产品评审会', time: '09:30', isFromMe: false, type: 'text' },
        { id: '2', content: '收到，准时参加', time: '09:31', isFromMe: true, type: 'text' },
        { id: '3', content: '李工：我也参加', time: '09:32', isFromMe: false, type: 'text' }
      ]
    },
    '刘建国': {
      name: '刘建国',
      avatar: $r('app.media.avatar3'),
      messages: [
        { id: '1', content: '客户反馈的问题已经解决了', time: '昨天', isFromMe: false, type: 'text' },
        { id: '2', content: '太好了，辛苦了', time: '昨天', isFromMe: true, type: 'text' },
        { id: '3', content: '应该的，客户很满意', time: '昨天', isFromMe: false, type: 'text' }
      ]
    },
    '赵晓华': {
      name: '赵晓华',
      avatar: $r('app.media.avatar4'),
      messages: [
        { id: '1', content: '周报已经发送到您的邮箱', time: '昨天', isFromMe: false, type: 'text' },
        { id: '2', content: '已收到，谢谢', time: '昨天', isFromMe: true, type: 'text' },
        { id: '3', content: '不客气，有问题随时联系', time: '昨天', isFromMe: false, type: 'text' }
      ]
    }
  }

  aboutToAppear() {
    // 获取路由参数 - 使用新的API
    const params = router.getParams() as Record<string, string>
    if (params && params.name) {
      this.chatName = params.name

      // 根据联系人名称加载对应的聊天数据
      const contactInfo = this.contactData[this.chatName]
      if (contactInfo) {
        this.messages = [...contactInfo.messages] // 复制消息数组
        this.contactAvatar = contactInfo.avatar
      } else {
        // 如果是新联系人，使用默认数据
        this.messages = [
          { id: '1', content: '你好！', time: '09:30', isFromMe: false, type: 'text' },
          { id: '2', content: '你好，最近怎么样？', time: '09:31', isFromMe: true, type: 'text' },
          { id: '3', content: '还不错，项目进展顺利', time: '09:32', isFromMe: false, type: 'text' },
          { id: '4', content: '那就好，有什么需要我帮忙的吗？', time: '09:33', isFromMe: true, type: 'text' }
        ]
        this.contactAvatar = $r('app.media.Shiki')
      }
    }
  }

  // 选择并发送图像
  selectAndSendImages() {
    const photoPiker = new photoAccessHelper.PhotoViewPicker()
    photoPiker.select(this.selectOptions).then((result) => {
      console.log('result ', JSON.stringify(result))
      if (result.photoUris && result.photoUris.length > 0) {
        // 发送选中的图片
        result.photoUris.forEach((imageUri: string, index: number) => {
          const newMessage: Message = {
            id: (Date.now() + index).toString(),
            content: `图片${index + 1}`,
            time: new Date().toLocaleTimeString('zh-CN', { hour: '2-digit', minute: '2-digit' }),
            isFromMe: true,
            type: 'image',
            imageUrl: imageUri
          }
          this.messages.push(newMessage)
        })

        // 模拟对方回复
        setTimeout(() => {
          const replyMessage: Message = {
            id: (Date.now() + 1000).toString(),
            content: '收到你发送的图片了！',
            time: new Date().toLocaleTimeString('zh-CN', { hour: '2-digit', minute: '2-digit' }),
            isFromMe: false,
            type: 'text'
          }
          this.messages.push(replyMessage)
        }, 1000)

        promptAction.showToast({
          message: `已发送${result.photoUris.length}张图片`
        })
      }
    }).catch((error: Error) => {
      console.error('选择图片失败:', error)
      promptAction.showToast({
        message: '选择图片失败'
      })
    })
  }

  // 发送消息
  sendMessage() {
    if (this.inputText.trim()) {
      const newMessage: Message = {
        id: Date.now().toString(),
        content: this.inputText,
        time: new Date().toLocaleTimeString('zh-CN', { hour: '2-digit', minute: '2-digit' }),
        isFromMe: true,
        type: 'text'
      }
      this.messages.push(newMessage)
      this.inputText = ''

      // 模拟对方回复
      setTimeout(() => {
        const replyMessage: Message = {
          id: (Date.now() + 1).toString(),
          content: '收到你的消息了！',
          time: new Date().toLocaleTimeString('zh-CN', { hour: '2-digit', minute: '2-digit' }),
          isFromMe: false,
          type: 'text'
        }
        this.messages.push(replyMessage)
      }, 1000)
    }
  }

  // 长按消息显示操作菜单
  showMessageOptions(message: Message) {
    this.selectedMessage = message
    AlertDialog.show({
      title: '消息操作',
      message: '选择操作',
      primaryButton: {
        value: '复制',
        action: () => {
          // 复制消息内容 - 使用新的API
          promptAction.showToast({
            message: '已复制到剪贴板'
          })
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#FF0000',
        action: () => {
          // 删除消息
          const index = this.messages.findIndex(m => m.id === message.id)
          if (index > -1) {
            this.messages.splice(index, 1)
          }
        }
      },
      cancel: () => {
        this.selectedMessage = null
      }
    })
  }

  // 处理长按事件
  handleLongPress(message: Message) {
    this.longPressTimer = setTimeout(() => {
      this.showMessageOptions(message)
    }, 500)
  }

  // 处理触摸事件
  handleTouch(message: Message, event: TouchEvent) {
    if (event.type === TouchType.Down) {
      this.handleLongPress(message)
    } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
      if (this.longPressTimer) {
        clearTimeout(this.longPressTimer)
        this.longPressTimer = 0
      }
    }
  }

  @Builder
  MessageBubble(message: Message) {
    Row() {
      if (message.isFromMe) {
        // 我的消息 - 右对齐
        Blank().layoutWeight(1)
        Column() {
          Row() {
            // 消息气泡
            Column() {
              if (message.type === 'image' && message.imageUrl) {
                // 图像消息
                Image(message.imageUrl)
                  .width(200)
                  .height(200)
                  .borderRadius(12)
                  .objectFit(ImageFit.Cover)
                  .backgroundColor('#F0F0F0')
              } else {
                // 文本消息
                Text(message.content)
                  .fontSize(16)
                  .fontColor(Color.White)
                  .backgroundColor('#007AFF')
                  .borderRadius(12)
                  .padding({ left: 16, right: 16, top: 10, bottom: 10 })
                  .constraintSize({ maxWidth: 240 })
                  .textAlign(TextAlign.Start)
              }

              // 发送时间显示在气泡下方右侧
              Text(message.time)
                .fontSize(12)
                .fontColor('#999999')
                .margin({ top: 4 })
                .alignSelf(ItemAlign.End) // 右侧对齐
            }

            // 我的头像
            Image($r('app.media.mako'))
              .width(40)
              .height(40)
              .borderRadius(20)
              .margin({ left: 8 })
          }
          .alignItems(VerticalAlign.Top)
        }
        .margin({ right: 16 })
        .alignItems(HorizontalAlign.End)
        .onTouch((event: TouchEvent) => {
          this.handleTouch(message, event)
        })
      } else {
        // 对方消息 - 左对齐 (保持不变)
        Column() {
          Row() {
            // 对方头像
            Image(this.contactAvatar)
              .width(40)
              .height(40)
              .borderRadius(20)
              .margin({ right: 8 })

            // 消息气泡
            if (message.type === 'image' && message.imageUrl) {
              // 图像消息
              Image(message.imageUrl)
                .width(200)
                .height(200)
                .borderRadius(12)
                .objectFit(ImageFit.Cover)
                .backgroundColor('#F0F0F0')
            } else {
              // 文本消息
              Text(message.content)
                .fontSize(16)
                .fontColor('#333333')
                .backgroundColor('#F0F0F0')
                .borderRadius(12)
                .padding({ left: 16, right: 16, top: 10, bottom: 10 })
                .constraintSize({ maxWidth: 240 })
                .textAlign(TextAlign.Start)
            }
          }
          .alignItems(VerticalAlign.Top)

          // 发送时间左侧显示
          Row() {
            Text(message.time)
              .fontSize(12)
              .fontColor('#999999')
              .margin({ top: 4, left: 48 })
            Blank()
          }
          .width('100%')
        }
        .margin({ left: 16 })
        .alignItems(HorizontalAlign.Start)
        .onTouch((event: TouchEvent) => {
          this.handleTouch(message, event)
        })
      }
    }
    .width('100%')
    .margin({ top: 8, bottom: 8 })
  }


  build() {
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
          // 使用新的返回API
          router.back()
        })

        Text(this.chatName)
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Button() {
          Text('···')
            .fontSize(20)
            .fontColor('#333333')
        }
        .width(48)
        .height(48)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          this.showMoreOptions = !this.showMoreOptions
        })
      }
      .width('100%')
      .height(56)
      .padding({ left: 12, right: 12 })
      .backgroundColor('#FFFFFF')
      .border({ width: 0.5, color: '#f1f1f1' })
      .alignItems(VerticalAlign.Center)

      // 聊天内容区域
      List() {
        ForEach(this.messages, (message: Message) => {
          ListItem() {
            this.MessageBubble(message)
          }
        })
      }
      .layoutWeight(1)
      .backgroundColor('#F8F8F8')
      .padding({ top: 8, bottom: 8 })

      // 底部输入区域
      Column() {
        // 更多选项面板
        if (this.showMoreOptions) {
          Row() {
            Button() {
              Column() {
                Image($r('app.media.camera2'))
                  .width(32)
                  .height(32)
                Text('拍照')
                  .fontSize(12)
                  .fontColor('#666666')
                  .margin({ top: 4 })
              }
            }
            .width(60)
            .height(60)
            .backgroundColor(Color.Transparent)
            .margin({ right: 16 })

            Button() {
              Column() {
                Image($r('app.media.album2'))
                  .width(32)
                  .height(32)
                Text('相册')
                  .fontSize(12)
                  .fontColor('#666666')
                  .margin({ top: 4 })
              }
            }
            .width(60)
            .height(60)
            .backgroundColor(Color.Transparent)
            .margin({ right: 16 })
            .onClick(() => {
              this.selectAndSendImages()
              this.showMoreOptions = false
            })


          }
          .padding({ left: 16, right: 16, top: 12, bottom: 12 })
          .backgroundColor('#FFFFFF')
          .border({ width: 0.5, color: '#f1f1f1' })
        }

        // 输入框和发送按钮
        Row() {
          // 更多选项按钮
          Button() {
            Text('+')
              .fontSize(20)
              .fontColor('#666666')
          }
          .width(40)
          .height(40)
          .backgroundColor(Color.Transparent)
          .margin({ right: 8 })
          .onClick(() => {
            this.showMoreOptions = !this.showMoreOptions
          })



          // 输入框
          TextInput({
            placeholder: '输入消息...',
            text: this.inputText
          })
            .layoutWeight(1)
            .height(40)
            .backgroundColor('#F0F0F0')
            .borderRadius(20)
            .padding({ left: 16, right: 16 })
            .fontSize(16)
            .onChange(value => {
              this.inputText = value
            })
            .onSubmit(() => {
              this.sendMessage()
            })

          // 发送按钮
          Button() {
            Text('发送')
              .fontSize(14)
              .fontColor(Color.White)
          }
          .width(50)
          .height(40)
          .backgroundColor(this.inputText.trim() ? '#007AFF' : '#CCCCCC')
          .borderRadius(20)
          .margin({ left: 8 })
          .enabled(!!this.inputText.trim())
          .onClick(() => {
            this.sendMessage()
          })
        }
        .padding({ left: 16, right: 16, top: 8, bottom: 8 })
        .backgroundColor('#FFFFFF')
        .border({ width: 0.5, color: '#f1f1f1' })
      }
    }
    .width('100%')
    .height('100%')
  }
}