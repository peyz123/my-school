//右侧导航需要模拟的json数据
// import mydata from "../mock/mydata"
import MyGoods from "../model/MyGood"
import { StartOptions } from "@kit.AbilityKit"
import { router } from "@kit.ArkUI"
import MyGoodInfo from "../raw_file/mygoods.json"
import {mygoods} from "../model/mygoods"
import cloud from "@hw-agconnect/cloud"

class MyCustomCategory{
  goodlist:Array<MyGoods>
  constructor(goodlist:Array<MyGoods>) {
    this.goodlist=goodlist
  }
}

 //@Entry
@Component
export default struct Category{
  //@Prop mynav_index:number

  @Prop mymockdata:Array<mygoods>
  //先创建一个分类的数据
  @State mycategoryes:Array<string>=[
    "爱心捐助",
    "旧书交易",
    "店铺辣评",
    "跳蚤市场"
  ]
  //这里接收首页传过来改变状态的变量，单向传递@Prop进行接收
  //@Prop mynav_index:number
  //先定义一个导航栏被选中栏目项的背景色变量，由于背景色直接控制有问题
  //这里把这个变量理解成开关,
  @Prop @Watch("control_right") changebg:number

  //下面是实现观察者的方法
  private control_right(){
    this.myright_scroller.scrollToIndex(this.changebg)  //不能加,true
  }

  //设置一个全局的右侧List的Scroller控制器，其动作由左侧导航来控制
  private  myright_scroller:Scroller=new Scroller()
  //这里先定义一个左侧的ListScroller
  private myleft_scroller:Scroller=new Scroller();
  //在build方法前执行aboutToAppear方法，这里加载所有的物品
  async aboutToAppear(){
    //这里访问数据库中的商品列表
    let mygooddatabase=cloud.database({
      zoneName:"two",
      objectTypeInfo:MyGoodInfo
    })
    //这里查询数据库中的相关数据
    await mygooddatabase.collection(mygoods).query().get().then((res)=>{
      this.mymockdata=res
    })
  }
  build() {
    Column(){
      Search({placeholder:"请输入你需要搜索的内容"})
        .textFont({size:20})
        .fontColor(Color.Red)
        .onChange(async (value)=>{
          //这里把商品表的定义放在上面
          let mysearchdata=cloud.database({
            zoneName:"two",
            objectTypeInfo:MyGoodInfo
          })
          //这里可以做过滤
          if(value==""){
            //商品表全部显示
            await mysearchdata.collection(mygoods).query().get().then((res)=>{
              this.mymockdata=res
            })
          }else if (value=="我上架的商品"||value=="我上传的商品"||value=="我发布的商品"){
            //这里先找我的用户名
            let myname:string=AppStorage.get("username")+""
            await mysearchdata.collection(mygoods).query().equalTo("person",myname).get()
              .then((res)=>{
                this.mymockdata=res
              })
          }// 修改"便宜"的判断逻辑
          else if (value.indexOf("便宜") > -1) {
            await mysearchdata.collection(mygoods).query().get().then((res: mygoods[]) => {  // 指定res为mygoods[]类型
              this.mymockdata = res.filter(item => {
                const price = Number(item.total);  // 现在可以正确识别total属性了
                return price < 500;
              });
            });
          } else if (value.indexOf("贵") > -1){
            await mysearchdata.collection(mygoods).query().get().then((res: mygoods[]) => {  // 指定res为mygoods[]类型
              this.mymockdata = res.filter(item => {
                const price = Number(item.total);  // 现在可以正确识别total属性了
                return price > 500;
              });
          });
          }else{
            await mysearchdata.collection(mygoods).query()
              .contains("categoryname",value).or()
              .contains("name",value).or()
              .contains("company",value).or()
              .contains("total",value).or()
              .contains("person",value).or()
              .contains("myobject",value).get().then((res)=>{
                this.mymockdata=res
              })
          }
        })
      Row() {
        //左边是分类的List
        List({scroller:this.myleft_scroller}) {
          ForEach(this.mycategoryes, (item: string,index:number) => {
            ListItem() {
              Column() {
                Text(item)
                  .fontColor(Color.Yellow)
                  .fontSize(25)
                  .margin({ top: 20, left: 10 })
              }
            }
            .height(80)
            .width("100%")
            .backgroundColor(this.changebg==index?Color.Red:Color.Blue)
            .onClick(()=>{
              //改变背景色，颜色必须是一个变量
              this.changebg=index
              //再控制右侧List元素的滚动
              this.myright_scroller.scrollToIndex(this.changebg)
            })
          })
        }
        .height("100%")
        .width("35%")
        .backgroundColor(Color.Blue)

        //右边是具体商品的List，onScrollIndex就是滚动发生的事件
        List({scroller:this.myright_scroller}) {
          //第一重遍历作用是查看商品中有多少分类
          //第一重中的item是分类，有4个goodlist
          ForEach(this.mycategoryes, (item: string, myindex: number) => {
            //这里相让右边接索引动，这里使用ListItemGroup，把所有Listitem进行分组
            //这里使用ListItemGroup把二重循环包起来
            ListItemGroup() {
              //第二重遍历每个商品分类中有多少个商品
              ForEach(this.mymockdata, (good_item: mygoods, index: number) => {
                //对于这个ListItem，如果把其中Visible可显示属性设置为None不占位，Hidden占位
                ListItem() {
                  Row() {
                    //这里使用调试的index+myindex,这里是否循环40次
                    //Text(myindex+"  -  "+index)
                    //这里图片链接是app.media.pic，所以加上一个索引的值
                    //索引的换算方法外层索引*10+里面索引值
                    Image(good_item.link.startsWith("app.media")==true?
                    $r(good_item.link):good_item.link)
                      .width(120)
                    Flex({
                      direction: FlexDirection.Column,
                      justifyContent: FlexAlign.Center,
                      alignItems: ItemAlign.Center
                    }) {
                      Text(good_item.name)
                        .fontSize(13)
                        .margin({ bottom: 5 })
                      //如果价格是数值型，必须加双引号
                      Text(good_item.total + " 元")
                        .fontSize(20)
                        .margin({ bottom: 5 })
                        .fontColor(Color.Red)
                      Text(good_item.myobject)
                        .fontSize(13)
                        .margin({ bottom: 5 })
                      Text(good_item.person)
                        .fontSize(13)
                        .margin({bottom:5})
                        .fontColor(Color.Brown)
                    }
                    .margin({ left: 10 })
                  }
                  .height(100)
                  .margin({ left: 5 })
                  .border({
                    width: { bottom: 3 }, color: { bottom: Color.Brown },
                    style: { bottom: BorderStyle.Solid }})
                }
                .visibility(item==good_item.getCategoryname()?
                Visibility.Visible:Visibility.None)
                .onClick(()=>{
                  // good_item.link="app.media.pic"+((myindex*10)+index)
                  router.pushUrl({
                    "url":"pages/detail",
                    "params":{
                      "good":good_item
                    }
                  })
                })
              })
            }
          })
        }
        .onScrollIndex((start,end,center)=>{
          //console.info(event+"")
          //this.myleft_scroller.scrollToIndex(event)
          //start表示另外一个分类的商品到右侧List顶部时才发生变化
          this.myleft_scroller.scrollToIndex(start)
          //代码上除了调整左侧List索引变化以外，还要控制显示效果的开关变量changebg
          this.changebg=start
        })
      }
    }
    //两个List滚动框是横向排列

  }
}