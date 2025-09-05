import MyUserInfo from "../raw_file/myuser.json"
import {myuser} from "../model/myuser"
import cloud from "@hw-agconnect/cloud"

@CustomDialog
@Component
export default struct Modifypassword{
  private mycontroller:CustomDialogController
  //这里记录修改的密码
  @State mypwd:string=""
  //这里可以做二次验证
  @State myrepwd:string=""
  //初始化一个关闭对话框的方法
  onClickAction=()=>{}
  build() {
    Flex({
      direction:FlexDirection.Column,
      justifyContent:FlexAlign.Center,
      alignItems:ItemAlign.Center
    }){
      Text("请输入修改后的密码")
        .fontSize(20)
        .margin({top:20,bottom:20})
      TextInput({placeholder:"输入修改密码"})
        .width("80%")
        .fontSize(20)
        .type(InputType.Password)
        .onChange((value)=>{
          this.mypwd=value
        })
        //这里还可以确认密码
      Text("请再次输入一次确认密码")
        .fontSize(20)
        .margin({top:20,bottom:20})
      TextInput({placeholder:"再次输入一次密码"})
        .width("80%")
        .fontSize(20)
        .type(InputType.Password)
        .onChange((value)=>{
          this.myrepwd=value
        })
      //后面跟上一个修改操作的提交
      Button("提交修改")
        .width("80%")
        .height(30)
        .margin({top:20,bottom:20})
        .onClick(async ()=>{
          if (this.mypwd==this.myrepwd) {
            //定义数据库
            let myuserdata = cloud.database({
              zoneName: "one",
              objectTypeInfo: MyUserInfo
            })
            //这里继续取用户名，根据用户名进行修改
            let myname: string | undefined = AppStorage.get("username")
            //这里实例化一个用户
            let me: myuser = new myuser();
            me.setUsername(myname)
            me.setPassword(this.mypwd)
            me.setIdentify("0")
            //下面进行数据库更改
            await myuserdata.collection(myuser).upsert(me).then((res) => {
              if (res > 0) {
                this.onClickAction()
              }
            })
          }else{
            AlertDialog.show({
              title:"密码验证",
              message:"两次输入密码不一致，请重新输入",
              primaryButton:{
                value:"确定",
                action:()=>{}
              }
            })
          }
        })
    }
    .height(300)
  }
}