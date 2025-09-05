import MyOrderInfo from "../raw_file/myorder.json"
import {myorder} from "../model/myorder"
import cloud from "@hw-agconnect/cloud"
import MyGoodsInfo from "../raw_file/mygoods.json"
import MyGoods from "../model/MyGood"
import { mygoods } from "../model/mygoods"

//@Entry
@CustomDialog
@Component
export default struct SearchOrder{
  private mycontroller:CustomDialogController
  //订单中,这里查询订单的信息，查询的结果在变量中进行布局
  @State allorders:Array<myorder>=[]
  //通过全局变量控制单选钮的点击值，通过值来判断按钮的名称
  @State myflag:number=0
  //这里加入一个关闭对话框的事件
  onClickAction=()=>{}
  async aboutToAppear(){
    console.info("hhhhhhhhhhhhhhhhhhhhhhhhhhhhhhh")
    let myorderdata=cloud.database({
      zoneName:"three",
      objectTypeInfo:MyOrderInfo
    })
    //查询时先获取一个用户名
    let myname:string|undefined=AppStorage.get("username")
    //查询一下订单
    await myorderdata.collection(myorder).query().equalTo("name",myname).get().then((res)=>{
      console.info("55555555555555555555555555555")
      console.info(JSON.stringify(res))
      this.allorders=res
    })
  }
  build() {
    Column() {
      Text("该用户还没有订单，查询数据为空")
        .fontSize(25)
        .fontColor(Color.Red)
        .margin({top:20,bottom:20})
        .visibility(this.allorders.length==0?Visibility.Visible:Visibility.None)
      //这里加入一个单选钮，单选钮决定商品查看的是你自己买的还是你卖的
      //这里使用买家和卖家
      Row(){
        Radio({group:"mygroup",value:"0"})
          .margin({right:20})
          .onChange(async (value)=>{
            if(value){
              //如果这个按钮是true,myflag表示为一个卖家
              this.myflag=0
            }
            //作为买家，查你买到的商品就可以
            let mybuy=cloud.database({
              zoneName:"three",
              objectTypeInfo:MyOrderInfo
            })
            //作为买家，查询你用户名买的商品
            let myname:string=AppStorage.get("username")+""
            await mybuy.collection(myorder).query().
            equalTo("name",myname).get().then((res)=>{
              this.allorders=res
            })
          })
        Text("买家")
          .fontSize(20)
          .margin({right:20})
        Radio({group:"mygroup",value:"1"})
          .margin({right:20})
          .onChange(async (value)=>{
            if(value){
              this.myflag=1
            }
            let mysell=cloud.database({
              zoneName:"three",
              objectTypeInfo:MyOrderInfo
            })
            //同样还是需要取出用户名
            let myname:string=AppStorage.get("username")+""
            //查询数据库，取出作为卖家的商品
            await mysell.collection(myorder).query().equalTo("own",myname)
              .get().then((res)=>{
                this.allorders=res
              })
          })
        Text("卖家")
          .fontSize(20)
          .margin({right:20})
      }
      List() {
        ForEach(this.allorders, (item: myorder) => {
          ListItem() {
            Column() {
              Text("购买用户:" + item.getName())
                .fontSize(20)
                .margin({ bottom: 10 })
              Text("购买商品:" + item.getGood())
                .fontSize(20)
                .margin({ bottom: 10 })
              Text("购买时间:" + item.getOtime())
                .fontSize(20)
                .margin({ bottom: 10 })
              Text("购买数量:" + item.getCount())
                .fontSize(20)
                .margin({ bottom: 10 })
              Text("购买价格:" + item.getPrice())
                .fontSize(20)
                .margin({ bottom: 10 })
              Button(this.myflag==0?"退单":"下架")
                .width("60%")
                .height(30)
                .onClick(async () => {
                  if(this.myflag==0){
                    let mydeletedata = cloud.database({
                      zoneName: "three",
                      objectTypeInfo: MyOrderInfo
                    })
                    //退单就是把这个订单删除
                    await mydeletedata.collection(myorder).delete(item).then(async (res) => {
                      let myorderdata = cloud.database({
                        zoneName: "three",
                        objectTypeInfo: MyOrderInfo
                      })
                      let myname: string | undefined = AppStorage.get("username")
                      //查询一下订单
                      await myorderdata.collection(myorder)
                        .query()
                        .equalTo("name", myname)
                        .get()
                        .then((res) => {
                          console.info("5555555555555555555555555555555555")
                          console.info(JSON.stringify(res))
                          this.allorders = res
                        })
                    })
                  }else{
                   //这里进行商品下架，需要找商品表，但是需要从订单中找到商品
                   //首先定义一个商品表
                   let mypulldown=cloud.database({
                     zoneName:"two",
                     objectTypeInfo:MyGoodsInfo
                   })
                    //这里下架后显示订单表信息
                    //首先需要从订单中找到商品，只通过商品表找到商品，还需要找用户
                    let myname:string=AppStorage.get("username")+""
                    //现在这里查商品,在订单表中一定有这个数据，这里就是从订单表查询卖家
                    await mypulldown.collection(mygoods).query()
                      .equalTo("name",item.getGood()).and()
                      .equalTo("person",myname).get().then(async (res)=>{
                        console.info("nnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnn")
                        console.info(JSON.stringify(res))
                        if(res.length>0){
                          await mypulldown.collection(mygoods).delete(res)
                            .then((result)=>{
                              console.info(result+"")
                              console.info("44444444444444444444444444444444444444444444")
                              //弹出一个对话框
                              AlertDialog.show({
                                title:"下架成功",
                                message:"该商品已从商品表中下架",
                                primaryButton:{
                                  value:"确定",
                                    action:()=>{}
                                }
                              })
                            })
                        }
                    })
                  }
                })
            }
            .border({
              width: { bottom: 2 }, color: { bottom: Color.Brown },
              style: { bottom: BorderStyle.Solid }
            })
            .margin({top:10,bottom:10})

            //.height(400)
          }
        })
      }
      .height(this.allorders.length==0?0:600)
      Button("关闭")
        .fontSize(30)
        .height(30)
        .width("60%")
        .backgroundColor(Color.Red)
        .onClick(()=>{
          this.onClickAction()
        })
    }

  }
}