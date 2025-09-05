import { http } from "@kit.NetworkKit"
import { JSON, util } from "@kit.ArkTS"
interface MyInterface{
  content:string
}
@Entry
@Component
export default struct AiAnswer{
  //这里的回答的显示和隐藏是由变量控制的，
  //这里myshow布尔型变量为true时不显示
  @State myshow:boolean=true
  //还需要一个提问的问题
  @State question:string=""
  //得到的答案作为全局变量处理
  @State mycontent:string=""
  build() {
    Column(){
      Scroll(){

      }
      //上面是用户和机器人回答的问题区
      Column(){
        //放在右边的就是自己对大模型提出的问题
        Flex({
          direction:FlexDirection.Row,
          justifyContent:FlexAlign.End
        }){
          Column(){
            Text(this.question)
              .width("100%")
              .textAlign(TextAlign.End)
              .fontSize(20)
              .fontColor(Color.White)
              .margin({right:20,top:20})
          }
          .width("70%")
          .height(140)
          .backgroundColor(Color.Green)
          Image($r("app.media.touxiang2"))
            .width(50)
            .borderRadius(10)

            .margin({left:10})
        }
        .margin({top:20,right:20})
        //.visibility(this.myshow?Visibility.Hidden:Visibility.Visible)
        //放在左边的是大模型的答案
        Flex({
          direction:FlexDirection.Row,
          justifyContent:FlexAlign.Start
        }){
          Image($r("app.media.touxiang1"))
            .width(50)
            .borderRadius(10)

            .margin({right:10})
          Scroll(){
            Text(this.mycontent)
              .textAlign(TextAlign.Start)
              .width("100%")
              .fontSize(20)
              .margin({left:10,top:20})
          }
          .width("70%")
          .height(300)
          .backgroundColor(Color.White)
        }
        .margin({top:20,left:20})
        //.visibility(this.myshow?Visibility.Hidden:Visibility.Visible)

      }
      .height("83%")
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
            let bot_id="7542789748881408050"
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
              //从前面找大括号{的开始部分。从后面找大括号的结尾部分
              let mystartindex=this.mycontent.indexOf("{");
              let myendindex=this.mycontent.indexOf("}")
                //这里从开始位置到结束位置进行文本置换
              let myfrontcontent=this.mycontent.split("{")
              let mybackcontent=this.mycontent.split("}")
              //取出子串后进行替换
              if (myfrontcontent.length>1) {
                if(mybackcontent.length>1){
                  this.mycontent=myfrontcontent[0]+"你还可以追问如下内容:"+mybackcontent[-1]
                }else {
                  this.mycontent=myfrontcontent[0]
                }
              }else {
                this.mycontent=this.mycontent
              }
              console.info("zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz")
              console.info(this.mycontent)

            })
            this.myshow=false
          })
          .borderRadius(15)
        //
      }
      .width("100%")
      .height(70)
      .backgroundColor(Color.Green)
    }
  }
}