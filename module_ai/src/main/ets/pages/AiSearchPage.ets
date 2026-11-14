import { MyApp } from 'module_base/src/main/ets/common/Application';
import { StatusBarContentColor, StatusBarUtils } from 'module_base/src/main/ets/utils/StatusBarUtils';
import { AiChatMessage } from '../bean/AiAssistantBean';
import { AiAssistantService } from '../model/AiAssistantService';
import { AiRecommendationView } from '../view/AiRecommendationView';

/** 中间 AI Tab：本地对话式买菜、菜谱推荐和购物清单 */
@Entry
@Component
export struct AiSearchPage {
  @Prop @Watch('customShow') aiSearchShow: boolean = false;
  @State inputText: string = '';
  @State messages: AiChatMessage[] = [];
  @State isReplying: boolean = false;
  private assistantService: AiAssistantService = new AiAssistantService();
  private listScroller: Scroller = new Scroller();
  private messageSequence: number = 0;
  private quickPrompts: string[] = [
    '两个人，50元预算，不吃辣，推荐两菜一汤',
    '我想喝鸡汤，帮我买齐食材',
    '家里有鸡蛋和番茄，能做什么？',
    '推荐一份40元以内的早餐'
  ];

  aboutToAppear(): void {
    if (this.messages.length === 0) {
      let welcome = this.createMessage(false,
        '你好，我是叮咚AI饮食管家。告诉我人数、预算和口味，我帮你安排菜谱，并把需要的食材加入购物车。');
      this.messages = [welcome];
    }
  }

  customShow(): void {
    if (this.aiSearchShow) {
      StatusBarUtils.setActivePage('ai');
      StatusBarUtils.setStatusBarContentColor(MyApp.AppUtil.context, StatusBarContentColor.BLACK,
        '#00000000', 'ai');
      this.scrollToBottom();
    }
  }

  private createMessage(fromUser: boolean, content: string): AiChatMessage {
    let message = new AiChatMessage();
    this.messageSequence++;
    message.id = `ai_message_${this.messageSequence}`;
    message.fromUser = fromUser;
    message.content = content;
    return message;
  }

  private sendCurrentMessage(): void {
    let content = this.inputText.trim();
    if (content.length === 0) {
      return;
    }
    this.sendMessage(content);
  }

  private sendMessage(content: string): void {
    if (this.isReplying) {
      return;
    }
    // 先展示用户消息和 AI 思考占位，稍后再替换为正式回复
    let userMessage = this.createMessage(true, content);
    let typingMessage = this.createMessage(false, '正在为你搭配菜谱…');
    typingMessage.typing = true;
    this.messages = this.messages.concat([userMessage, typingMessage]);
    this.inputText = '';
    this.isReplying = true;
    this.scrollToBottom();

    // 保留最短思考时间，避免本地回退时转圈一闪而过
    setTimeout(() => {
      this.assistantService.recommendAsync(content).then((recommendation) => {
        let answer = this.createMessage(false, '根据你的需求，推荐下面这份买菜方案：');
        answer.recommendation = recommendation;
        this.replaceTypingMessage(typingMessage.id, answer);
      });
    }, 500);
  }

  private replaceTypingMessage(typingId: string, answer: AiChatMessage): void {
    let nextMessages: AiChatMessage[] = [];
    for (let i = 0; i < this.messages.length; i++) {
      if (this.messages[i].id === typingId) {
        nextMessages.push(answer);
      } else {
        nextMessages.push(this.messages[i]);
      }
    }
    this.messages = nextMessages;
    this.isReplying = false;
    this.scrollToBottom();
  }

  /** 勾选和加购会改变推荐卡片内容，Key 需要同步变化才能触发 ForEach 重建 */
  private messageKey(message: AiChatMessage): string {
    let recommendation = message.recommendation;
    if (recommendation === null) {
      return message.id;
    }
    let states = '';
    for (let i = 0; i < recommendation.items.length; i++) {
      states += recommendation.items[i].selected ? '1' : '0';
    }
    return `${message.id}_${states}_${recommendation.added ? '1' : '0'}`;
  }

  private changeItemSelection(messageId: string, commodityId: string, selected: boolean): void {
    let nextMessages: AiChatMessage[] = [];
    for (let i = 0; i < this.messages.length; i++) {
      let message = this.messages[i];
      if (message.id !== messageId || message.recommendation === null) {
        nextMessages.push(message);
        continue;
      }
      let nextMessage = message.clone();
      let recommendation = nextMessage.recommendation;
      if (recommendation === null) {
        nextMessages.push(message);
        continue;
      }
      for (let j = 0; j < recommendation.items.length; j++) {
        let item = recommendation.items[j];
        if (item.commodity.commodityId === commodityId) {
          item.selected = selected;
          break;
        }
      }
      nextMessages.push(nextMessage);
    }
    this.messages = nextMessages;
  }

  private markAdded(messageId: string, count: number): void {
    let nextMessages: AiChatMessage[] = [];
    for (let i = 0; i < this.messages.length; i++) {
      let message = this.messages[i];
      if (message.id === messageId && message.recommendation !== null) {
        let nextMessage = message.clone();
        let recommendation = nextMessage.recommendation;
        if (recommendation !== null) {
          recommendation.added = true;
        }
        nextMessages.push(nextMessage);
      } else {
        nextMessages.push(message);
      }
    }
    let confirmation = this.createMessage(false,
      `已把${count}件商品加入购物车，数量和底部购物车角标已同步。你可以继续调整菜谱，或去购物车结算。`);
    this.messages = nextMessages.concat([confirmation]);
    this.scrollToBottom();
  }

  private scrollToBottom(): void {
    setTimeout(() => {
      this.listScroller.scrollEdge(Edge.Bottom);
    }, 60);
  }

  build() {
    Column() {
      // 标题栏独占状态栏占位，避免根容器重复 padding
      Row() {
        Stack() {
          Text('AI')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
        }
        .width(36)
        .height(36)
        .borderRadius(18)
        .backgroundColor($r('[module_base].color.green_color'))

        Column() {
          Text('叮咚AI饮食管家')
            .fontSize(19)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('[module_base].color.txt_color'))
          Text('聊几句，菜谱和食材一起准备好')
            .fontSize(11)
            .fontColor($r('[module_base].color.txt_color_666'))
            .margin({ top: 3 })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 10 })
      }
      .width('100%')
      .padding({
        top: MyApp.Size.statusBar + 8,
        bottom: 13,
        left: 15,
        right: 15
      })
      .backgroundColor(Color.White)

      List({ scroller: this.listScroller }) {
        ForEach(this.messages, (message: AiChatMessage) => {
          ListItem() {
            if (message.fromUser) {
              Row() {
                Blank()
                Text(message.content)
                  .fontSize(14)
                  .lineHeight(21)
                  .fontColor($r('[module_base].color.txt_color'))
                  .padding({ left: 13, right: 13, top: 10, bottom: 10 })
                  .backgroundColor($r('[module_base].color.ai_light_green'))
                  .borderRadius({ topLeft: 14, topRight: 3, bottomLeft: 14, bottomRight: 14 })
                  .constraintSize({ maxWidth: '82%' })
              }
              .width('100%')
              .margin({ top: 13 })
            } else {
              Row() {
                Stack() {
                  Text('AI')
                    .fontSize(10)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(Color.White)
                }
                .width(28)
                .height(28)
                .borderRadius(14)
                .backgroundColor($r('[module_base].color.green_color'))
                .margin({ right: 8 })

                Column() {
                  if (message.typing) {
                    Row() {
                      LoadingProgress()
                        .width(16)
                        .height(16)
                        .color($r('[module_base].color.green_color'))
                      Text(message.content)
                        .fontSize(13)
                        .fontColor($r('[module_base].color.txt_color_666'))
                        .margin({ left: 6 })
                    }
                  } else {
                    Text(message.content)
                      .fontSize(14)
                      .lineHeight(21)
                      .fontColor($r('[module_base].color.txt_color'))
                      .width('100%')
                  }
                  if (message.recommendation !== null) {
                    AiRecommendationView({
                      recommendation: message.recommendation,
                      messageId: message.id,
                      onToggleItem: (id: string, commodityId: string, selected: boolean) => {
                        this.changeItemSelection(id, commodityId, selected);
                      },
                      onAdded: (id: string, count: number) => {
                        this.markAdded(id, count);
                      }
                    })
                    .margin({ top: 10 })
                  }
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)
              }
              .width('100%')
              .alignItems(VerticalAlign.Top)
              .margin({ top: 13 })
            }
          }
        }, (message: AiChatMessage) => this.messageKey(message))

        if (this.messages.length === 1) {
          ListItem() {
            Column() {
              Text('试试这样问我')
                .fontSize(13)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('[module_base].color.txt_color_666'))
                .margin({ top: 20, bottom: 9 })
              ForEach(this.quickPrompts, (prompt: string) => {
                Row() {
                  Text(prompt)
                    .fontSize(13)
                    .fontColor($r('[module_base].color.txt_color'))
                    .layoutWeight(1)
                  Text('›')
                    .fontSize(20)
                    .fontColor($r('[module_base].color.green_color'))
                    .margin({ left: 8 })
                }
                .width('100%')
                .padding(12)
                .margin({ bottom: 8 })
                .backgroundColor(Color.White)
                .borderRadius(10)
                .onClick(() => {
                  this.sendMessage(prompt);
                })
              }, (prompt: string) => prompt)
              Text('当前为本地智能推荐，商品价格以购物车内展示为准')
                .fontSize(10)
                .fontColor($r('[module_base].color.txt_color_999'))
                .margin({ top: 4, bottom: 8 })
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
          }
        }

        ListItem() {
          Column().height(12).width('100%')
        }
      }
      .layoutWeight(1)
      .width('100%')
      .padding({ left: 12, right: 12 })
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)

      Row() {
        TextInput({ text: $$this.inputText, placeholder: '输入人数、预算、口味或想吃的菜' })
          .layoutWeight(1)
          .height(42)
          .fontSize(14)
          .backgroundColor($r('[module_base].color.white_f6'))
          .borderRadius(21)
          .padding({ left: 15, right: 10 })
          .placeholderColor($r('[module_base].color.txt_color_999'))
          .onSubmit(() => {
            this.sendCurrentMessage();
          })

        Button('发送')
          .width(66)
          .height(40)
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor($r('[module_base].color.green_color'))
          .borderRadius(20)
          .margin({ left: 9 })
          .enabled(!this.isReplying && this.inputText.trim().length > 0)
          .opacity(!this.isReplying && this.inputText.trim().length > 0 ? 1 : 0.45)
          .onClick(() => {
            this.sendCurrentMessage();
          })
      }
      .width('100%')
      .padding({ left: 12, right: 12, top: 9, bottom: 9 })
      .backgroundColor(Color.White)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('[module_base].color.bg_color'))
  }
}
