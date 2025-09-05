import ModifyOrder  from "../components/ModifyOrder"
//导入华为云数据库的两个模型文件
import MyOrderInfo from "../raw_file/myorder.json"
import { myorder } from "../model/myorder"
import cloud from "@hw-agconnect/cloud"
import { async } from "@hw-agconnect/cloud/src/main/ets/storage/upload/task"
import { JSON } from "@kit.ArkTS"
import { router } from "@kit.ArkUI"

@Entry
@Component
struct myIndex {
  @State myclickgood:myorder=new myorder()
  //定义全局去布局商品表中所有的商品显示
  @State allgoods:Array<myorder>=[]
  //这里先定义一个修改的对话框
  private mymodify:CustomDialogController=new CustomDialogController({
    builder:ModifyOrder({
      mysimplegood:this.myclickgood,
      onClickAction: async ()=>{
        //修改后，首先对话框关闭
        this.mymodify.close();
        //关闭后修改的内容需要显示，从数据库中取出数据记录，改变this.allgoods
        let myquerydata=cloud.database({
          zoneName:"three",
          objectTypeInfo:MyOrderInfo
        })
        //调用数据库进行查询
        await myquerydata.collection(myorder).query().get().then((result)=>{
          this.allgoods=result
        })
      }
    })
  })
  //管理员进行管理的各项内容
  @State mymanager:Array<string>=[
    "用户管理",
    "商品管理",
    "订单管理",
    "退出登录"
  ]
  //控制左侧的选项，首先设置一个开关量
  @State myswitch:number=2

  async aboutToAppear() {
    let mystartdata=cloud.database({
      zoneName:"three",
      objectTypeInfo:MyOrderInfo
    })
    await mystartdata.collection(myorder).query().get().then((res)=>{
      this.allgoods=res
    })
  }
  build() {
    Row() {
      List() {
        ForEach(this.mymanager, (item: string, index: number) => {
          ListItem() {
            Flex({
              direction: FlexDirection.Column,
              justifyContent: FlexAlign.Center,
              alignItems: ItemAlign.Center
            }) {
              Text(item)
                .fontSize(20)
                .fontColor(Color.White)
            }
          }
          .width("100%")
          .height(50)
          .backgroundColor(this.myswitch == index ? Color.Red : Color.Blue)
          .onClick(() => {
            this.myswitch = index
            if (this.myswitch==0) {
              router.pushUrl({
                "url":"pages/myusermanger"
              })
            }else if (this.myswitch==1){
              router.pushUrl({
                "url":"pages/myIndex"
              })
            }else if(this.myswitch==3){
              router.replaceUrl({
                "url":"pages/login"
              })
            }else if (this.myswitch==2){
              router.pushUrl({
                "url":"pages/myordermanager"
              })
            }
          })
        })
      }
      .width("30%")
      .height("100%")
      .backgroundColor(Color.Blue)

      Column() {

        //这里增加一个搜索框
        Search({
          placeholder:"请输入搜索的内容"
        })
          .width("80%")
          .height(30)
          .onChange(async (value)=>{
            //这里搜索内容如果有，则进行条件查询
            if (value!=""){
              let mysearchdata=cloud.database({
                zoneName:"three",
                objectTypeInfo:MyOrderInfo
              })
              await mysearchdata.collection(myorder).query().contains("name",value.trim())
                .or().contains("own",value.trim())
                .or().contains("good",value.trim())
                .or().contains("area",value.trim())
                .or().contains("tel",value.trim())
                .get().then((result)=>{
                  this.allgoods=result
                })
            }else {
              let mysearchdata=cloud.database({
                zoneName:"three",
                objectTypeInfo:MyOrderInfo
              })
              await mysearchdata.collection(myorder).query()
                .get().then((result)=>{
                  this.allgoods=result
                })
            }
          })
        //做商品的布局效果显示
        List(){
          ForEach(this.allgoods,(item:myorder)=>{
            ListItem(){
              Row(){
                Column(){
                  Image($r("app.media.orderpic"))
                    .width(100)
                    .height(100)
                    .margin({top:10,bottom:10})
                  Button("删除")
                    .margin({bottom:10})
                    .onClick(async()=>{
                      //因为商品没有作操作，删除就可以直接传入商品数据可以删除
                      let myitemdata=cloud.database({
                        zoneName:"three",
                        objectTypeInfo:MyOrderInfo
                      })
                      //定义数据库后使用删除方法
                      await myitemdata.collection(myorder).delete(item).then(async(res)=>{
                        //删除后把数据库数据重新取出
                        await myitemdata.collection(myorder).query().get().then((result)=>{
                          //删除后的查询数据集合放在全局变量allgoods中
                          this.allgoods=result
                        })
                      })
                    })
                  Button("修改")
                    .margin({bottom:10})
                    .onClick(()=>{
                      //这里需要先赋值，再打开对话框
                      this.myclickgood=item
                      this.mymodify.open()
                    })
                }
                Column(){
                  Text(item.name)
                    .fontSize(15)
                    .margin({top:10,bottom:10})
                  Text(item.good)
                    .fontSize(15)
                    .margin({bottom:10})
                  Text("电话："+item.tel)
                    .fontSize(15)
                    .margin({bottom:10})
                  Text(item.area)
                    .fontSize(15)
                    .margin({bottom:10})
                  Text("收款人："+item.own)
                    .fontSize(15)
                    .margin({bottom:10})
                  Text(item.price)
                    .fontSize(15)
                    .margin({bottom:10})
                  Text(item.count)
                    .fontSize(15)
                    .margin({bottom:10})
                }
              }
            }
            .width("100%")
            .border({width:{bottom:2},color:{bottom:Color.Brown},
              style:{bottom:BorderStyle.Solid}})
          })
        }
      }
      .width("70%")
      .height("100%")
    }
  }
}