import SearchOrder from "./SearchOrder"
import MyAddressInfo from "../raw_file/myaddress.json"
import {myaddress} from "../model/myaddress"
import cloud from "@hw-agconnect/cloud"
import ModifyArea from "./ModifyArea"
import { router } from "@kit.ArkUI"
import Modifypassword from "./ModifyPassword"
import { UploadTaskImpl } from "@hw-agconnect/cloud/src/main/ets/storage/upload/task"
import UploadGoods from "./UploadGoods"

@Entry
@Component
export  default struct Mine{
  //为了方便，循环出具体的功能变量
  @State myfunctions:Array<string>=[
    "修改密码",
    "修改地址",
    "上传商品",
    "订单查询"
  ]
  //这里先设置一个地址和电话的变量
  @State tel_address: string = "";
  //这里再定义一个上传商品的对话框
  private mygooddialog:CustomDialogController=new CustomDialogController({
    builder:UploadGoods({
      onClickAction:()=>{
        this.mygooddialog.close()
      }
    })
  })
  //这里还需要定义一个修改密码的对话框
  private mypassworddialog:CustomDialogController=new CustomDialogController({
    builder:Modifypassword({
      onClickAction:()=>{}
    })
  })
  //这里定义一个修改地址的对话框
  private myareadialog:CustomDialogController=new CustomDialogController({
    builder:ModifyArea({
      onClickAction: async ()=>{
        this.myareadialog.close();
        //关闭修改对话后，因为地址和电话修改，页面的组件也需要更新
        let myareadata=cloud.database({
          zoneName:"three",
          objectTypeInfo:MyAddressInfo
        })
        //添加后获取用户名
        let myname:string|undefined=AppStorage.get("username")
        //获取用户名后进行获取地址数据表中的数据
        await myareadata.collection(myaddress).query()
          .equalTo("name",myname).get().then((res)=>{
            if (res.length>0) {
              this.tel_address="地址:"+res[0]["area"]+",电话:"+res[0]["tel"]
            }
          })
      }
    })
  })
  //这里定义一个对话框
  private myorderdialog:CustomDialogController=new CustomDialogController({
    builder:SearchOrder({
      onClickAction:()=>{
        this.myorderdialog.close()
      }
    })
  })

  async aboutToAppear(){
    let myteldata=cloud.database({
      zoneName:"three",
      objectTypeInfo:MyAddressInfo
    })
    //获取地址数据库当前用户地址
    let myname:string|undefined=AppStorage.get("username")
    //根据提供的username进行地址表查询
    await myteldata.collection(myaddress).query().equalTo("name",myname).get()
      .then((res)=>{
        if (res.length>0) {
          this.tel_address="地址:"+res[0]["area"]+",电话:"+res[0]["tel"]
        }else{
          this.tel_address="地址:校园南门,电话:1**********"
        }
      })
  }
  build() {
    Column() {
      //显示当前登录的用户
      Flex({
        direction:FlexDirection.Column,
        justifyContent:FlexAlign.Center,
        alignItems:ItemAlign.Center
      })
      Column(){
        Image($r("app.media.header"))
          .width(150)
          .height(150)
          .borderRadius(75)
        Text(AppStorage.get("username")==undefined?"异常用户":AppStorage.get("username"))
          .fontColor(Color.White)
          .fontSize(20)
          .margin({top:20,bottom:20})
        Text(this.tel_address)
          .fontColor(Color.White)
        Button("退出登录")
          .width("40%")
          .height(30)
          .backgroundColor(Color.Red)
          .margin({top:15})
          .onClick(()=>{
            //这里退出先清空用户名
            AppStorage.delete("username")
            router.replaceUrl({
              "url":"pages/login"
            })
          })
      }
      .width("100%")
      .height(280)
      .backgroundColor('#978f84')
      //这里上传身份证
      Flex({
        direction:FlexDirection.Column,
        justifyContent:FlexAlign.Center,
        alignItems:ItemAlign.Center
      }){
        Text("当前没有上传身份证")
          .fontSize(15)
          .margin({bottom:20})
        Text("请上传身份证进行身份确认")
      }
      .width("100%")
      .height(200)
      .border({color:Color.Gray,width:2,
      style:BorderStyle.Solid})
      //这里就是“我的”页面的具体功能,wrap横向排版，超出换行
      Flex({
        direction:FlexDirection.Row,
        wrap:FlexWrap.Wrap
      }){
        ForEach(this.myfunctions,(item:string)=>{
          Row(){
            Text(item)
              .fontSize(25)
              .textAlign(TextAlign.Center)
              .width("100%")
          }
          .width("50%")
          .height(91)
          .backgroundColor('#bd9383')
          .border({width:2,color:Color.Brown,
          style:BorderStyle.Solid})
          .onClick(()=>{
            if(item=="订单查询"){
              console.info("ggggggggggggggggggggggg")
              this.myorderdialog.open()
            }else if (item=="修改地址"){
              //这里需要用户输入地址和电话，这里需要一个自定义对话框去输入信息
              this.myareadialog.open()
            }else if (item=="修改密码"){
              //这里也需要一个对话框来修改密码
              this.mypassworddialog.open()
            }else  if(item=="上传商品"){
              this.mygooddialog.open()

            }
          })
        })
      }
    }
  }
}