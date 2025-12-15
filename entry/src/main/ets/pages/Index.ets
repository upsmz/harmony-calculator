@Entry
@Component
struct Index {
  @State display: string = '0';     // 显示屏上的内容

  // 计算状态
  private firstValue: number | null = null;   // 第一个操作数
  private operator: string | null = null;     // 当前运算符
  private waitingSecond: boolean = false;     // 是否在等待输入第二个数

  build() {
    Column() {
      // 顶部标题（简单版，只写“计算器”）
      Row() {
        Text('计算器')
          .fontSize(22)
          .fontWeight(FontWeight.Medium)
      }
      .width('100%')
      .margin({ top: 16, bottom: 8, left: 16 })

      // 显示区域
      Row() {
        Text(this.display)
          .fontSize(40)
          .fontWeight(FontWeight.Medium)
          .textAlign(TextAlign.End)
          .width('100%')
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 20, bottom: 20 })

      // 按键区域：4 行 × 4 列，布局类似手机计算器
      // 第 1 行： 7  8  9  ÷
      Row() {
        this.numButton('7')
        this.numButton('8')
        this.numButton('9')
        this.opButton('÷', '/')
      }
      .width('100%')
      .padding({ left: 16, right: 16 })

      // 第 2 行： 4  5  6  ×
      Row() {
        this.numButton('4')
        this.numButton('5')
        this.numButton('6')
        this.opButton('×', '*')
      }
      .width('100%')
      .padding({ left: 16, right: 16 })

      // 第 3 行： 1  2  3  -
      Row() {
        this.numButton('1')
        this.numButton('2')
        this.numButton('3')
        this.opButton('-', '-')
      }
      .width('100%')
      .padding({ left: 16, right: 16 })

      // 第 4 行： 0  .  C  +
      Row() {
        // 0
        this.numButton('0')

        // 小数点
        Button('.')
          .width('22%')
          .height(48)
          .margin({ right: 8, top: 8 })
          .backgroundColor('#000000')
          .fontColor('#FFFFFF')
          .borderRadius(12)
          .onClick(() => {
            this.pressDot();
          })

        // 清空 C
        Button('C')
          .width('22%')
          .height(48)
          .margin({ right: 8, top: 8 })
          .backgroundColor('#000000')
          .fontColor('#FFFFFF')
          .borderRadius(12)
          .onClick(() => {
            this.pressClear();
          })

        // 加号 +
        Button('+')
          .width('22%')
          .height(48)
          .margin({ top: 8 })
          .backgroundColor('#000000')
          .fontColor('#FFFFFF')
          .borderRadius(12)
          .onClick(() => {
            this.pressOp('+');
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16 })

      // 第 5 行： =  （单独一行，宽一点）
      Row() {
        Button('=')
          .width('90%')
          .height(48)
          .margin({ top: 8 })
          .backgroundColor('#000000')
          .fontColor('#FFFFFF')
          .borderRadius(12)
          .onClick(() => {
            this.pressEquals();
          })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .padding({ left: 16, right: 16, bottom: 24 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White)
  }

  // --------- UI 小组件（按键） ---------

  // 数字键 0~9
  @Builder
  numButton(label: string) {
    Button(label)
      .width('22%')
      .height(48)
      .margin({ right: 8, top: 8 })
      .backgroundColor('#000000' +
        '')
      .borderRadius(12)
      .onClick(() => {
        this.pressDigit(label);
      })
  }

  // 运算符键（+ - × ÷）
  @Builder
  opButton(showText: string, op: string) {
    Button(showText)
      .width('22%')
      .height(48)
      .margin({ top: 8 })
      .backgroundColor('#000000')      // 黑色键帽
      .fontColor('#FFFFFF')            // 白色符号
      .borderRadius(12)
      .onClick(() => {
        this.pressOp(op);
      })
  }

  // --------- 按键逻辑 ---------

  // 按下数字
  private pressDigit(d: string) {
    // 如果刚按过运算符，开始输入第二个数
    if (this.waitingSecond || this.display === '0' || this.display === '错误') {
      this.display = d;
      this.waitingSecond = false;
    } else {
      this.display = this.display + d;
    }
  }

  // 按下小数点
  private pressDot() {
    if (this.waitingSecond || this.display === '错误') {
      this.display = '0.';
      this.waitingSecond = false;
      return;
    }
    if (this.display.indexOf('.') === -1) {
      this.display = this.display + '.';
    }
  }

  // 按下运算符
  private pressOp(op: string) {
    let current = Number.parseFloat(this.display);
    if (Number.isNaN(current)) {
      this.display = '错误';
      this.firstValue = null;
      this.operator = null;
      this.waitingSecond = false;
      return;
    }

    if (this.firstValue === null) {
      // 第一次按运算符：保存第一个数
      this.firstValue = current;
    } else if (this.operator !== null && !this.waitingSecond) {
      // 连续运算：先算出上一次结果
      let tmp = this.applyOp(this.firstValue, current, this.operator);
      if (tmp === null) {
        this.display = '错误：除数为 0';
        this.firstValue = null;
        this.operator = null;
        this.waitingSecond = false;
        return;
      }
      this.firstValue = tmp;
      this.display = this.formatNumber(tmp);
    }

    this.operator = op;
    this.waitingSecond = true; // 等待输入第二个数
  }

  // 按下等号
  private pressEquals() {
    if (this.firstValue === null || this.operator === null) {
      return;
    }

    let current = Number.parseFloat(this.display);
    if (Number.isNaN(current)) {
      this.display = '错误';
      this.firstValue = null;
      this.operator = null;
      this.waitingSecond = false;
      return;
    }

    let result = this.applyOp(this.firstValue, current, this.operator);
    if (result === null) {
      this.display = '错误：除数为 0';
      this.firstValue = null;
      this.operator = null;
      this.waitingSecond = false;
      return;
    }

    this.display = this.formatNumber(result);
    // 计算结束，重置状态（也可以保留结果继续算，这里选简单写法）
    this.firstValue = null;
    this.operator = null;
    this.waitingSecond = true; // 再按数字就当作新一轮输入
  }

  // 清空 C
  private pressClear() {
    this.display = '0';
    this.firstValue = null;
    this.operator = null;
    this.waitingSecond = false;
  }

  // 实际做运算
  private applyOp(a: number, b: number, op: string): number | null {
    switch (op) {
      case '+':
        return a + b;
      case '-':
        return a - b;
      case '*':
        return a * b;
      case '/':
        if (b === 0) {
          return null;
        }
        return a / b;
      default:
        return null;
    }
  }

  // 结果格式化：保留 6 位小数，去掉多余的 0
  private formatNumber(n: number): string {
    return Number(n.toFixed(6)).toString();
  }
}