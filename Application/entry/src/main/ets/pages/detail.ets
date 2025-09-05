import mydata from "../mock/mydata"
import {mygoods} from "../model/mygoods"
import MyPay from "../components/MyPay"
import MyHeader from "../components/MyHeader"
import { router } from "@kit.ArkUI"
import MyOrderInfo from "../raw_file/myorder.json"
import {myorder} from "../model/myorder"
import cloud from "@hw-agconnect/cloud"
import MyaddressInfo from "../raw_file/myaddress.json"
import {myaddress} from "../model/myaddress"
//加入收藏车的导包
import MyFavoriteInfo from "../raw_file/myfavorite.json"
import {myfavorite} from "../model/myfavorite"

@Entry
@Component
struct detail{
  //定义一个对话框的变量
  private mypaydialog:CustomDialogController=new CustomDialogController(
    {
      builder:MyPay({
        onClickAction:()=>{
          this.mypaydialog.close()
        }
      })
    }
  )
  //定义一个收藏车中商品数的变量
  @State myfavoritenum:number=0
  //增加一个加1和减1的变量
  @State mynum:number=1
  //这里先接收一个路由的参数
  @State myparams:Record<string,mygoods>=
  router.getParams() as Record<string,mygoods>
  //预置一个商品，原模拟数据中的mydata，goodlist中是列表
  @State mygood:mygoods=this.myparams["good"]
  //这里加入一个aboudtoappear的方法，记录收藏车处事的数据
  async aboutToAppear(){
    let myfavoritedatabase=cloud.database({
      zoneName:"three",
      objectTypeInfo:MyFavoriteInfo 
    })
    //获取购物车中当前用户数据
    let myname:string=AppStorage.get("username")+""
    //先获取用户名，再查数据
    await myfavoritedatabase.collection(myfavorite).query().
    equalTo("buyer",myname)
      .get().then((res)=>{
        this.myfavoritenum=res.length
      })
  }
  build() {
    Flex({
      direction:FlexDirection.Column,
      justifyContent:FlexAlign.Center,
      alignItems:ItemAlign.Center
    }) {
      //加入MyHeader的头
      MyHeader({
        mytitle:"详情页",
        myboolean:true
      })
      //图像是第一个商品的图片
      Image($r(this.mygood.link))
        .width("90%")
        .height(300)
        .borderRadius(30)
        .margin({left:0,bottom:20})
      //题目的显示
      Text(this.mygood.name)
        .fontSize(30)
        .margin({left:40,bottom:20})
      //发布的组织及星级显示
      Row(){
        Text(this.mygood.company)
          .fontSize(20)
          .margin({right:20})
        Text("⭐")
          .fontSize(20)
          .margin({right:20})
        Text("⭐")
          .fontSize(20)
          .margin({right:20})
        Text("⭐")
          .fontSize(20)
          .margin({right:20})
        Text("⭐")
          .fontSize(20)
          .margin({right:20})
      }
      .margin({bottom:20})
      Column(){
        //价格
        Text("￥"+this.mygood.total+"元")
          .fontSize(40)
          .fontColor(Color.Red)
          .margin({left:10,bottom:20,top:10})
        //物资
        Text(this.mygood.myobject)
          .fontSize(30)
          .fontColor(Color.Blue)
          .margin({left:10,bottom:10})
      }
      .width("90%")
      .borderRadius(30)
      .border({width:2,style:BorderStyle.Solid,color:Color.Brown})
      .margin({bottom:20})
      //加上一个加1或减1操作
      Row(){
        Button("+")
          .fontSize(20)
          .width(50)
          .margin({right:10})
          .onClick(()=>{
            this.mynum+=1
          })
        TextInput({text:this.mynum+""})
          .width(100)
        Button("-")
          .fontSize(20)
          .width(50)
          .margin({left:10})
          .onClick(()=>{
            this.mynum-=1
            this.mynum=this.mynum<1?1:this.mynum
          })
      }
      .margin({left:60,bottom:20})
      //这里显示按钮
      Row(){
        Button(){
          Text("直接购买")
            .fontColor(Color.White)
            .fontSize(25)
        }
        .width("35%")
        .height(50)
        .backgroundColor(Color.Red)
        .margin({right:20})
        .onClick(async ()=>{
          //定义一下需要远程华为云数据库
          let myorderbase=cloud.database({
            zoneName:"three",
            objectTypeInfo:MyOrderInfo
          })
          //这里查询地址表，获取地址去写订单表，这里定义一个地址表
          let myorderaddress=cloud.database({
            zoneName:"three",
            objectTypeInfo:MyaddressInfo
          })
          //这里先取出AppStorage里面存的用户名
          let myusername:string|undefined=AppStorage.get("username")
          console.info(myusername+"")
          console.info("0000000000000000000000000000000")
          //取到用户名后查询地址表中的地址和电话
          await myorderaddress.collection(myaddress).query().equalTo("name",myusername)
            .get().then(async (result)=>{
              console.info("66666666666666666666666666")
              console.info(JSON.stringify(result))
              if(result.length>0){
                //这里实例化一个订单类
                let mysimpleorder:myorder=new myorder()
                mysimpleorder.setId(Math.random()+"")
                //这里还需要用户名
                mysimpleorder.setName(myusername)
                //这里还有tel和地址
                mysimpleorder.setArea(result[0]["area"])
                mysimpleorder.setTel(result[0]["tel"])
                //除了这些之外，还有其他消息
                mysimpleorder.setPrice(this.mygood.total*this.mynum+"")
                mysimpleorder.setCount(this.mynum+"")
                mysimpleorder.setGood(this.mygood.name)
                mysimpleorder.setOtime(new Date()+"")
                mysimpleorder.setOwn(this.mygood.person)
                console.info("88888888888888888888888888")
                console.info(JSON.stringify(mysimpleorder))
                await myorderbase.collection(myorder).upsert([mysimpleorder]).then((res)=>{
                  console.info("77777777777777777777777777777777")
                  console.info(JSON.stringify(result))
                  if (res>0) {
                    this.mypaydialog.open()
                  }
                })
              }else{
                //这里在地址表中找不到这个用户
                //这里实例化一个订单类
                let mysimpleorder:myorder=new myorder()
                mysimpleorder.setId(Math.random()+"")
                //这里还需要用户名
                mysimpleorder.setName(myusername)
                //这里还有tel和地址
                mysimpleorder.setArea("校园南门");
                mysimpleorder.setTel("1***************");
                //除了这些之外，还有其他消息
                mysimpleorder.setPrice(this.mygood.total*this.mynum+"")
                mysimpleorder.setCount(this.mynum+"")
                mysimpleorder.setGood(this.mygood.name)
                mysimpleorder.setOtime(new Date()+"")
                mysimpleorder.setOwn(this.mygood.person)
                await myorderbase.collection(myorder).upsert(mysimpleorder).then((res)=>{
                  if (res>0) {
                    this.mypaydialog.open()
                  }
                })
              }

            })
        })
        Button(){
          Row(){
            Text("加入收藏")
              .fontColor(Color.White)
              .fontSize(25)
              .margin({right:10})
            Row(){
              Text(this.myfavoritenum+"")
                .fontSize(20)
                .width("100%")
                .textAlign(TextAlign.Center)
                .fontColor(Color.Black)
            }
            .width(40)
            .height(40)
            .backgroundColor(Color.White)
            .borderRadius(20)
          }
        }
        .width("55%")
        .height(50)
        .backgroundColor(Color.Blue)
        .onClick(async ()=>{
          this.myfavoritenum++
          //定义收藏车的数据库
          let myfavoritedata=cloud.database({
            zoneName:"three",
            objectTypeInfo:MyFavoriteInfo 
          })
          //定义收藏车后，进行插入数据，先实例化收藏车
          let mynewcar:myfavorite=new myfavorite()
          mynewcar.setId(Math.random()+"")
          //detail详情页接收了一个mygood的传参
          mynewcar.setName(this.mygood.name)
          //这里当前登录的用户就是购买者
          let myname:string=AppStorage.get("username")+""
          mynewcar.setBuyer(myname)
          mynewcar.setTotal(this.mygood.total+"")
          mynewcar.setMyobject(this.mygood.myobject)
          mynewcar.setPerson(this.mygood.person)
          mynewcar.setOtime(new Date()+"")
          mynewcar.setLink(this.mygood.link)
          console.info("aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa")
          console.info(JSON.stringify(mynewcar))
          console.info(JSON.stringify(this.mygood))
          console.info(this.mygood.categoryname)
          /*console.info(this.mygood.getCategoryname()+"--------------------------")
          console.info("------------------------------------------------")*/
          //在这里增加两个字段
          if (this.mygood.categoryname=="爱心捐助"){
            mynewcar.setCategory("1")
          }else if (this.mygood.categoryname=="店铺辣评"){
            mynewcar.setCategory("3")
          }else {
            mynewcar.setCategory("2")
          }
          //再增加mysum
          mynewcar.setMysum("1")
          console.info("ddddddddddddddddddddddddddddddddddddd")
          console.info(JSON.stringify(mynewcar))
          //获取相关数据，然后写入数据库
          await  myfavoritedata.collection(myfavorite).
          upsert([mynewcar]).then((res)=>{
            console.info("ssssssssssssssssssssssssssssssssssss")
            console.info(res+"")
            if(res>0){
              AlertDialog.show(({
                title:"购物车消息",
                message:"加入购物车成功",
                primaryButton:{
                  value:"确定",
                  action:()=>{}
                }
              }))
            }
          })
        })
      }
    }
    .width("100%")
  }
}