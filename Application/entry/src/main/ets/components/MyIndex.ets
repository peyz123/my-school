import { router } from "@kit.ArkUI";

class MyNavItem{
  //这个类中只需要图标和文字
  icon:Resource;
  mytxt:string
  constructor(icon:Resource,mytxt:string) {
    this.icon=icon
    this.mytxt=mytxt
  }
}
//@Entry
@Component
export default struct MyIndex{
  //首先接收这个双向传递的变量
  @Link mynav_index:number
  //这里显示的是图标和文字，这里类型应该是图标和文字的合体
  @State navItems:Array<MyNavItem>=[
    new MyNavItem($r("app.media.icon1"),"爱心捐助"),
    new MyNavItem($r("app.media.icon2"),"旧书交易"),
    new MyNavItem($r("app.media.icon4"),"店铺辣评"),
    new MyNavItem($r("app.media.icon3"),"跳蚤市场")
  ]
  //先构建一个图标和文字组成的卡片式布局的功能项
  @State functionItems:Array<MyNavItem>=[
    new MyNavItem($r("app.media.icon7"),"校园馊点子"),
    new MyNavItem($r("app.media.icon6"),"校园公平秤"),
    new MyNavItem($r("app.media.icon5"),"小众游推荐"),
    new MyNavItem($r("app.media.icon8"),"毕业留念景")
  ]
  //子类中也需要有一个方法才可以调用父类的方法，定义一个方法
  //()=>{}这是ES6的规则，相当于没有动作函数
  onClickAction=()=>{}
  build() {
    Scroll() {
      Column() {
        //首页最上面是一个轮播图，Swiper组件是轮播图组件
        Swiper() {
          Image($r("app.media.lunbo1"))
            .width("100%")
          Image($r("app.media.lunbo2"))
            .width("100%")
          Image($r("app.media.lunbo3"))
            .width("100%")
        }

        //下面由四个导航项对应app的四个分类，
        //这里也是图标和数组的对应关系，这里最好的方法是循环
        //由于上面定义一个导航的数组，这里只需要ForEach循环数组中的每一项，进行显示设置
        //这里ForEach中每一个循环项是横向排列，使用横向元素把ForEach包起来
        Row() {
          ForEach(this.navItems, (item: MyNavItem,index:number) => {
            Column() {
              Image(item.icon)
                .width("80%")
                .borderRadius(15)
                .margin({top:10})
              Text(item.mytxt)
                .fontSize(17)
                .margin({ top: 20,bottom:10 })
            }
            .backgroundColor(Color.Pink)
            .width("23%")
            .borderRadius(20)
            .margin({ right: 10 })
            .onClick(()=>{
              //先改变变量
              this.mynav_index=index
              //再跳转Tabs页面
              this.onClickAction()
            })
          })
        }
        .margin({ top: 30, bottom: 30 })

        //这里是卡片式布局，也是app中单独开发的功能，由于4个元素有横有竖，
        //放在一个ForEach的循环中，使用弹性盒子，弹性盒子一行满就可以换行
        Flex({
          direction: FlexDirection.Row,
          wrap: FlexWrap.Wrap
        }) {
          ForEach(this.functionItems, (item: MyNavItem) => {
            Column() {
              Image(item.icon)
                .width("60%")
                .borderRadius(20)
                .margin({ top: 10, bottom: 10 })
              Text(item.mytxt)
                .fontSize(20)
                .margin({ bottom: 20 })
            }
            .backgroundColor("#B266FF")
            .width("50%")
            .border({ width: 2, style: BorderStyle.Solid, color: Color.Pink })
            .onClick(()=>{
              if(item.mytxt=="小众游推荐"){
                router.pushUrl({
                  url:"pages/mysuggest"
                })
              }else if (item.mytxt=="校园公平秤"){
                router.pushUrl({
                  url:"pages/mybluetooth"
                })
              }
            })
          })
        }
      }
      .backgroundImage($r("app.media.index_bk"))
      .backgroundImageSize(ImageSize.FILL)
    }
  }
}