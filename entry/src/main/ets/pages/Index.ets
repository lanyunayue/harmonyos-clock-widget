/**
 * 主页面 Index
 * 描述：时钟小组件应用的主入口页面，展示时钟预览和卡片添加说明
 * 作者：巫伟鑫
 * 日期：2025-02-15
 */

import { router } from '@kit.ArkUI'

@Entry
@Component
struct Index {
  // 当前小时
  @State currentHours: number = 0
  // 当前分钟
  @State currentMinutes: number = 0
  // 当前秒
  @State currentSeconds: number = 0
  // 当前日期字符串
  @State currentDate: string = ''
  // 当前星期
  @State currentWeekDay: string = ''

  // 定时器ID
  private timerId: number = -1

  // 星期名称数组
  private weekDays: string[] = ['星期日', '星期一', '星期二', '星期三', '星期四', '星期五', '星期六']

  /**
   * 页面即将出现时的生命周期回调
   * 启动时间更新定时器
   */
  aboutToAppear() {
    this.updateTime()
    this.startTimer()
  }

  /**
   * 页面即将消失时的生命周期回调
   * 清除定时器，释放资源
   */
  aboutToDisappear() {
    this.stopTimer()
  }

  /**
   * 启动每秒更新的定时器
   */
  private startTimer() {
    this.timerId = setInterval(() => {
      this.updateTime()
    }, 1000)
  }

  /**
   * 停止定时器
   */
  private stopTimer() {
    if (this.timerId !== -1) {
      clearInterval(this.timerId)
      this.timerId = -1
    }
  }

  /**
   * 更新当前时间显示
   */
  private updateTime() {
    const now = new Date()
    this.currentHours = now.getHours()
    this.currentMinutes = now.getMinutes()
    this.currentSeconds = now.getSeconds()
    this.currentDate = this.formatDate(now)
    this.currentWeekDay = this.weekDays[now.getDay()]
  }

  /**
   * 格式化日期字符串
   * @param date 日期对象
   * @returns 格式化后的日期
   */
  private formatDate(date: Date): string {
    const year = date.getFullYear()
    const month = this.padZero(date.getMonth() + 1)
    const day = this.padZero(date.getDate())
    return `${year}年${month}月${day}日`
  }

  /**
   * 数字补零
   * @param num 输入数字
   * @returns 两位数字符串
   */
  private padZero(num: number): string {
    return num < 10 ? `0${num}` : `${num}`
  }

  /**
   * 计算时针角度
   */
  private getHourRotation(): number {
    const hour = this.currentHours % 12
    return hour * 30 + this.currentMinutes * 0.5
  }

  /**
   * 计算分针角度
   */
  private getMinuteRotation(): number {
    return this.currentMinutes * 6 + this.currentSeconds * 0.1
  }

  /**
   * 计算秒针角度
   */
  private getSecondRotation(): number {
    return this.currentSeconds * 6
  }

  build() {
    Column() {
      // 顶部标题栏
      this.buildHeader()

      // 时钟预览区域
      this.buildClockPreview()

      // 数字时间显示
      this.buildDigitalTime()

      // 功能说明区域
      this.buildFeatureSection()

      // 添加卡片指引
      this.buildGuideSection()

      // 底部版权信息
      this.buildFooter()
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.app_background'))
    .padding({ top: 20, left: 16, right: 16, bottom: 20 })
  }

  /**
   * 构建顶部标题栏
   */
  @Builder
  private buildHeader() {
    Row() {
      Text('桌面时钟')
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.primary_text'))
    }
    .width('100%')
    .padding({ bottom: 20 })
  }

  /**
   * 构建时钟预览区域
   * 使用 Canvas 绘制精美的模拟时钟
   */
  @Builder
  private buildClockPreview() {
    Stack({ alignContent: Alignment.Center }) {
      // 表盘外圈
      Circle()
        .width(240)
        .height(240)
        .stroke($r('app.color.clock_border_primary'), 6)
        .fill(Color.Transparent)
        .shadow({
          radius: 20,
          color: 'rgba(0, 0, 0, 0.1)',
          offsetX: 0,
          offsetY: 4
        })

      // 表盘内圈
      Circle()
        .width(230)
        .height(230)
        .fill($r('app.color.clock_face'))

      // 小时刻度（12个）
      ForEach(Array.from({ length: 12 }, (_, i) => i), (index: number) => {
        Rect()
          .width(3)
          .height(15)
          .fill($r('app.color.clock_hour_mark'))
          .borderRadius(1.5)
          .translate({ y: -100 })
          .rotate({ angle: index * 30, centerX: '50%', centerY: 115 })
      })

      // 分钟刻度（60个小刻度）
      ForEach(Array.from({ length: 60 }, (_, i) => i), (index: number) => {
        if (index % 5 !== 0) {
          Rect()
            .width(1)
            .height(6)
            .fill($r('app.color.clock_minute_mark'))
            .translate({ y: -104 })
            .rotate({ angle: index * 6, centerX: '50%', centerY: 115 })
        }
      })

      // 数字刻度（3, 6, 9, 12）
      Text('12')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.clock_number'))
        .translate({ y: -85 })

      Text('3')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.clock_number'))
        .translate({ x: 85, y: 0 })

      Text('6')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.clock_number'))
        .translate({ y: 85 })

      Text('9')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.clock_number'))
        .translate({ x: -85, y: 0 })

      // 时针
      Rect()
        .width(6)
        .height(60)
        .fill($r('app.color.clock_hour_hand'))
        .borderRadius(3)
        .rotate({
          angle: this.getHourRotation(),
          centerX: '50%',
          centerY: '85%'
        })
        .translate({ y: -25 })

      // 分针
      Rect()
        .width(4)
        .height(80)
        .fill($r('app.color.clock_minute_hand'))
        .borderRadius(2)
        .rotate({
          angle: this.getMinuteRotation(),
          centerX: '50%',
          centerY: '87.5%'
        })
        .translate({ y: -35 })

      // 秒针
      Rect()
        .width(2)
        .height(95)
        .fill('#E74C3C')
        .borderRadius(1)
        .rotate({
          angle: this.getSecondRotation(),
          centerX: '50%',
          centerY: '89%'
        })
        .translate({ y: -42 })
        .animation({
          duration: 300,
          curve: Curve.EaseOut
        })

      // 中心圆点
      Circle()
        .width(12)
        .height(12)
        .fill('#E74C3C')

      // 中心小圆点
      Circle()
        .width(4)
        .height(4)
        .fill(Color.White)
    }
    .width('100%')
    .height(280)
    .margin({ top: 10, bottom: 20 })
  }

  /**
   * 构建数字时间显示区域
   */
  @Builder
  private buildDigitalTime() {
    Column() {
      // 数字时钟
      Text(`${this.padZero(this.currentHours)}:${this.padZero(this.currentMinutes)}:${this.padZero(this.currentSeconds)}`)
        .fontSize(36)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.primary_text'))
        .letterSpacing(2)

      // 日期和星期
      Text(`${this.currentDate} ${this.currentWeekDay}`)
        .fontSize(16)
        .fontColor($r('app.color.secondary_text'))
        .margin({ top: 8 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
    .padding({ bottom: 30 })
  }

  /**
   * 构建功能特性说明区域
   */
  @Builder
  private buildFeatureSection() {
    Column() {
      Text('功能特性')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.primary_text'))
        .width('100%')
        .margin({ bottom: 12 })

      // 功能列表
      this.buildFeatureItem('模拟时钟', '经典表盘设计，时分秒针实时转动')
      this.buildFeatureItem('数字时钟', '清晰的数字显示，包含日期和星期')
      this.buildFeatureItem('桌面卡片', '支持多种尺寸，一键添加到桌面')
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(12)
    .margin({ bottom: 16 })
  }

  /**
   * 构建单个功能项
   * @param title 功能标题
   * @param desc 功能描述
   */
  @Builder
  private buildFeatureItem(title: string, desc: string) {
    Row() {
      Column() {
        Text(title)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.primary_text'))

        Text(desc)
          .fontSize(12)
          .fontColor($r('app.color.secondary_text'))
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding({ top: 8, bottom: 8 })
  }

  /**
   * 构建添加卡片指引区域
   */
  @Builder
  private buildGuideSection() {
    Column() {
      Text('如何添加到桌面')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.primary_text'))
        .width('100%')
        .margin({ bottom: 12 })

      this.buildGuideStep(1, '在桌面双指捏合或长按空白区域')
      this.buildGuideStep(2, '点击"服务卡片"入口')
      this.buildGuideStep(3, '在应用列表中找到"桌面时钟"')
      this.buildGuideStep(4, '选择喜欢的卡片样式，添加到桌面')
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(12)
    .margin({ bottom: 16 })
  }

  /**
   * 构建单步指引
   * @param step 步骤编号
   * @param text 步骤说明
   */
  @Builder
  private buildGuideStep(step: number, text: string) {
    Row() {
      Text(`${step}`)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .width(24)
        .height(24)
        .textAlign(TextAlign.Center)
        .backgroundColor($r('app.color.primary_color'))
        .borderRadius(12)

      Text(text)
        .fontSize(14)
        .fontColor($r('app.color.primary_text'))
        .margin({ left: 12 })
        .layoutWeight(1)
    }
    .width('100%')
    .padding({ top: 6, bottom: 6 })
  }

  /**
   * 构建底部版权信息
   */
  @Builder
  private buildFooter() {
    Column() {
      Text('桌面时钟小组件 v1.0.0')
        .fontSize(12)
        .fontColor($r('app.color.secondary_text'))

      Text('作者：巫伟鑫  2025-02-15')
        .fontSize(12)
        .fontColor($r('app.color.secondary_text'))
        .margin({ top: 4 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
    .margin({ top: 10 })
  }
}
