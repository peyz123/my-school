import cloud from "@hw-agconnect/cloud"
import { router } from "@kit.ArkUI"
import mydata from "../mock/mydata"
//数据库中需要导入数据定义
import {myuser}  from "../model/myuser"
import MyUserInfo from "../raw_file/myuser.json"
import text from "@ohos.graphics.text"

@Entry
@Component
struct login {
  //这里定义一个用户名和密码的变量，@State定义页面中的全局变量
  //这里ArkTs语言，这里字符串是string，大写是不报错，没有效果，字符串是小写string
  @State username:string=""
  //再定义一个密码的变量
  @State password:string=""
  //定义用户身份变量:0--普通用户 1--管理员
  @State identify:number=0
  build() {
    //竖向排列的元素Column
    Column(){
      Image($r("app.media.toubu"))
        .width(230)
        .height(250)
        .borderRadius(200)
        .margin({top:20})
      //这里添加横向的两个元素，一个是用户名文本，一个是用户名输入框
      //为了改居中问题（垂直居中和水平居中）把Row改成弹性盒子
      Flex({
        direction:FlexDirection.Row,
        justifyContent:FlexAlign.Center,
        alignItems:ItemAlign.Center
      }){
        //在鸿蒙 Text使用中可以接特殊字符的图标
        Text("👦")
          .fontSize(60)
        TextInput({placeholder:"请在这里输入用户名"})
          .placeholderFont({size:23})
          .fontSize(30)
          .onChange((value)=>{
            //之前定义全局变量的username接收变化的参数
            this.username=value
          }) //来接收当用户名输入框中内容发生变化时，可以进行获取当前输入框的值
      }
      .margin({bottom:0,top:50})
      .width("80%")
      //这里再添加一个密码框
      Flex({
        direction:FlexDirection.Row,
        justifyContent:FlexAlign.Center,
        alignItems:ItemAlign.Center
      }){
        Text("🔑")
          .fontSize(60)
        TextInput({placeholder:"请在这里输入密码"})
          .placeholderFont({size:23})
          .fontSize(30)
          .type(InputType.Password)
          .onChange((value)=>{
            this.password=value
          })
      }
      .margin({bottom:0,top:30})
      .width("80%")
      //登录页中加一个选择项
      Select([{value:"普通用户"},{value:"管理员"}])
        .height(40)
        .selected(0)
        .value("普通用户")
        .margin({bottom:20})
        .onSelect((index)=>{
          this.identify=index
        }).margin({bottom:30,top:30})
        .width("80%")
      //最后添加登录按钮
      Button("登录")
        .width("80%")
        .height(40)
        .onClick(async()=>{
          //database的参数一个参数是json数据，一个参数是zoneName区域名字
          let mydata = cloud.database({
            objectTypeInfo:MyUserInfo,
            zoneName: "one"
          })
          //调用mydata，非关系型数据库表collection，取出数据的防火阀，通过提示得到格式
          //保证在足够的时间取得数据，开一个异步await
          await mydata.collection(myuser).query().equalTo("username",this.username)
            .and().equalTo("password",this.password).get().then((res)=>{
            console.info("11111111111111111111111111111111111111111")
            console.info(JSON.stringify(res))
              //可能输入的用户不存在，不存在res是一个[]，存在数据res.length>0
              if (res.length>0) {
                //数据取出后，对比身份选择的正确性，json数据的获取使用JSON.parse转成json‘数据
                //这里接收结果没有专门定义类，使用一切皆对象逻辑，定义成object
                let simple:myuser=res[0]
                console.info("22222222222222222222222222222222222")
                console.info(this.identify+"")
                console.info(simple.identify)
                //输出比较值
                console.info((this.identify==simple.identify)+"")
                console.info(((this.identify+"")==simple.identify)+"")
                //如果用户选择身份与数据库中的身份一致，说明用户选对了
                if (this.identify == simple.identify) {
                  //选择对后根据身份跳转
                  if(this.identify==1){
                  router.pushUrl({
                    "url": "pages/myusermanger"
                  })
                } else {
                    //这里记录登陆成功的用户名
                    AppStorage.setOrCreate("username",this.username)
                    //普通用户的页面
                  router.pushUrl({
                    "url": "pages/Index"
                  })
                }
              }else {
                  AlertDialog.show({
                    title: "登录错误",
                    message: "用户名密码正确，但是用户选择的身份与实际的身份不符，请修改登录身份",
                    primaryButton: {
                      value: "确认",
                      action: () => {

                      }
                    }
                  })
                }
              }else{
                AlertDialog.show({
                  title: "登录错误",
                  message: "用户名或者是密码错误，没有当前用户，请核对检查",
                  primaryButton: {
                    value: "确认",
                    action: () => {
                    }
                  }
                })
              }
          })


          // if(this.username=="admin"&&this.password=="123456"){
          //   //这里使用的是路由技术进行页面跳转，router
          //   router.pushUrl({
          //     "url":"pages/Index"
          //   })
          //}
        })
      Text("没有账号，去注册")
        .fontSize(18)
        .fontColor(Color.Red)
        .margin({top:10})
        .onClick(()=>{
          router.pushUrl({
          "url":"pages/register"
          })
        })
    }
    .width("100%")
    .height("100%")
    .backgroundImage($r("app.media.bk"))
    .backgroundImageSize(ImageSize.FILL)
  }
}