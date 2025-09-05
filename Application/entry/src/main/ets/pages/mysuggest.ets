import { http } from "@kit.NetworkKit"
import { JSON, util } from "@kit.ArkTS"
import MyHeader from "../components/MyHeader"

interface MyInterface{
  content:string
}
@Entry
@Component
export default struct MySuggest{
  //这里的回答的显示和隐藏是由变量控制的，
  //这里myshow布尔型变量为true时不显示
  @State myshow:boolean=true
  //还需要一个提问的问题
  @State question:string=""
  //得到的答案作为全局变量处理
  @State mycontent:string=""
  //方案
  @State myresult:string=""
  build() {
    Column(){
      MyHeader({
        mytitle:"小众旅游推荐",
        myboolean:true
      })
      //上面是用户和机器人回答的问题区
      Column(){
        //放在右边的就是自己对大模型提出的问题
        Column(){
          Text("你询问的问题是:")
            .fontSize(20)
            .margin({top:20,right:20})
          Text(this.question)
            .fontSize(20)
            .margin({top:10,bottom:10})
        }
        .backgroundColor(Color.Orange)
        .width("100%")
        .height("60")
        .borderRadius(20)
        .margin({top:20,bottom:20})
        //.visibility(this.myshow?Visibility.Hidden:Visibility.Visible)
        //放在左边的是大模型的答案
        Column() {
          Scroll() {
            Column() {
              Text("大模型工作过程展示")
                .width("100%")
                .fontSize(20)
              Text(this.mycontent)
                .width("100%")
                .fontSize(20)
            }
          }
        }
          .width("100%")
          .height(400)
        .borderRadius(20)
        .backgroundColor(Color.White)
        .margin({top:20,left:20})
        //这里显示方案结果
        Column(){
          Scroll(){
            Column(){
              Text("最后的方案规划:")
              Text(this.myresult)
                .fontSize(20)
                .margin({ top: 20, bottom: 20 })
            }
          }
        }
        .width("100%")
        .height("200")
        .margin({top:20,bottom:20})
        .borderRadius(20)
        .backgroundColor(Color.Pink)
        //.visibility(this.myshow?Visibility.Hidden:Visibility.Visible)
      }
      .height("86%")
      .width("100%")
      .backgroundColor("#dddddd")
      //下面是输入具体问题的输入框
      Row(){
        TextInput()
          .width("80%")
          .height(60)
          .fontSize(30)
          .backgroundColor(Color.White)
          .margin({left:10,right:10})
          .onChange((value)=>{
            this.question=value
          })
        Image($r("app.media.send"))
          .width(54)
          .height(54)
          .onClick( ()=>{
            //调用大模型进行回答的逻辑
            let bot_id="7543472350369464346"
            let appsecret="Bearer pat_sNYliJLLDGdQ9WSFbxZHxWvOlJEwXyJH2cvG6vRauKKS09oH6Ia21bJrq76Xln8N"
            let user_id="user1115245547"
            //这里使用鸿蒙中的http请求
            let myhttp=http.createHttp();
            //建立请求，模拟这个参数，鸿蒙模块http模块可以调用Coze的流式接口
            //requestInStream后面先跟地址
             myhttp.requestInStream(
              "https://api.coze.cn/v3/chat",
              {
                method:http.RequestMethod.POST,
                header:{
                  "Authorization":appsecret,
                  "Content-Type":"application/json"
                },
                extraData:{
                  "bot_id":bot_id,
                  "user_id":user_id,
                  "stream":true,
                  "auto_save_history":true,
                  "additional_messages":[
                    {
                      "role":"user",
                      "content":this.question,
                      "content_type":"text"
                    }
                  ]
                },
                readTimeout:600000,
                connectTimeout:600000
              }
            )
            //这里需要一个变量的转换
            let decode=new util.TextDecoder();
            //let mycontent:string=""
            console.info("9999999999999999999999999999999999999999999999999999999999")
            //后面需要接收大模型请求的结果,接收数据指定数据类型，这里流式接收接收的是字节数据
            myhttp.on("dataReceive",(res:ArrayBuffer)=>{
              console.info("1111111111111111111111111111111111111111111111111")
              //这里把接收的流式数据做转换，这里鸿蒙Next中字节数据都是unit8Array
             let chunk=decode.decode(new Uint8Array(res))
              //这里把chunk打印出来
              console.info("44444444444444444444444444444444444444444444444444444")
              console.info(chunk)
              //这里输入data:{},后面是一个json数据
              let mycheckArr:Array<string>=chunk.split("\n")
              console.info("[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[[")
              //console.info(mycheckArr[0])
              //console.info(mycheckArr[1])
              let jsonStr:string=mycheckArr[1].replace("data:","")
              let myjsonStr:MyInterface=JSON.parse(jsonStr) as MyInterface
              // console.info(myjsonStr?["content"]+":")
              //data:后面就可以是一个json数据，parse数据可以转成json
              //content中是一个字一个字显示，这里把字显示成一句话
              this.mycontent+=myjsonStr.content
              //这里首先每次信息把undefinded去掉
              this.mycontent=this.mycontent.replace("undefined","'")
              console.info(this.mycontent)
              //这里解析myresult
              let myresultarr:Array<string>=this.mycontent.split("###")
              if (myresultarr.length>1) {
                for (let i=0;i<myresultarr.length;i++){
                  if(i==0){
                    continue;
                  }else if (i==2) {
                    let mysplitstr:string='{"msg_type":"generate_answer_finish","data":"{\"finish_reason\":0,\"FinData\":\"\"}","from_module":null,"from_unit":null}'
                    let myotherarr:Array<string>=myresultarr[i].split(mysplitstr)
                    if (myotherarr.length>0) {
                      this.myresult+=myotherarr[0]
                    }
                  }else{
                    this.myresult+=myresultarr[i]
                  }
                }
              }
            })
            this.myshow=false
          })
          .borderRadius(15)
      }
      .width("100%")
      .height(70)
      .backgroundColor(Color.Green)
    }
  }
}