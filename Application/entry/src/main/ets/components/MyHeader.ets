import { router } from "@kit.ArkUI"
//在这里先导入收藏车的两个文件
import MyFavoriteInfo from "../raw_file/myfavorite.json"
import {myfavorite} from "../model/myfavorite"
import cloud from "@hw-agconnect/cloud"

//@Entry
@Component
export default struct MyHeader{
  //具体标题栏显示的内容，可以给下一个变量
  @Prop mytitle:string
  //这里的返回按钮不一定每个页面都存在，这里控制一下返回按钮
  @Prop myboolean:boolean
  build() {
    Row(){
      Image(this.myboolean?$r("app.media.back"):"")
        .width(44)
        .height(44)
        .borderRadius(20)

        .onClick(()=>{
          router.back()
        })
      Text(this.mytitle)
        .fontSize(30)
        .fontColor(Color.White)
        .width("76%")
        .textAlign(TextAlign.Center)
      Image($r("app.media.car"))
        .width(44)
        .height(44)
        .borderRadius(20)
        .onClick(async ()=>{
          //由于路由技术，在点击之前，就需要加载数据
          let mycardata=cloud.database({
            zoneName:"three",
            objectTypeInfo:MyFavoriteInfo
          })
          //首先获取一下登陆的用户名
          let myname:string=AppStorage.get("username")+""
          //获取之后查询
          await mycardata.collection(myfavorite).query().equalTo("buyer",myname)
            .get().then((res)=>{
              /*//这里先初始化mynewsum,再回传到购物车页面
              let mysum:Array<number>=[]
              for(let i=0;i<res.length;i++){
                mysum.push(1)
              }*/
              router.pushUrl({
                "url":"pages/mycar",
                "params":{
                  mycardatas:res
                }
              })
            })
        })
    }
    .width("100%")
    .height(50)
    .backgroundColor(Color.Blue)
  }
}