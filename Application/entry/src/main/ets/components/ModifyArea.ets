import MyAddrssInfo from "../raw_file/myaddress.json"
import {myaddress} from "../model/myaddress"
import cloud from "@hw-agconnect/cloud"
import { myorder } from "../model/myorder"

@CustomDialog
@Component
export default struct ModifyArea{

  private mycontroller:CustomDialogController
  //初始化两个变量，地址和电话
  @State myarea:string=""
  @State mytel:string=""
  //这里定义一个关闭的方法
  onClickAction=()=>{}
  //这里直接获取数据库中的地址和电话
  async aboutToAppear(){
    //在初始化函数中取出地址和电话
    let myaddsearch=cloud.database({
      zoneName:"three",
      objectTypeInfo:MyAddrssInfo
    })
    //查询数据库中对应用户名的信息
    let username:string|undefined=AppStorage.get("username")
    //取出用户名后，查询数据库
    await myaddsearch.collection(myaddress).query().equalTo("name",username)
      .get().then((res)=>{
        if(res.length>0){
          this.myarea=res[0]["area"]
          this.mytel=res[0]["tel"]
        }else{
          this.myarea="校园南门"
          this.mytel="1**********"
        }
      })
  }
  build() {
    Flex({
      direction:FlexDirection.Column,
      alignItems:ItemAlign.Center,
      justifyContent:FlexAlign.Center
    }){
      Text("请输入修改的地址")
        .fontSize(20)
        .margin({top:20,bottom:20})
      TextInput({text:this.myarea})
        .fontSize(20)
        .width("80%")
        .onChange((value)=>{
          this.myarea=value
        })
      Text("请输入修改的电话")
        .fontSize(20)
        .margin({top:20,bottom:20})
      TextInput({text:this.mytel})
        .fontSize(20)
        .width("80%")
        .margin({bottom:20})
        .onChange((value)=>{
          this.mytel=value
        })
      Button("提交修改")
        .width("80%")
        .height(30)
        .fontSize(20)
        .backgroundColor(Color.Red)
        .onClick(async ()=>{
          //当button点击后写数据库
          let myclickdata=cloud.database({
            zoneName:"three",
            objectTypeInfo:MyAddrssInfo
          })
          //这里取出用户名，修改数据库
          let myname:string|undefined=AppStorage.get("username")
          //这里先实例化一个修改后数据地址
          let myaddobject:myaddress=new myaddress()
          myaddobject.setName(myname)
          myaddobject.setArea(this.myarea)
          myaddobject.setTel(this.mytel)
          //开始更新地址表的数据
          await myclickdata.collection(myaddress).upsert(myaddobject).then((res)=>{
            if (res>0) {
              //如果res的结果大于0，则成功关闭对话框
              this.onClickAction();
            }
          })
        })
    }
    .height(400)
  }
}