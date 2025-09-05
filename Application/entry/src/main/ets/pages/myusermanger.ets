import ModifyUser  from "../components/ModifyUser"
//导入华为云数据库的两个模型文件
import MyUserInfo from "../raw_file/myuser.json"
import { myuser } from "../model/myuser"
import cloud from "@hw-agconnect/cloud"
import { router } from "@kit.ArkUI"
import { async } from "@hw-agconnect/cloud/src/main/ets/storage/upload/task"


@Entry
@Component
struct myusermanager {
  @State myclickuser:myuser=new myuser()
  //定义全局去布局商品表中所有的商品显示
  @State allusers:Array<myuser>=[]
  //这里先定义一个修改的对话框
  private mymodify:CustomDialogController=new CustomDialogController({
    builder:ModifyUser({
      mysimpleuser:this.myclickuser,
      onClickAction: async ()=>{
        //修改后，首先对话框关闭
        this.mymodify.close();
        //关闭后修改的内容需要显示，从数据库中取出数据记录，改变this.allgoods
        let myquerydata=cloud.database({
          zoneName:"one",
          objectTypeInfo:MyUserInfo
        })
        //调用数据库进行查询
        await myquerydata.collection(myuser).query().get().then((result)=>{
          this.allusers=result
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
  @State myswitch:number=0

  async aboutToAppear() {
    let mystartdata=cloud.database({
      zoneName:"one",
      objectTypeInfo:MyUserInfo
    })
    await mystartdata.collection(myuser).query().get().then((res)=>{
      this.allusers=res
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
                zoneName:"one",
                objectTypeInfo:MyUserInfo
              })
              await mysearchdata.collection(myuser).query()
                .contains("username",value.trim())
                .or().contains("password",value.trim())
                .or().contains("identify",value.trim())
                .get().then((result)=>{
                  this.allusers=result
                })
            }else {
              let mysearchdata=cloud.database({
                zoneName:"one",
                objectTypeInfo:MyUserInfo
              })
              await mysearchdata.collection(myuser).query()
                .get().then((result)=>{
                  this.allusers=result
                })
            }
          })
        //做商品的布局效果显示
        List(){
          ForEach(this.allusers,(item:myuser)=>{
            ListItem(){
              Row(){
                Column(){
                  Image($r("app.media.touxiang3"))
                    .width(100)
                    .height(100)
                    .margin({top:10,bottom:10})
                  Button("删除")
                    .margin({bottom:10})
                    .onClick(async()=>{
                      //因为商品没有作操作，删除就可以直接传入商品数据可以删除
                      let myitemdata=cloud.database({
                        zoneName:"one",
                        objectTypeInfo:MyUserInfo
                      })
                      //先删除数据
                      await myitemdata.collection(myuser).delete(item).then(async(res)=>{
                        //删除后把数据库数据重新取出
                        await myitemdata.collection(myuser).query().get().then((result)=>{
                          //删除后的查询数据集合放在全局变量allgoods中
                          this.allusers=result
                        })
                      })
                    })

                  Button("修改")
                    .margin({bottom:10})
                    .onClick(()=>{
                      //这里需要先赋值，再打开对话框
                      this.myclickuser=item
                      this.mymodify.open()
                    })
                }
                Column(){
                  Text(item.getUsername())
                    .fontSize(15)
                    .margin({top:10,bottom:10})
                  Text(item.getPassword())
                    .fontSize(15)
                    .margin({bottom:10})
                  Select([{"value":"普通用户"},{"value":"管理员"}])
                    .width("80%")
                    .height(30)
                    .value(item.getIdentify()==1?"管理员":"普通用户")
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