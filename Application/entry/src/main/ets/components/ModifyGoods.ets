import MyOtherGoods from "../model/MyOtherGoods";
import {mygoods} from "../model/mygoods"
import MyGoodsInfo from "../raw_file/mygoods.json"
import { InputMethodListDialog } from "@ohos.inputMethodList";
import cloud from "@hw-agconnect/cloud";
import mydata from "../mock/mycart";

//这里为了方便Select后面集合的调用，这里写一个接口
//定义接口interface
interface MySelect{
  value:string
}
@CustomDialog
//@Entry
@Component
export default struct ModifyGoods{
  private mycustomcontroller:CustomDialogController
  //定义一个用户可以选择的分类
  @State mycategory:Array<MySelect>=[
    {value:"爱心捐助"},
    {value:"旧书交易"},
    {value:"店铺辣评"},
    {value:"跳蚤市场"}
  ]
  //模拟一个数据
  @Prop mysimplegood:MyOtherGoods
  onClickAction=()=>{}
  //这里需要定义每一个接收数据的变量
  //最后还需要构建id，这里把分类的索引取到，增加分类索引的变量
  @State myindex:string=this.mysimplegood.id.charAt(0)
  @State mychoice:string=this.mysimplegood.categoryname
  @State myname:string=this.mysimplegood.name
  @State mytime:string=this.mysimplegood.mytime
  @State mycompany:string=this.mysimplegood.company
  @State mytotal:string=this.mysimplegood.total
  @State myobject:string=this.mysimplegood.myobject
  @State myserial:string=this.mysimplegood.serial
  @State myperson:string=this.mysimplegood.person
    build() {
      //如果没有Scroll，打开手机键盘，看不见输入框，输入键盘会盖住输入框
      //有键盘输入，界面滑动到输入框的地方
    Scroll(){
      Flex({
        direction:FlexDirection.Column,
        justifyContent:FlexAlign.Center,
        alignItems:ItemAlign.Center
      }){
        Image($r(this.mysimplegood.link))
          .width("80%")
          .borderRadius(20)
          .border({width:2,color:Color.Brown,
          style:BorderStyle.Solid})
        Button("AI生成图片")
          .fontSize(20)
          .width("40%")
          .height(30)
          .margin({top:10,bottom:10})
        //这里分类是用户来选择的
        Select(this.mycategory)
          .width("60%")
          .height(30)
          .value(this.mysimplegood.categoryname)
          .onSelect((index,value)=>{
            this.myindex=index+""
            this.mychoice=value
          })
        TextInput({text:this.mysimplegood.name,
        placeholder:"商品名称"})
          .margin({top:10})
          .onChange((value)=>{
            this.myname=value
          })
        TextInput({text:this.mysimplegood.mytime,
        placeholder:"有效期"})
          .margin({top:10})
          .onChange((value)=>{
            this.mytime=value
          })
        TextInput({text:this.mysimplegood.company,
        placeholder:"所属公司或个人"})
          .margin({top:10})
          .onChange((value)=>{
            this.mycompany=value
          })
        TextInput({text:this.mysimplegood.total,
        placeholder:"单价"})
          .margin({top:10})
          .onChange((value)=>{
            this.mytotal=value
          })
        TextInput({text:this.mysimplegood.myobject,
        placeholder:"项目对应的物品说明"})
          .margin({top:10})
          .onChange((value)=>{
            this.myobject=value
          })
        TextInput({text:this.mysimplegood.serial,
        placeholder:"上架周期"})
          .margin({top:10})
          .onChange((value)=>{
            this.myserial=value
          })
        TextInput({text:this.mysimplegood.person,
        placeholder:"受益人或者组织"})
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
            let mydatagood:MyOtherGoods=new MyOtherGoods(
              this.myindex+this.mysimplegood.id.substring(1),
              this.mychoice,
              this.myname,
              this.mytime,
              this.mycompany,
              this.mytotal,
              this.myobject,
              this.myserial,
              this.myperson,
              this.mysimplegood.link
            )
            //连接数据库，进行数据库操作
            let mygooddata=cloud.database({
              zoneName:"two",
              objectTypeInfo:MyGoodsInfo
            })
            await mygooddata.collection(mygoods).upsert(mydatagood).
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