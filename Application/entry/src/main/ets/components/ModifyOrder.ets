import MyOtherGoods from "../model/MyOtherGoods";
import {myorder} from "../model/myorder"
import MyOrderInfo from "../raw_file/myorder.json"
import { InputMethodListDialog } from "@ohos.inputMethodList";
import cloud from "@hw-agconnect/cloud";


@CustomDialog
//@Entry
@Component
export default struct ModifyOrder{
  private mycustomcontroller:CustomDialogController

  //模拟一个数据
  @Prop mysimplegood:myorder
  onClickAction=()=>{}
  //这里需要定义每一个接收数据的变量
  //最后还需要构建id，这里把分类的索引取到，增加分类索引的变量
  @State myname:string=this.mysimplegood.name
  @State mytime:string=this.mysimplegood.tel
  @State mycompany:string=this.mysimplegood.area
  @State mytotal:string=this.mysimplegood.good
  @State myobject:string=this.mysimplegood.own
  @State myserial:string=this.mysimplegood.price
  @State myperson:string=this.mysimplegood.count
    build() {
      //如果没有Scroll，打开手机键盘，看不见输入框，输入键盘会盖住输入框
      //有键盘输入，界面滑动到输入框的地方
    Scroll(){
      Flex({
        direction:FlexDirection.Column,
        justifyContent:FlexAlign.Center,
        alignItems:ItemAlign.Center
      }){
        TextInput({text:this.mysimplegood.name,
        placeholder:"订单的买家用户名"})
          .margin({top:10})
          .onChange((value)=>{
            this.myname=value
          })
        TextInput({text:this.mysimplegood.tel,
        placeholder:"电话"})
          .margin({top:10})
          .onChange((value)=>{
            this.mytime=value
          })
        TextInput({text:this.mysimplegood.area,
        placeholder:"收货地址"})
          .margin({top:10})
          .onChange((value)=>{
            this.mycompany=value
          })
        TextInput({text:this.mysimplegood.good,
        placeholder:"订单的商品名称"})
          .margin({top:10})
          .onChange((value)=>{
            this.mytotal=value
          })
        TextInput({text:this.mysimplegood.own,
        placeholder:"订单受益人"})
          .margin({top:10})
          .onChange((value)=>{
            this.myobject=value
          })
        TextInput({text:this.mysimplegood.price,
        placeholder:"订单总价"})
          .margin({top:10})
          .onChange((value)=>{
            this.myserial=value
          })
        TextInput({text:this.mysimplegood.count,
          placeholder:"订单商品的数量"})
          .margin({top:10})
          .onChange((value)=>{
            this.myperson=value
          })
          .margin({top:10})
        Button("提交修改")
          .width("80%")
          .height(30)
          .fontSize(20)
          .margin({top:10})
          .onClick(async ()=>{
            //首先把用户修改的内容获取
            let mydataorder:myorder=new myorder()
            mydataorder.setId(this.mysimplegood.id)
            mydataorder.setName(this.myname)
            mydataorder.setTel(this.mytime)
            mydataorder.setArea(this.mycompany)
            mydataorder.setOwn(this.myobject)
            mydataorder.setGood(this.mytotal)
            mydataorder.setPrice(this.myserial)
            mydataorder.setCount(this.myperson)
            //连接数据库，进行数据库操作
            let mygooddata=cloud.database({
              zoneName:"three",
              objectTypeInfo:MyOrderInfo
            })
            await mygooddata.collection(myorder).upsert(mydataorder).
            then((res)=>{
              if (res>0) {
                this.onClickAction()
              }
            })
          })
      }
    }
  }
}