import cloud from "@hw-agconnect/cloud"
import { async } from "@hw-agconnect/cloud/src/main/ets/storage/upload/task"
import { router } from "@kit.ArkUI"
import mydata from "../mock/mydata"
//数据库中需要导入数据定义
import {myuser}  from "../model/myuser"
import MyUserInfo from "../raw_file/myuser.json"
@Entry
@Component
struct register {
  //这里定义一个用户名和密码的变量，@State定义页面中的全局变量
  //这里ArkTs语言，这里字符串是string，大写是不报错，没有效果，字符串是小写string
  @State username:string=""
  //再定义一个密码的变量
  @State password:string=""
  //定义用户身份变量:0--普通用户 1--管理员
  @State identify:number=0
  build() {
    //竖向排列的元素Column
    Column() {
      Image($r("app.media.toubu"))
        .width(300)
        .height(300)
        .borderRadius(200)
        .margin({ top: 20 })
      //这里添加横向的两个元素，一个是用户名文本，一个是用户名输入框
      //为了改居中问题（垂直居中和水平居中）把Row改成弹性盒子
      Flex({
        direction: FlexDirection.Row,
        justifyContent: FlexAlign.Center,
        alignItems: ItemAlign.Center
      }) {
        //在鸿蒙 Text使用中可以接特殊字符的图标
        Text("👦")
          .fontSize(60)
        TextInput({ placeholder: "请在这里输入用户名" })
          .placeholderFont({ size: 23 })
          .fontSize(30)
          .onChange((value) => {
            //之前定义全局变量的username接收变化的参数
            this.username = value
          }) //来接收当用户名输入框中内容发生变化时，可以进行获取当前输入框的值
      }
      .margin({ bottom: 30, top: 30 })
      .width("80%")

      //这里再添加一个密码框
      Flex({
        direction: FlexDirection.Row,
        justifyContent: FlexAlign.Center,
        alignItems: ItemAlign.Center
      }) {
        Text("🔑")
          .fontSize(60)
        TextInput({ placeholder: "请在这里输入密码" })
          .placeholderFont({ size: 23 })
          .fontSize(30)
          .type(InputType.Password)
          .onChange((value) => {
            this.password = value
          })
      }
      .margin({ bottom: 30, top: 30 })
      .width("80%")

      //登录页中加一个选择项
      Select([{ value: "普通用户" }])
        .width("60%")
        .height(40)
        .selected(0)
        .value("普通用户")
        .margin({ bottom: 20 })
        .onSelect((index) => {
          this.identify = index
        })
      //最后添加登录按钮
      Button("注册")
        .width("60%")
        .height(40)
        .onClick(async () => {
          //database的参数一个参数是json数据，一个参数是zoneName区域名字
          let mydata = cloud.database({
            objectTypeInfo: MyUserInfo,
            zoneName: "one"
          })
          //调用mydata，非关系型数据库表collection，取出数据的防火阀，通过提示得到格式
          //保证在足够的时间取得数据，开一个异步await,写数据库还是需要await
          //写数据，所有字段全部都需要写
          if (this.username != "" && this.password != "") {
            //由于upsert覆盖，在进行用户注册前先查询
            await mydata.collection(myuser).query().
            equalTo("username", this.username).get().then(async (result) => {
                if (result.length == 0) {
                  await mydata.collection(myuser).upsert([{
                    "username": this.username,
                    "password": this.password,
                    "identify": this.identify + ""
                  }]).then((res) => {
                    console.info("3333333333333333333333333333333333")
                    console.info(JSON.stringify(res))
                    if (res > 0) {
                      router.pushUrl({
                        "url": "pages/login"
                      })
                  } else {
                  AlertDialog.show({
                    title: "注册错误",
                    message: "服务器错误，请重新注册尝试",
                    primaryButton: {
                      value: "确认",
                      action: () => {
                      }
                    }
                  })
                }
              })
          } else {
            AlertDialog.show({
              title: "注册错误",
              message: "用户名重复，请修改用户名，重新注册",
              primaryButton: {
                value: "确认",
                action: () => {
                }
              }
            })
          }
        })
    } else {
      AlertDialog.show({
        title: "注册错误",
        message: "请检查用户名和密码设置，任何一项不能为空",
        primaryButton: {
          value: "确认",
          action: () => {
          }
        }
      })
    }
  })
}
    .width("100%")
    .height("100%")
    .backgroundImage($r("app.media.bk"))
    .backgroundImageSize(ImageSize.FILL)
  }
}