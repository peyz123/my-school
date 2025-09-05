//右侧导航需要模拟的json数据
import Mypay from "../components/MyPay"
import MyHeader from "../components/MyHeader"
//加入收藏车的导包
import {myfavorite} from "../model/myfavorite"
import MyFavoriteInfo from "../raw_file/myfavorite.json"
import MyOrderInfo from "../raw_file/myorder.json"
import {myorder} from "../model/myorder"
import { router } from "@kit.ArkUI"
import { AddReduceOption } from "../components/AddReduceOption"
import cloud from "@hw-agconnect/cloud"

@Entry
@Component
export default struct MyCar{
  //这里接受路由过来的数据,路由过来的数据都是Record
  @State mycardatas:Record<string,Array<myfavorite>>=
    router.getParams() as Record<string,Array<myfavorite>>
  //导入路由过来的变量后，接收mycardatas
  @State mymockdata:Array<myfavorite>=this.mycardatas["mycardatas"]
  //这里把控制文本框内显示的数据设置成全局
  @State mysimplenum:number=1
  //定义一个对话框的变量
  private mypaydialog:CustomDialogController=new CustomDialogController(
    {
      builder:Mypay({
        onClickAction:()=>{
          this.mypaydialog.close()
        }
      })
    }
  )
  //购物车的数据
  //@State mymockdata:Array<MyNewCart>=mydata
  //定义一个变量，起到一个加减的操作
  //注意初值不清楚有几个商品
  //@State mysum:Array<object>=this.mycardatas["mynewsum"]
  //定义数组中存储商品，当你点击前面的选择框时，计算当前的商品就可以
  @State myselected:Array<myfavorite>=[]
  //最终需要定义显示结算值的变量
  @State sum_analyse:number=0
  //调用鸿蒙页面生命周期中，在build方法之前执行的方法
 /* aboutToAppear(){
    *//*let mysize=mydata.length
    for(let i=0;i<mysize;i++){
      //除了商品数量添加数组外
      this.mysum.push(1)
    }*//*
  }*/
  build() {
    //两个List滚动框是横向排列
    Column() {
      //把MyHeader加上
      MyHeader({
        mytitle:"收藏车",
        myboolean:true,
      })
      //右边是具体商品的List，onScrollIndex就是滚动发生的事件
      List() {
        //第一重遍历作用是查看商品中有多少分类
        //第一重中的item是分类，有4个goodlist
        ForEach(this.mymockdata, (good_item: myfavorite,index:number) => {
              ListItem() {
                AddReduceOption({
                  mygood_item: good_item,
                  mysum_analyse: $sum_analyse,
                  mychoice:$myselected
                })
            }
            .width("100%")
        })
      }
      .width("100%")
      .height(600)
      //在List下面的统计购物车内数值的布局
      Row() {
        Row() {
          Text("合计："+this.sum_analyse+"元")
            .fontSize(30)
            .fontColor(Color.White)
            .width("70%")
          Button("结算")
            .fontSize(20)
            .width("30%")
            .height(50)
            .backgroundColor(Color.Red)
            .onClick(async () => {
              //对购物处进行删除
              let mycartdata=cloud.database({
                zoneName:"three",
                objectTypeInfo:MyFavoriteInfo
              })
              //这里直接删除收藏车数据即可
              //这里的数据还需要产生订单
              let myorderdata=cloud.database({
                zoneName:"three",
                objectTypeInfo:MyOrderInfo
              })
              let mysimpleorder:myorder=new myorder()
              mysimpleorder.setId(Math.random()+"")
              mysimpleorder.setName(AppStorage.get("username")+"")
              let goodname_list=""
              let own_list=""
              for(let mysimplefavorite of this.myselected){
                goodname_list+=mysimplefavorite.name
                own_list+=mysimplefavorite.person
              }
              mysimpleorder.setArea("校园南门")
              mysimpleorder.setTel("133222232323")
              mysimpleorder.setGood(goodname_list)
              mysimpleorder.setOwn(own_list)
              mysimpleorder.setPrice(this.sum_analyse+"")
              mysimpleorder.setCount("100")
              await myorderdata.collection(myorder).upsert(mysimpleorder)
                .then((myres)=>{
                  if (myres>0) {
                    mycartdata.collection(myfavorite).delete(this.myselected)
                      .then((res)=>{
                        if(res>0){
                          this.mypaydialog.open()
                          //当前收藏车页面也要显示删除后的数据
                          mycartdata.collection(myfavorite).query().get()
                            .then((result)=>{
                              this.mymockdata=result
                            })
                        }
                      })
                  }
                })
            })
        }
        .width("100%")
        .height(50)
        .backgroundColor(Color.Brown)
      }
      .width("100%")
    }
  }
}