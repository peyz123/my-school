import mydata from "../mock/mydata"
import MyOtherGoods from "../model/MyOtherGoods"
import MyGood from "../model/MyGood"
import ModifyGoods  from "../components/ModifyGoods"
//导入华为云数据库的两个模型文件
import MyGoodsInfo from "../raw_file/mygoods.json"
import { mygoods } from "../model/mygoods"
import cloud from "@hw-agconnect/cloud"
import { async } from "@hw-agconnect/cloud/src/main/ets/storage/upload/task"
import { JSON } from "@kit.ArkTS"
import { router } from "@kit.ArkUI"

@Entry
@Component
struct myIndex {
  @State myclickgood:MyOtherGoods=new MyOtherGoods(
    "",
    "",
    "",
    "",
    "",
    "",
    "",
    "",
    "",
    ""
  )
  //定义全局去布局商品表中所有的商品显示
  @State allgoods:Array<mygoods>=[]
  //这里先定义一个修改的对话框
  private mymodify:CustomDialogController=new CustomDialogController({
    builder:ModifyGoods({
      mysimplegood:this.myclickgood,
      onClickAction: async ()=>{
        //修改后，首先对话框关闭
        this.mymodify.close();
        //关闭后修改的内容需要显示，从数据库中取出数据记录，改变this.allgoods
        let myquerydata=cloud.database({
          zoneName:"two",
          objectTypeInfo:MyGoodsInfo
        })
        //调用数据库进行查询
        await myquerydata.collection(mygoods).query().get().then((result)=>{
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
  @State myswitch:number=1
  //这里定义一个Mycategory的分类数组
  @State mycategoryes:Array<string>=[
    "爱心捐助",
    "旧书交易",
    "店铺辣评",
    "跳蚤市场"
  ]
  async aboutToAppear() {
    let mystartdata=cloud.database({
      zoneName:"two",
      objectTypeInfo:MyGoodsInfo
    })
    await mystartdata.collection(mygoods).query().get().then((res)=>{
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
            }else if(this.myswitch==2){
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
        Button("批量添加")
          .width("80%")
          .height(50)
          .onClick(async() => {
            //由于最后形成商品列表写入数据库，这里需要有非嵌套的商品列表
            let good_database: Array<MyOtherGoods> = []
            //第一重遍历数据库中的goodlist，写数据库有索引，这里使用索引遍历
            for (let i = 0; i < mydata.length; i++) {
              let mygood = mydata[i]
              //根据数据的特点，每个mygood里面有一个goodlist
              //二重遍历，遍历每个商品中的goodlist
              for (let j = 0; j < mygood["goodlist"].length; j++) {
                //再取二次遍历的每一个商品
                let mysimple: MyGood = mygood["goodlist"][j]
                //这里没有无参的商品，写入商品时需要传入所有参数
                let myother: MyOtherGoods = new MyOtherGoods(
                  i + "-" + j,
                  this.mycategoryes[i],
                  mysimple.name,
                  mysimple.mytime,
                  mysimple.company,
                  mysimple.total+"",
                  mysimple.myobject,
                  mysimple.serial,
                  mysimple.person,
                  mysimple.link+((i*10)+j)
                )
                //实例化商品后，放在数组中
                good_database.push(myother)
              }
            }
            console.info("66666666666666666666666666666")
            console.info(JSON.stringify(good_database))
            //先把全部的商品变量写在这里进行预览布局
            //this.allgoods=good_database
            //连接数据库，写数据
            let mydatabase=cloud.database(
              {
                zoneName:"two",
                objectTypeInfo:MyGoodsInfo
              }
            )
            //如果数据库中已经有这40条数据，直接删除
            await mydatabase.collection(mygoods).delete(good_database).then(async()=>{

            //定义数据库后，向数据库中写商品表
            await mydatabase.collection(mygoods).upsert(good_database).then(async(res)=>{
              console.info("8888888888888888888888888888888888")
              console.info(res+"")
              if (res>0) {
                //写入后把商品表全部查询
                await mydatabase.collection(mygoods).query().get().then((result)=>{
                  console.info("9999999999999999999999999999")
                  console.info(JSON.stringify(result))
                  //先把全部的商品变量卸载这里进行预览布局
                  this.allgoods=result
                })
              }
            })
          })
        })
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
                zoneName:"two",
                objectTypeInfo:MyGoodsInfo
              })
              await mysearchdata.collection(mygoods).query().contains("name",value.trim())
                .or().contains("company",value.trim())
                .or().contains("myobject",value.trim())
                .or().contains("person",value.trim())
                .or().contains("total",value.trim())
                .get().then((result)=>{
                  this.allgoods=result
                })
            }else {
              let mysearchdata=cloud.database({
                zoneName:"two",
                objectTypeInfo:MyGoodsInfo
              })
              await mysearchdata.collection(mygoods).query()
                .get().then((result)=>{
                  this.allgoods=result
                })
            }
          })
        //做商品的布局效果显示
        List(){
          ForEach(this.allgoods,(item:MyOtherGoods)=>{
            ListItem(){
              Row(){
                Column(){
                  Image($r(item.link))
                    .width(100)
                    .height(100)
                    .margin({top:10,bottom:10})
                  Button("删除")
                    .margin({bottom:10})
                    .onClick(async()=>{
                      //因为商品没有作操作，删除就可以直接传入商品数据可以删除
                      let myitemdata=cloud.database({
                        zoneName:"two",
                        objectTypeInfo:MyGoodsInfo
                      })
                      //定义数据库后使用删除方法
                      await myitemdata.collection(mygoods).delete(item).then(async(res)=>{
                        //删除后把数据库数据重新取出
                        await myitemdata.collection(mygoods).query().get().then((result)=>{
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
                  Text(item.company)
                    .fontSize(15)
                    .margin({bottom:10})
                  Text("价格："+item.total)
                    .fontSize(15)
                    .margin({bottom:10})
                  Text(item.myobject)
                    .fontSize(15)
                    .margin({bottom:10})
                  Text("时效："+item.serial)
                    .fontSize(15)
                    .margin({bottom:10})
                  Text(item.person)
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