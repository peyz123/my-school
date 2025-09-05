import { router } from "@kit.ArkUI"
import { access, ble } from "@kit.ConnectivityKit"
import { JSON, util } from "@kit.ArkTS"
import json from "@ohos.util.json"
import MyHeader from "../components/MyHeader"

class BlueDevice{
  deviceid:string
  rssi:string
  mydata:string
  deviceName:string
  constructor(
    deviceid:string,
    rssi:string,
    mydata:string,
    deviceName:string,
  ) {
    this.deviceid=deviceid
    this.rssi=rssi
    this.mydata=mydata
    this.deviceName=deviceName
  }
}
interface MyScanItem {
  icon: string
  mytxt: string
  mynum:string
}
@Entry
@Component

struct  BlueDetail{
@State myparamdevice:Record<string,BlueDevice>=
  router.getParams()  as Record<string,BlueDevice>
  @State mydevice:BlueDevice=this.myparamdevice["myitem"]
  //这里设置一下接受所有服务
  @State myservices:Array<ble.GattService>=[]
  @State gattClient:ble.GattClientDevice|null=null
  //直接定义三个基本数据
  @State myweight:string="0"
  @State mysimple:string="0"
  @State mytotal:string="0"
  /*aboutToAppear(){
    this.gattClient = ble.createGattClientDevice(this.mydevice.deviceid);
  }*/
  //定义一个数组显示最终交互的三个数据
  @State myresult:Array<MyScanItem>=[
    {
      icon:"app.media.chengzhong",
      mytxt:"重量",
      mynum:this.myweight+""
    },
    {
      icon:"app.media.danjia",
      mytxt:"单价",
      mynum:this.mysimple+""
    },
    {
      icon:"app.media.zongjia",
      mytxt:"总价",
      mynum:this.mytotal+""
    }
  ]
  /*@State myfunc:Array<MyScanItem>=[
    {
      icon:"app.media.bobao",
      mytxt:"语言播报",
      mynum:""
    },
    {
      icon:"app.media.zhezhidanjia",
      mytxt:"设置单价",
      mynum:""
    }
  ]*/
  //这里初始化单价信息
  @State myprice:string="0"
  build() {
    Column() {
      MyHeader({
        mytitle:"蓝牙数据详情页面",
        myboolean:true
      })
      Row() {
        //这里显示三个内容
        ForEach(this.myresult, (item: MyScanItem) => {
          Column() {
            Column() {
              Image($r(item.icon))
                .width(100)
                .height(100)
                .margin({ top: 10 })
              Text(item.mytxt)
                .fontSize(25)
                .margin({ top: 10, bottom: 10 })
            }
            .border({ width: 2, color: { bottom: Color.Gray }, style: { bottom: BorderStyle.Solid } })

            Row() {
              Text(item.mytxt=="重量"?this.myweight:(item.mytxt=="单价"?this.mysimple:this.mytotal))
                .fontSize(25)
                .fontColor(Color.Red)
            }
            .height(100)
          }
          .border({ width: 2, color: Color.Gray, style: BorderStyle.Solid })
          .borderRadius(15)
          .margin({ left: 5, right: 5 ,bottom:20})
          .width("30%")
        })
      }
      .height(280)
//这里第二行中显示两个功能,一个是语言播报,一个是设置单价
      Row(){
        Column() {
          Image($r("app.media.bobao"))
            .width(200)
            .height(200)
            .objectFit(ImageFit.Fill)
            .padding(10)
          Text("语音播报")
            .fontSize(25)
        }
        .width("47%")
        .border({
          width:2,
          color:Color.Gray,
          style:BorderStyle.Solid
        })
        .margin({right:10})
        .onClick(()=>{
          //这里需要写字节数据
          let myarray:ArrayBuffer=new ArrayBuffer(8);
          //鸿蒙中的字节数据表示
          let cccv:Uint8Array=new Uint8Array(myarray)
          //这里设置字节值
          cccv[0]=0x2A
          cccv[1]=0x34
          cccv[2]=0x2D
          cccv[3]=0x31
          cccv[4]=0x23
          //写之前定义一个characteristic
          let characterisic:ble.BLECharacteristic={
            serviceUuid: "0000FFF0-0000-1000-8000-00805F9B34FB",
            characteristicUuid: "0000FFF2-0000-1000-8000-00805F9B34FB",
            characteristicValue: myarray,
            descriptors:[]
          }
          this.gattClient?.writeCharacteristicValue(characterisic,1)
        })
        Column(){
          Image($r("app.media.shezhidanjia"))
            .width(200)
            .height(200)
            .objectFit(ImageFit.Contain)
            .padding(10)
          TextInput({placeholder:"在此设置单价"})
            .fontSize(25)
            .onChange((value)=>{
              this.myprice=value
            })
          Button("设置单价")
            .width("80%")
            .height(30)
            .onClick(()=>{
              //这里需要写字节数据
              let myarray:ArrayBuffer=new ArrayBuffer(8);
              //鸿蒙中的字节数据表示
              let cccv:Uint8Array=new Uint8Array(myarray)
              //这里设置字节值 这里命令*0-120#对应的字节码
              cccv[0]=0x2A
              cccv[1]=0x30
              cccv[2]=0x2D
              //记录十六进制的初始位数
              let myindex:number=3
              //z这里吧单价设置做一下限制,最多四位数,最多不能超过999
              //得到价格需要*10,变成4位数,小数点后还有数字省略
              let mycompute=parseFloat(this.myprice)*10+""
              if (mycompute.indexOf(".")>-1){
                mycompute=mycompute.substring(0,mycompute.indexOf("."))
              }
              //这里就取出mycomputer的所有数字
              let simplenum:Array<string>=mycompute.split("")
              if (simplenum.length>4) {
                AlertDialog.show({
                  title:"价格设置错误",
                  message:"购买单价不能超过999.9,防止受骗",
                  primaryButton:{
                    value:"确定",
                    action:()=>{
                    }
                  }
                })
              }
              //这里定义个十六进制数组
              let myhexnum=[0x30,0x31,0x32,0x33,0x34,0x35,0x36,0x37,0x38,0x39]
              //这里开始遍历所有数据,这个刻度最大到6,超过6超过存储范围,循环中最大四位数
              for(let simpleone of simplenum){
                let myintone:number=parseInt(simpleone)
                cccv[myindex]=myhexnum[myintone]
                myindex++;
              }
              cccv[myindex]=0x23
              //写之前定义一个characteristic
              let characterisic:ble.BLECharacteristic={
                serviceUuid: "0000FFF0-0000-1000-8000-00805F9B34FB",
                characteristicUuid: "0000FFF2-0000-1000-8000-00805F9B34FB",
                characteristicValue: myarray,
                descriptors:[]
              }
              this.gattClient?.writeCharacteristicValue(characterisic,1)
            })
        }
        .width("47%")
        .border({
          width:2,
          color:Color.Gray,
          style:BorderStyle.Solid
        })

      }
     .height(260)
      .margin({bottom:20})
      Row() {
        Button("连接蓝牙")
          .width(150)
          .height(150)
          .fontSize(20)
          .borderRadius(75)
          .onClick(async ()=> {
            console.info("zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz")
            console.info(this.mydevice.deviceid)
            this.gattClient=ble.createGattClientDevice(this.mydevice.deviceid);
            console.info("blueppppppppppppppppppp")
            //这里通过判断蓝牙连接状态然后才可以获取到服务
            if (this.gattClient!=null) {
              //连接成功后进行状态判断
              await this.gattClient.on("BLEConnectionStateChange",
                (StateInfo: ble.BLEConnectionChangeState) => {
                  switch (StateInfo.state) {
                    case 0:
                      console.info("bluet0000000000000000000")
                      console.info("没有连接")
                      break;
                    case 1:
                      console.info("bluet11111111111111")
                      console.info("正在连接")
                      break;
                    case 2:
                      console.info("bluet222222222222222222")
                      console.info("连接成功")
                      if (this.gattClient != null) {
                        this.gattClient.getServices().then((res) => {
                          console.info("bluettttttttttttttttttttttttttt")
                          this.myservices = res
                        })
                      }
                  }
                })
              await this.gattClient.connect();
            }
        })

      Button("获取数据")
        .width(150)
        .height(150)
        .fontSize(20)
        .borderRadius(75)
        .margin({right:20})
        .onClick(async () => {
          //let gattClient = ble.createGattClientDevice(this.mydevice.deviceid);
          let myarray: ArrayBuffer = new ArrayBuffer(8);
          let mydescriptors: Array<ble.BLEDescriptor> = [{
            serviceUuid: "0000FFF0-0000-1000-8000-00805F9B34FB",
            characteristicUuid: "0000FFF1-0000-1000-8000-00805F9B34FB",
            descriptorUuid: "00002902-0000-1000-8000-00805F9B34FB",
            descriptorValue: myarray
          }]
          let mycharacter: ble.BLECharacteristic = {
            serviceUuid: "0000FFF0-0000-1000-8000-00805F9B34FB",
            characteristicUuid: "0000FFF1-0000-1000-8000-00805F9B34FB",
            characteristicValue: myarray,
            descriptors: mydescriptors
          }
          //把这台蓝牙设备的所有服务取出
          //console.info("pppppppppppppppppppppppppp")
          if (this.gattClient !== null) {
            //这里有个连接方法
            //连接成功后进行状态判断
            //这里读取一个数据来看是否有结果
            await this.gattClient.on("BLECharacteristicChange", (res: ble.BLECharacteristic) => {
              //接受数据后不可以直接打印 直接打印没有结果 只可以进行字节转换
              //这里的characteristicValue是特征值
              let value: Uint8Array = new Uint8Array(res.characteristicValue)
              //把这里的value的字节码转换成字符串,TextDecoder后面跟编码
              let textDecoder = util.TextDecoder.create("gbk")
              //把读出的字符用gbk编码进行编码
              let result: string = textDecoder.decodeToString(value);
              let jsonStr:string=JSON.stringify(result)
              //这里就获取一个string的字符串,然后把字符串打印出来
              console.info("bueqtqqqqqqqqqqqqqqqqqqqqqqqqqqqqq")
              console.info("bluet---------------------------")
              console.info(jsonStr)

              let jsonArr:Array<string>=jsonStr.split("-")
              this.myweight=parseFloat(jsonArr[1])+"千克"
              this.mysimple=jsonArr[2]
              //this.mytotal = parseFloat(this.myweight) * parseFloat(this.mysimple) + ""
              this.mytotal=jsonArr[3].replace("#","")
            });
            await this.gattClient.setCharacteristicChangeNotification(mycharacter,true);
          }

        })
    }
      /*List() {
        ForEach(this.myservices, (item: ble.GattService) => {
          ListItem() {
            Text(JSON.stringify(item))
              .fontSize(20)
              .margin({ top: 20, bottom: 20 })
          }
        })
      }*/
    }

  }
}