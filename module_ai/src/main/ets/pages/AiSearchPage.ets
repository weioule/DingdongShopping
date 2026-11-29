import { MyApp } from 'module_base/src/main/ets/common/Application';
import { StatusBarContentColor, StatusBarUtils } from 'module_base/src/main/ets/utils/StatusBarUtils';
import { Commodity } from 'module_base/src/main/ets/bean/ClassifyBean';
import { CommodityRepository } from 'module_base/src/main/ets/common/CommodityRepository';
import { AppRouter } from 'module_base/src/main/ets/common/AppRouter';
import { CartManager } from 'module_base/src/main/ets/common/CartManager';
import { CartInfo } from 'module_base/src/main/ets/bean/CartBean';
import { ToastUtil } from 'module_base/src/main/ets/utils/ToastUtil';
import { AddCartButtonView } from 'module_base/src/main/ets/view/AddCartButtonView';
import { PriceView } from 'module_base/src/main/ets/view/PriceView';
import { AiChatMessage } from '../bean/AiAssistantBean';
import { AiAssistantService } from '../model/AiAssistantService';
import { AiRecommendationView } from '../view/AiRecommendationView';

/** 输入框上方快捷功能 */
class AiShortcutItem {
  label: string = '';
  icon: Resource = $r('sys.symbol.fork_knife');
  prompt: string = '';

  constructor(label: string, icon: Resource, prompt: string) {
    this.label = label;
    this.icon = icon;
    this.prompt = prompt;
  }
}

/** 中间 AI Tab：融合详情页 AI 饮食管家的对话体验，保留菜谱推荐与一键加购 */
@Entry
@Component
export struct AiSearchPage {
  @Prop @Watch('customShow') aiSearchShow: boolean = false;
  @State inputText: string = '';
  @State messages: AiChatMessage[] = [];
  @State isReplying: boolean = false;
  /** 顶部购物车角标：@StorageProp 单向订阅全局购物车 */
  @StorageProp('cartInfo') cartInfo: CartInfo = CartManager.getCartInfo();
  private assistantService: AiAssistantService = new AiAssistantService();
  private listScroller: Scroller = new Scroller();
  private messageSequence: number = 0;
  /** 回复序号，点击停止后自增，丢弃迟到的回复 */
  private replySequence: number = 0;
  private featuredIndex: number = 0;
  private featuredIds: string[] = ['goods_grape', 'goods_apple', 'goods_orange', 'goods_pear',
    'goods_cherry_tomato', 'goods_watermelon'];
  private featuredCommodity: Commodity | null = CommodityRepository.getById('goods_grape');
  private shortcuts: AiShortcutItem[] = [
    new AiShortcutItem('菜谱做法', $r('sys.symbol.fork_knife'), '推荐一道简单家常菜的做法'),
    new AiShortcutItem('临期清单', $r('sys.symbol.clock'), '家里有快过期的食材，帮我搭配一套不浪费的菜谱'),
    new AiShortcutItem('今日新品', $r('sys.symbol.leaf'), '今天有什么新鲜食材推荐？'),
    new AiShortcutItem('一周好菜', $r('sys.symbol.calendar'), '帮我安排一周不重样的家常菜')
  ];

  aboutToAppear(): void {
    if (this.messages.length === 0) {
      this.messages = [this.buildWelcomeMessage()];
    }
  }

  customShow(): void {
    if (this.aiSearchShow) {
      StatusBarUtils.setActivePage('ai');
      StatusBarUtils.setStatusBarContentColor(MyApp.AppUtil.context, StatusBarContentColor.BLACK,
        '#00000000', 'ai');
      // 从 AppRouter.toAiTab(commodityId) 传入的待展示商品
      let pendingId: string = AppStorage.get<string>('pendingAiCommodityId') ?? '';
      if (pendingId.length > 0) {
        AppStorage.setOrCreate('pendingAiCommodityId', '');
        let pendingCommodity: Commodity | null = CommodityRepository.getById(pendingId);
        if (pendingCommodity !== null) {
          // 索引也同步到 featuredIds 中（若存在），保证「换一批」能回到正常轮换
          let existingIdx = this.featuredIds.indexOf(pendingId);
          if (existingIdx >= 0) {
            this.featuredIndex = existingIdx;
          } else {
            this.featuredIndex = -1;
          }
          this.featuredCommodity = pendingCommodity;
          // 仅重建欢迎消息，保留用户历史对话
          let nextMessages: AiChatMessage[] = [this.buildWelcomeMessage()];
          for (let i = 1; i < this.messages.length; i++) {
            nextMessages.push(this.messages[i]);
          }
          this.messages = nextMessages;
        }
      }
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

  /** 欢迎语：商品卡 + 商品追问 + 趣味答题 */
  private buildWelcomeMessage(): AiChatMessage {
    let name = this.featuredCommodity === null ? '' : this.featuredCommodity.commodityName;
    let message = this.createMessage(false,
      '你好，我是AI饮食管家。既能回答商品知识，也能陪你聊天、答疑解惑，还能按人数和预算把菜谱和食材一起准备好。尽管来问我吧！');
    message.commodity = this.featuredCommodity;
    message.quickQuestions = [
      `孕妇可以吃${name}吗？`,
      `这款${name}建议几天内吃完风味最佳？`,
      `${name}有什么简单好吃的做法？`
    ];
    message.quizQuestion = '你知道哪种水果被称为「果中神品」，还曾被当作贡品吗？';
    return message;
  }

  /** 换一批：轮换欢迎语里的时令商品和追问 */
  private refreshWelcome(): void {
    this.featuredIndex = (this.featuredIndex + 1) % this.featuredIds.length;
    this.featuredCommodity = CommodityRepository.getById(this.featuredIds[this.featuredIndex]);
    let nextMessages: AiChatMessage[] = [this.buildWelcomeMessage()];
    for (let i = 1; i < this.messages.length; i++) {
      nextMessages.push(this.messages[i]);
    }
    this.messages = nextMessages;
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
    let typingMessage = this.createMessage(false, '');
    typingMessage.typing = true;
    this.messages = this.messages.concat([userMessage, typingMessage]);
    this.inputText = '';
    this.isReplying = true;
    this.scrollToBottom();

    let token = ++this.replySequence;
    // 保留最短思考时间，避免本地回退时转圈一闪而过
    setTimeout(() => {
      this.assistantService.replyAsync(content, this.featuredCommodity).then((reply) => {
        if (token !== this.replySequence) {
          return;
        }
        let answer = this.createMessage(false, reply.content);
        answer.recommendation = reply.recommendation;
        answer.commodity = reply.commodity;
        answer.quickQuestions = reply.quickQuestions;
        this.replaceTypingMessage(typingMessage.id, answer);
      });
    }, 500);
  }

  /** 停止生成：移除思考占位并丢弃迟到的回复 */
  private stopReplying(): void {
    this.replySequence++;
    this.isReplying = false;
    let nextMessages: AiChatMessage[] = [];
    for (let i = 0; i < this.messages.length; i++) {
      if (!this.messages[i].typing) {
        nextMessages.push(this.messages[i]);
      }
    }
    this.messages = nextMessages;
    ToastUtil.show('已停止生成回答');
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

  /** 勾选、加购和「换一批」都会改变同一条消息内容，Key 需要同步变化才能触发 ForEach 重建 */
  private messageKey(message: AiChatMessage): string {
    let recommendation = message.recommendation;
    let states = '';
    if (recommendation !== null) {
      for (let i = 0; i < recommendation.items.length; i++) {
        states += recommendation.items[i].selected ? '1' : '0';
      }
    }
    let commodityId = message.commodity === null ? '' : message.commodity.commodityId;
    let added = recommendation !== null && recommendation.added ? '1' : '0';
    return `${message.id}_${commodityId}_${states}_${added}`;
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

  private cartCount(): number {
    let count = 0;
    for (let i = 0; i < this.cartInfo.cartItems.length; i++) {
      count += this.cartInfo.cartItems[i].quantity;
    }
    return count;
  }

  private scrollToBottom(): void {
    setTimeout(() => {
      this.listScroller.scrollEdge(Edge.Bottom);
    }, 60);
  }

  @Builder
  aiBadge(size: number) {
    Stack() {
      SymbolGlyph($r('sys.symbol.AI'))
        .fontSize(size * 0.52)
        .fontColor([Color.White])
    }
    .width(size)
    .height(size)
    .borderRadius(size / 2)
    .linearGradient({
      angle: 135,
      colors: [['#39D96B', 0.0], ['#7A5BFF', 1.0]]
    })
  }

  @Builder
  headerBuilder() {
    Row() {
      this.aiBadge(32)
      Row() {
        Text('AI饮食管家')
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .shaderStyle(new LinearGradientStyle({
            angle: 90,
            colors: [['#2BB856', 0.0], ['#7A5BFF', 1.0]]
          }))
        Text('+ 订阅')
          .fontSize(9)
          .fontColor('#019C2A')
          .padding({ left: 5, right: 5, top: 1, bottom: 1 })
          .borderRadius(7)
          .border({ width: 1, color: '#9FDDAF' })
          .margin({ left: 6 })
          .onClick(() => ToastUtil.show('订阅为演示功能'))
      }
      .margin({ left: 8 })

      Blank()

      Stack({ alignContent: Alignment.TopEnd }) {
        SymbolGlyph($r('sys.symbol.cart'))
          .fontSize(22)
          .fontColor([$r('[module_base].color.txt_color')])
        if (this.cartCount() > 0) {
          Text(this.cartCount() > 99 ? '99+' : `${this.cartCount()}`)
            .fontSize(8)
            .fontColor(Color.White)
            .padding({ left: 3, right: 3 })
            .height(13)
            .borderRadius(7)
            .backgroundColor($r('[module_base].color.red_color'))
            .margin({ top: -2, right: -4 })
        }
      }
      .width(26)
      .height(26)
      .onClick(() => AppRouter.toCartPage())

      SymbolGlyph($r('sys.symbol.ellipsis_message'))
        .fontSize(20)
        .fontColor([$r('[module_base].color.txt_color_666')])
        .margin({ left: 13 })
        .onClick(() => ToastUtil.show('更多设置为演示功能'))
    }
    .width('100%')
    .padding({
      top: MyApp.Size.statusBar + 8,
      bottom: 10,
      left: 14,
      right: 14
    })
    .backgroundColor(Color.White)
  }

  @Builder
  userMessage(message: AiChatMessage) {
    Row() {
      Blank()
      Text(message.content)
        .fontSize(14)
        .lineHeight(21)
        .fontColor($r('[module_base].color.txt_color'))
        .padding({ left: 13, right: 13, top: 10, bottom: 10 })
        .backgroundColor($r('[module_base].color.ai_user_bubble'))
        .borderRadius({ topLeft: 14, topRight: 3, bottomLeft: 14, bottomRight: 14 })
        .constraintSize({ maxWidth: '80%' })
    }
    .width('100%')
    .margin({ top: 12 })
  }

  @Builder
  actionIcon(icon: Resource, tip: string) {
    Stack() {
      SymbolGlyph(icon)
        .fontSize(15)
        .fontColor([$r('[module_base].color.txt_color_666')])
    }
    .width(30)
    .height(26)
    .borderRadius(7)
    .border({ width: 1, color: $r('[module_base].color.line_gray') })
    .margin({ right: 6 })
    .onClick(() => ToastUtil.show(tip))
  }

  @Builder
  answerCard(message: AiChatMessage) {
    Column() {
      Text(message.content)
        .fontSize(14)
        .lineHeight(22)
        .fontColor($r('[module_base].color.txt_color'))
        .width('100%')

      Text('AI生成仅供参考')
        .fontSize(9)
        .fontColor($r('[module_base].color.txt_color_999'))
        .width('100%')
        .margin({ top: 8 })

      Row() {
        this.actionIcon($r('sys.symbol.speaker_wave_2'), '语音朗读为演示功能')
        this.actionIcon($r('sys.symbol.hand_thumbsdown'), '已收到反馈，会继续改进')
        this.actionIcon($r('sys.symbol.hand_thumbsup'), '感谢你的认可')
        this.actionIcon($r('sys.symbol.square_on_square_fill'), '已复制回答')
        Blank()
        Stack() {
          SymbolGlyph($r('sys.symbol.share'))
            .fontSize(15)
            .fontColor([$r('[module_base].color.txt_color_666')])
        }
        .width(30)
        .height(26)
        .borderRadius(7)
        .border({ width: 1, color: $r('[module_base].color.line_gray') })
        .onClick(() => ToastUtil.show('分享为演示功能'))
      }
      .width('100%')
      .margin({ top: 9 })
    }
    .width('100%')
    .padding(13)
    .backgroundColor(Color.White)
    .borderRadius(14)
  }

  @Builder
  thinkingCard() {
    Column() {
      Row() {
        SymbolGlyph($r('sys.symbol.AI_wand_stars_and_cloud'))
          .fontSize(15)
          .fontColor([$r('[module_base].color.ai_purple')])
        Text('AI 正在思考')
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('[module_base].color.txt_color'))
          .margin({ left: 6 })
      }
      .width('100%')

      Column()
        .width('100%')
        .height(2)
        .borderRadius(1)
        .margin({ top: 10 })
        .linearGradient({
          angle: 90,
          colors: [['#7A5BFF', 0.0], ['#2BB856', 1.0]]
        })

      Row() {
        LoadingProgress()
          .width(14)
          .height(14)
          .color($r('[module_base].color.green_color'))
        Text('AI 助手正在思考…')
          .fontSize(12)
          .fontColor($r('[module_base].color.txt_color_666'))
          .margin({ left: 6 })
      }
      .width('100%')
      .margin({ top: 8 })
    }
    .width('100%')
    .padding(13)
    .backgroundColor(Color.White)
    .borderRadius(14)
  }

  /** 消息内的商品卡：整卡可进详情，右侧加购按钮不受影响 */
  @Builder
  commodityCard(commodity: Commodity) {
    Column() {
      Row() {
        Image(commodity.commodityPic)
          .width(52)
          .height(52)
          .borderRadius(8)
          .objectFit(ImageFit.Cover)

        Column() {
          Text(commodity.commodityName)
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('[module_base].color.txt_color'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text(commodity.commoditySubName)
            .fontSize(10)
            .fontColor($r('[module_base].color.txt_color_999'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ top: 3 })
          PriceView({ price: commodity.price, oldPrice: commodity.oldPrice })
            .margin({ top: 2 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 8, right: 6 })

        Column() {
          Blank()
          AddCartButtonView({ commodity: commodity })
        }
        .height(52)
        .justifyContent(FlexAlign.End)
      }
      .width('100%')
      .alignItems(VerticalAlign.Top)

      Row() {
        Text(`更多「时令好物」`)
          .fontSize(11)
          .fontColor($r('[module_base].color.txt_color_999'))
        SymbolGlyph($r('sys.symbol.chevron_right'))
          .fontSize(11)
          .fontColor([$r('[module_base].color.txt_color_999')])
      }
      .margin({ top: 10 })
      .onClick(() => AppRouter.toClassifyTab('fruit'))
    }
    .width('100%')
    .padding(10)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .margin({ top: 8 })
    .alignItems(HorizontalAlign.Start)
    .onClick(() => AppRouter.toCommodityDetailPage(commodity.commodityId))
  }

  /** 追问建议：点击直接发送 */
  @Builder
  quickQuestionList(questions: string[]) {
    Column({ space: 6 }) {
      ForEach(questions, (question: string) => {
        Row() {
          Text(question)
            .fontSize(12)
            .fontColor($r('[module_base].color.txt_color'))
            .layoutWeight(1)
          SymbolGlyph($r('sys.symbol.chevron_right'))
            .fontSize(12)
            .fontColor([$r('[module_base].color.txt_color_999')])
        }
        .width('100%')
        .padding({ left: 12, right: 12, top: 10, bottom: 10 })
        .backgroundColor(Color.White)
        .borderRadius(10)
        .border({ width: 1, color: $r('[module_base].color.line_gray') })
        .onClick(() => {
          this.sendMessage(question);
        })
      }, (question: string) => question)
    }
    .width('100%')
    .margin({ top: 8 })
  }

  /** 趣味答题 + 换一批 */
  @Builder
  quizCard(question: string) {
    Column() {
      Column() {
        Text('趣味答题')
          .fontSize(9)
          .fontColor(Color.White)
          .backgroundColor($r('[module_base].color.ai_quiz_pink'))
          .borderRadius(4)
          .padding({ left: 5, right: 5, top: 2, bottom: 2 })
        Text(question)
          .fontSize(12)
          .lineHeight(19)
          .fontColor($r('[module_base].color.txt_color'))
          .width('100%')
          .margin({ top: 8 })
      }
      .width('100%')
      .padding(12)
      .backgroundColor(Color.White)
      .borderRadius(12)
      .alignItems(HorizontalAlign.Start)

      Row() {
        Text('换一批')
          .fontSize(11)
          .fontColor($r('[module_base].color.txt_color_666'))
          .padding({ left: 12, right: 12, top: 5, bottom: 5 })
          .backgroundColor(Color.White)
          .borderRadius(12)
          .border({ width: 1, color: $r('[module_base].color.line_gray') })
          .onClick(() => this.refreshWelcome())
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .margin({ top: 8 })
    }
    .width('100%')
  }

  @Builder
  aiMessage(message: AiChatMessage) {
    Column() {
      if (message.typing) {
        this.thinkingCard()
      } else {
        this.answerCard(message)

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
          .margin({ top: 8 })
        }

        if (message.commodity !== null) {
          this.commodityCard(message.commodity)
        }

        if (message.quickQuestions.length > 0) {
          this.quickQuestionList(message.quickQuestions)
        }

        if (message.quizQuestion.length > 0) {
          this.quizCard(message.quizQuestion)
        }
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .margin({ top: 12 })
  }

  @Builder
  shortcutBar() {
    Scroll() {
      Row({ space: 8 }) {
        ForEach(this.shortcuts, (item: AiShortcutItem) => {
          Row({ space: 4 }) {
            SymbolGlyph(item.icon)
              .fontSize(13)
              .fontColor([$r('[module_base].color.txt_color_666')])
            Text(item.label)
              .fontSize(12)
              .fontColor($r('[module_base].color.txt_color_666'))
          }
          .padding({ left: 10, right: 10, top: 6, bottom: 6 })
          .backgroundColor(Color.White)
          .borderRadius(15)
          .border({ width: 1, color: $r('[module_base].color.line_gray') })
          .onClick(() => this.sendMessage(item.prompt))
        }, (item: AiShortcutItem) => item.label)
      }
      .padding({ left: 12, right: 12 })
    }
    .width('100%')
    .height(42)
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .padding({ top: 6, bottom: 6 })
  }

  @Builder
  inputBar() {
    Row({ space: 8 }) {
      Row() {
        SymbolGlyph($r('sys.symbol.camera'))
          .fontSize(20)
          .fontColor([$r('[module_base].color.txt_color_666')])
          .onClick(() => ToastUtil.show('拍照识菜为演示功能'))

        if (this.isReplying) {
          Text('点击右侧按钮停止生成回答')
            .fontSize(12)
            .fontColor($r('[module_base].color.txt_color_999'))
            .layoutWeight(1)
            .maxLines(1)
            .margin({ left: 8 })
        } else {
          TextInput({ text: $$this.inputText, placeholder: '问我问题或让我加购商品～' })
            .layoutWeight(1)
            .height(40)
            .fontSize(13)
            .placeholderFont({ size: 12, weight: FontWeight.Normal }) // 👈 单独设置提示文字的大小和粗细
            .backgroundColor(Color.Transparent)
            .padding({ left: 8, right: 8 })
            .placeholderColor($r('[module_base].color.txt_color_999'))
            .onSubmit(() => {
              this.sendCurrentMessage();
            })
        }

        SymbolGlyph($r('sys.symbol.mic'))
          .fontSize(20)
          .fontColor([$r('[module_base].color.txt_color_666')])
          .onClick(() => ToastUtil.show('语音输入为演示功能'))
      }
      .layoutWeight(1)
      .height(44)
      .padding({ left: 10, right: 10 })
      .backgroundColor($r('[module_base].color.white_f6'))
      .borderRadius(22)

      Stack() {
        if (this.isReplying) {
          Text('■')
            .fontSize(12)
            .fontColor(Color.White)
        } else {
          SymbolGlyph(this.inputText.trim().length > 0 ? $r('sys.symbol.arrow_up') : $r('sys.symbol.plus'))
            .fontSize(18)
            .fontColor([Color.White])
        }
      }
      .width(40)
      .height(40)
      .borderRadius(20)
      .backgroundColor(this.isReplying ? $r('[module_base].color.ai_purple') :
        (this.inputText.trim().length > 0 ? $r('[module_base].color.green_color') :
          $r('[module_base].color.gray_color')))
      .onClick(() => {
        if (this.isReplying) {
          this.stopReplying();
        } else if (this.inputText.trim().length > 0) {
          this.sendCurrentMessage();
        } else {
          ToastUtil.show('拍照、上传图片为演示功能');
        }
      })
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: 6, bottom: 8 })
    .backgroundColor(Color.White)
  }

  build() {
    Column() {
      this.headerBuilder()

      List({ scroller: this.listScroller }) {
        ForEach(this.messages, (message: AiChatMessage) => {
          ListItem() {
            if (message.fromUser) {
              this.userMessage(message)
            } else {
              this.aiMessage(message)
            }
          }
        }, (message: AiChatMessage) => this.messageKey(message))

        ListItem() {
          Column().height(10).width('100%')
        }
      }
      .layoutWeight(1)
      .width('100%')
      .padding({ left: 12, right: 12 })
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)

      this.shortcutBar()
      this.inputBar()
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('[module_base].color.bg_color'))
  }
}
