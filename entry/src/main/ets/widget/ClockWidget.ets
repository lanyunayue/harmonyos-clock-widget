/**
 * 时钟卡片组件
 * 描述：桌面时钟小组件，包含模拟时钟和数字时钟显示
 * 作者：巫伟鑫
 * 日期：2025-02-15
 */

import { ClockWidgetController } from '../controller/ClockWidgetController'

// 定义卡片尺寸枚举
enum WidgetSize {
  SMALL = '2x2',   // 小尺寸卡片
  MEDIUM = '4x2',  // 中尺寸卡片
  LARGE = '4x4'    // 大尺寸卡片
}

// 时间数据接口
interface TimeData {
  hours: number    // 小时
  minutes: number  // 分钟
  seconds: number  // 秒
  date: string     // 日期字符串
  weekDay: string  // 星期字符串
}

@Component
export struct ClockWidget {
  // 当前时间状态
  @State currentTime: TimeData = {
    hours: 0,
    minutes: 0,
    seconds: 0,
    date: '',
    weekDay: ''
  }

  // 卡片尺寸，默认为中尺寸
  @Prop widgetSize: WidgetSize = WidgetSize.MEDIUM

  // 定时器ID
  private timerId: number = -1

  // 星期名称数组
  private weekDays: string[] = ['周日', '周一', '周二', '周三', '周四', '周五', '周六']

  /**
   * 组件即将出现时的生命周期回调
   * 启动定时器，每秒更新一次时间
   */
  aboutToAppear() {
    this.updateTime()
    this.startTimer()
  }

  /**
   * 组件即将消失时的生命周期回调
   * 清除定时器，避免内存泄漏
   */
  aboutToDisappear() {
    this.stopTimer()
  }

  /**
   * 启动定时器
   * 每秒更新一次时间显示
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
   * 更新当前时间
   * 从系统获取当前时间并格式化显示
   */
  private updateTime() {
    const now = new Date()
    this.currentTime = {
      hours: now.getHours(),
      minutes: now.getMinutes(),
      seconds: now.getSeconds(),
      date: this.formatDate(now),
      weekDay: this.weekDays[now.getDay()]
    }
  }

  /**
   * 格式化日期字符串
   * @param date 日期对象
   * @returns 格式化后的日期字符串，如 "2025-02-15"
   */
  private formatDate(date: Date): string {
    const year = date.getFullYear()
    const month = this.padZero(date.getMonth() + 1)
    const day = this.padZero(date.getDate())
    return `${year}-${month}-${day}`
  }

  /**
   * 数字补零
   * @param num 输入数字
   * @returns 补零后的两位字符串
   */
  private padZero(num: number): string {
    return num < 10 ? `0${num}` : `${num}`
  }

  /**
   * 计算时针旋转角度
   * 时针每小时转30度，每分钟额外转0.5度
   * @returns 旋转角度（弧度）
   */
  private getHourRotation(): number {
    const hour = this.currentTime.hours % 12
    const minute = this.currentTime.minutes
    const degree = hour * 30 + minute * 0.5
    return degree
  }

  /**
   * 计算分针旋转角度
   * 分针每分钟转6度，每秒额外转0.1度
   * @returns 旋转角度（弧度）
   */
  private getMinuteRotation(): number {
    const minute = this.currentTime.minutes
    const second = this.currentTime.seconds
    const degree = minute * 6 + second * 0.1
    return degree
  }

  /**
   * 计算秒针旋转角度
   * 秒针每秒转6度
   * @returns 旋转角度（弧度）
   */
  private getSecondRotation(): number {
    return this.currentTime.seconds * 6
  }

  /**
   * 点击卡片的回调
   * 跳转至闹钟应用或主页面
   */
  private onCardClick() {
    ClockWidgetController.navigateToClockApp()
  }

  build() {
    // 根据卡片尺寸选择不同的布局
    Column() {
      // 模拟时钟表盘
      this.buildAnalogClock()

      // 数字时钟和日期（仅在中尺寸和大尺寸显示）
      if (this.widgetSize !== WidgetSize.SMALL) {
        this.buildDigitalClock()
      }
    }
    .width('100%')
    .height('100%')
    .padding(12)
    .justifyContent(FlexAlign.Center)
    .onClick(() => this.onCardClick())
  }

  /**
   * 构建模拟时钟表盘
   * 使用 Stack 叠加布局绘制时钟各部件
   */
  @Builder
  private buildAnalogClock() {
    Stack({ alignContent: Alignment.Center }) {
      // 表盘外框
      Circle()
        .stroke($r('app.color.clock_border'), 3)
        .fill(Color.Transparent)
        .width(this.getClockSize())
        .height(this.getClockSize())

      // 表盘刻度（12个大刻度）
      ForEach(Array.from({ length: 12 }, (_, i) => i), (index: number) => {
        Rect()
          .width(2)
          .height(8)
          .fill($r('app.color.clock_mark'))
          .translate({ y: -this.getClockSize() / 2 + 8 })
          .rotate({ angle: index * 30, centerX: '50%', centerY: this.getClockSize() / 2 })
      })

      // 时针
      Rect()
        .width(4)
        .height(this.getClockSize() * 0.25)
        .fill($r('app.color.clock_hour_hand'))
        .borderRadius(2)
        .rotate({
          angle: this.getHourRotation(),
          centerX: '50%',
          centerY: '80%'
        })
        .translate({ y: -this.getClockSize() * 0.1 })

      // 分针
      Rect()
        .width(3)
        .height(this.getClockSize() * 0.35)
        .fill($r('app.color.clock_minute_hand'))
        .borderRadius(1.5)
        .rotate({
          angle: this.getMinuteRotation(),
          centerX: '50%',
          centerY: '85%'
        })
        .translate({ y: -this.getClockSize() * 0.15 })

      // 秒针
      Rect()
        .width(1.5)
        .height(this.getClockSize() * 0.4)
        .fill(Color.Red)
        .borderRadius(0.75)
        .rotate({
          angle: this.getSecondRotation(),
          centerX: '50%',
          centerY: '87.5%'
        })
        .translate({ y: -this.getClockSize() * 0.175 })
        .animation({
          duration: 200,
          curve: Curve.EaseOut
        })

      // 中心点
      Circle()
        .width(8)
        .height(8)
        .fill(Color.Red)
    }
    .width(this.getClockSize())
    .height(this.getClockSize())
  }

  /**
   * 构建数字时钟显示
   * 包含时间、日期和星期信息
   */
  @Builder
  private buildDigitalClock() {
    Column() {
      // 数字时间显示
      Text(`${this.padZero(this.currentTime.hours)}:${this.padZero(this.currentTime.minutes)}:${this.padZero(this.currentTime.seconds)}`)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.primary_text'))
        .margin({ top: 12, bottom: 4 })

      // 日期和星期显示
      Text(`${this.currentTime.date} ${this.currentTime.weekDay}`)
        .fontSize(12)
        .fontColor($r('app.color.secondary_text'))
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
  }

  /**
   * 根据卡片尺寸获取时钟大小
   * @returns 时钟直径（vp）
   */
  private getClockSize(): number {
    switch (this.widgetSize) {
      case WidgetSize.SMALL:
        return 80
      case WidgetSize.MEDIUM:
        return 100
      case WidgetSize.LARGE:
        return 150
      default:
        return 100
    }
  }
}
