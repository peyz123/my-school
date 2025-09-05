import { abilityAccessCtrl } from "@kit.AbilityKit"
import { access, ble } from "@kit.ConnectivityKit"
import { router } from "@kit.ArkUI"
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

@Entry
@Component
struct MyBlueTooth{
  //蓝牙扫描结果数组
  @State mytooths:Array<BlueDevice>=[]
  build() {
    //手机中有蓝牙权限,如果没有权限需要打开
    //先扫描蓝牙
    Column() {
      MyHeader({
        mytitle:"蓝牙扫描页面",
        myboolean:true
      })
      Row(){
        Button("开启蓝牙")
          .width(150)
          .height(150)
          .fontSize(25)
          .borderRadius(75)
          .margin({right:20})
          .onClick(()=>{
            access.enableBluetooth()
          })
      }
      Button("扫描蓝牙")
        .fontColor(25)
        .width(150)
        .height(150)
        .borderRadius(75)
        .onClick(async()=>{
          //需要程序开启可以使用你手机的蓝牙
          let  myatmanager:abilityAccessCtrl.AtManager=await abilityAccessCtrl.createAtManager()
          try {
            //请求权限需要上下文
            let context=getContext(this)
            await myatmanager.requestPermissionsFromUser(context,[
              "ohos.permission.ACCESS_BLUETOOTH",
              "ohos.permission.USE_BLUETOOTH",
              "ohos.permission.DISCOVER_BLUETOOTH",
              "ohos.permission.GET_BLUETOOTH_LOCAL_MAC"

            ]).then((result)=>{
              console.info("myblue77777777777777777777777777777")
              console.info(JSON.stringify(result))
            })
          }catch (e){
            console.info("myblue66666666666666666666666666666666666")
            console.info(e)
          }
          console.info("myblue00000000000000000000000000000")
          ble.on("BLEDeviceFind",(data:Array<ble.ScanResult>)=>{
            console.info("myblue8888888888888888888888888888888888")
            console.info(JSON.stringify(data))
            //输出会知道其是一个数组,这个数组里只有一个元素,这个元素就是蓝牙信号
            //这个信息只是字符串,不是设备
            //这里实例化一个蓝牙设备
            let mydevice:BlueDevice=new BlueDevice(
              data[0].deviceId,
              data[0].rssi+"",
              data[0].data+"",
              data[0].deviceName
            );
            this.mytooths.push(mydevice)
          })
          console.info("myblue999999999999999999999999")
          await ble.startBLEScan(null,{
            interval:50
          })
        })
      Row(){
        Text("显示蓝牙扫描结果")
          .fontSize(25)
          .padding(20)
          .fontColor(Color.White)
      }
      .width("100%")
      .height(60)
      .backgroundColor(Color.Blue)
      .margin({top:20})

        //蓝牙扫描结果,蓝牙扫描结果竖向排列
        List(){
          ForEach(this.mytooths,(item:BlueDevice)=>{
            ListItem(){
              Column(){
                Text("蓝牙设备id"+item.deviceid)
                  .fontSize(20)
                  .margin({top:20,bottom:20})
                Row(){
                  Text("蓝牙距离"+item.rssi)
                    .fontSize(20)
                    .margin({left:20,right:20})
                  Text("蓝牙设备名:"+item.deviceName)
                    .fontSize(20)
                    .fontColor(Color.Red)
                }
              }
            }
            .border({width:{bottom:2},color:{bottom:Color.Gray},style:{bottom:BorderStyle.Solid}})
            .onClick(()=>{
              //进入到蓝牙设备中,停止蓝牙搜索
              ble.stopBLEScan()
              //重新进入一个处理页面
              router.pushUrl({
                url:"pages/bluedetail",
                params:{
                  "myitem":item
                }
              })
            })
          })
        }
    }
  }
}