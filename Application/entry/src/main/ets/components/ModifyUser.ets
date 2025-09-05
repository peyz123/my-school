import {myuser} from "../model/myuser"
import MyUserInfo from "../raw_file/myuser.json"
import { InputMethodListDialog } from "@ohos.inputMethodList";
import cloud from "@hw-agconnect/cloud";
import mydata from "../mock/mydata";
import { async } from "@hw-agconnect/cloud/src/main/ets/storage/upload/task";

//这里为了方便Select后面集合的调用，这里写一个接口
//定义接口interface
interface MySelect{
  value:string
}
@CustomDialog
//@Entry
@Component
export default struct ModifyUser{
  private mycustomcontroller:CustomDialogController
  //模拟一个数据
  @Prop mysimpleuser:myuser
  onClickAction=()=>{}
  //这里需要定义每一个接收数据的变量
  //最后还需要构建id，这里把分类的索引取到，增加分类索引的变量
  @State myusername:string=this.mysimpleuser.getUsername();
  @State username:string=this.mysimpleuser.getUsername()
  @State password:string=this.mysimpleuser.getPassword()
  @State identify:string=this.mysimpleuser.getIdentify()
    build() {
      //如果没有Scroll，打开手机键盘，看不见输入框，输入键盘会盖住输入框
      //有键盘输入，界面滑动到输入框的地方
    Scroll(){
      Flex({
        direction:FlexDirection.Column,
        justifyContent:FlexAlign.Center,
        alignItems:ItemAlign.Center
      }){
        //这里分类是用户来选择的
        Select([{value:"普通用户"},{value:"管理员"}])
          .width("60%")
          .height(30)
          .value(this.identify=="1"?"管理员":"普通用户")
          .onSelect((index,value)=>{
            this.identify=index+""
          })
        TextInput({text:this.mysimpleuser.getUsername(),
        placeholder:"用户名"})
          .margin({top:10})
          .onChange((value)=>{
            this.username=value
          })
        TextInput({text:this.mysimpleuser.getPassword(),
        placeholder:"密码"})
          .margin({top:10})
          .onChange((value)=>{
            this.password=value
          })

        Button("提交修改")
          .width("80%")
          .height(30)
          .fontSize(20)
          .margin({top:10})
          .onClick(async ()=>{
            //首先把用户修改的内容获取
            let mydatauser:myuser=new myuser()
            mydatauser.setUsername(this.username)
            mydatauser.setPassword(this.password)
            mydatauser.setIdentify(this.identify)
            //连接数据库，进行数据库操作
            let myuserdata=cloud.database({
              zoneName:"one",
              objectTypeInfo:MyUserInfo
            })
            if(this.myusername==this.username) {
              await myuserdata.collection(myuser).upsert(mydatauser).then((res) => {
                if (res > 0) {
                  this.onClickAction()
                }
              })
            }else{
              //这个分支表示用户名已修改，这里先查询修改的用户名在数据库中是否存在
              await myuserdata.collection(myuser).query()
                .equalTo("username",this.username).get().then(async(result)=>{
                  //如果查询结果中length>0，表示用户名已存在
                  if(result.length>0){
                    AlertDialog.show({
                      title:"修改错误",
                      message:"修改的用户名不合法，已重复，请更换用户名",
                      primaryButton:{
                        value:"确定",
                        action:()=>{}
                      }
                    })
                  }else{
                    await myuserdata.collection(myuser).delete(this.mysimpleuser).then(async ()=>{
                      await myuserdata.collection(myuser).upsert(mydatauser).then((res) => {
                        if (res > 0) {
                          this.onClickAction()
                        }
                      })
                    })
                  }
                })
            }
          })
      }
    }
  }
}