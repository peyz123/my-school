import MyIndex from "../components/MyIndex"
import Category from "../components/Category"
import AiAnswer from "../components/AiAnswer"
import MyHeader from "../components/MyHeader"
import Mine from "../components/Mine"
import MyGoodsInfo from "../raw_file/mygoods.json"
import {mygoods}  from "../model/mygoods"
import cloud from "@hw-agconnect/cloud"

@Entry
@Component
struct Index {
  //这里需要定义一个全局变量去接收查询出来的商品
  @State mygoodlist:Array<mygoods>=[]
  //这里定义一个管理的变量
  @State nav_index:number=0
  //由于每个tab标签都有一个不同的图标，这里定义一个数组
  @State iconArray:Array<Resource>=[
    $r("app.media.icon9"),
    $r("app.media.icon10"),
    $r("app.media.icon11"),
    $r("app.media.icon12")
  ]
  //这里还需要一个tab标签对应文字的数组，还需要一个文字的数组
  @State tipArray:Array<string>=[
    "首页",
    "分类",
    "客服",
    "我的"
  ]
  //这里初始化一个Controller,控制着Tab的导航切换
  private mytabcontroller:TabsController=new TabsController();
  //使用@Builder注解实现自己的布局方法
  //同于每一个tabBar都有自己的图标，这个参数customNav跟上一个index的索引
  //在鸿蒙中没有int float,只有number，这个就是数值的类型
  @Builder
  customNav(index:number){
    //方法的函数体中实现自己的布局
    Column(){
      Image(this.iconArray[index])
        .width(40)
        .height(40)
        .margin({bottom:2})
      Text(this.tipArray[index])
        .fontSize(13)
    }
  }
  build() {
    //使用Tab标签来实现导航，一个TabContent就是一个导航
    Tabs({barPosition:BarPosition.End,controller:this.mytabcontroller}){
      TabContent(){
        Column() {
          //在首页上加入MyHeader
          MyHeader({
            mytitle: "首页",
            myboolean: false
          })
          MyIndex({
            mynav_index: $nav_index,
            onClickAction: () => {
              //这里的Tabs导航项中，分类页应该是1
              this.mytabcontroller.changeIndex(1)
            }
          })
        }
      }.tabBar(this.customNav(0))
      TabContent(){
        Column() {
          MyHeader({
            mytitle: "分类",
            myboolean: false
          })
          //传输组件变量，还需要把变量放在组件中，这里是单向传递，使用this
          Category({
            changebg: this.nav_index,
            mymockdata:this.mygoodlist
          })
        }

      }.tabBar(this.customNav(1))
      TabContent(){
        Column() {
          MyHeader({
            mytitle:"智能客服",
            myboolean:false
          })
          AiAnswer()
        }

      }.tabBar(this.customNav(2))
      TabContent(){
        Column() {
          MyHeader({
            mytitle: "我的",
            myboolean: false
          })
          Mine()
        }
      }.tabBar(this.customNav(3))
    }
    .onChange(async (index)=>{
      //这个index表示切换到了哪一个导航
      //首先定义商品表数据库
      let mygooddata=cloud.database({
        zoneName:"two",
        objectTypeInfo:MyGoodsInfo
      })
      //进行数据库的查询
      await mygooddata.collection(mygoods).query().get().then((res)=>{
        this.mygoodlist=res
      })
    })
  }

}
