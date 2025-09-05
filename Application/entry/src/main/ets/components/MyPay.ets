//@Entry
@CustomDialog
@Component
export default struct MyPay{
  //凡是鸿蒙自定义对话框，都有一个Controller
  private mycontroller:CustomDialogController
  //把子类的onClickAction方法初始化
  onClickAction=()=>{}
  build() {
    Column(){
      Text("      小提示      ")
      Text("请扫描二维码，通过二维码进行后续操作。")
        .fontSize(20)
        .fontColor(Color.Blue)
      Text("注意：")
        .fontSize(25)
        .fontColor(Color.Red)
        .width("100%")
        .textAlign(TextAlign.Start)
      Text("1----如果下面的是付款码，请不要轻易进行付款交易，联系客服。")
        .fontSize(20)
      Text("2----扫描二维码后会显示具体项目的联系人，提醒用户选择校内交易")
        .fontSize(20)
      //二维码组件是QRCode
      //QRCode里面的参数就是扫码后显示的信息
      QRCode("请打电话联系校内负责人：1XXXXXXXXXXX，进行具体事宜的洽谈")
        .width("100%")
        .margin({top:40,bottom:40})
      Text("声明：没有经过客服确认的付款或者是超出校园内的交易，安全性请自行负责")
        .fontColor(Color.Red)
        .fontSize(20)
      Button("关闭")
        .width("80%")
        .height(40)
        .onClick(()=>{
          //由于对话框是父类调用，关闭也是父类
          //使用父类覆盖子类方法
          this.onClickAction()
        })
    }
  }
}