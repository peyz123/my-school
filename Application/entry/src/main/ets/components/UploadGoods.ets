import MyOtherGoods from "../model/MyOtherGoods";
import {mygoods} from "../model/mygoods"
import MyGoodsInfo from "../raw_file/mygoods.json"
import { InputMethodListDialog } from "@ohos.inputMethodList";
import cloud from "@hw-agconnect/cloud";
import mydata from "../mock/mycart";
import { picker } from "@kit.CoreFileKit";

//这里为了方便Select后面集合的调用，这里写一个接口
//定义接口interface
interface MySelect{
  value:string
}
@CustomDialog
//@Entry
@Component
export default struct UploadGoods{
  private mycustomcontroller:CustomDialogController
  //定义一个用户可以选择的分类
  @State mycategory:Array<MySelect>=[
    {value:"爱心捐助"},
    {value:"旧书交易"},
    {value:"店铺辣评"},
    {value:"跳蚤市场"}
  ]
  onClickAction=()=>{}
  //这里需要定义每一个接收数据的变量
  //最后还需要构建id，这里把分类的索引取到，增加分类索引的变量
  @State myindex:string="0"
  @State mychoice:string="爱心捐助"
  @State myname:string="自定义事件"
  @State mytime:string="自定义时间"
  @State mycompany:string="自定义公司"
  @State mytotal:string="自定义价格"
  @State myobject:string="自定义物资"
  @State myserial:string="自定义周期"
  @State myperson:string=AppStorage.get("username")+""
  @State mylink:string="app.media.img"

    build() {
      //如果没有Scroll，打开手机键盘，看不见输入框，输入键盘会盖住输入框
      //有键盘输入，界面滑动到输入框的地方
    Scroll(){
      Flex({
        direction:FlexDirection.Column,
        justifyContent:FlexAlign.Center,
        alignItems:ItemAlign.Center
      }){
        //未上传显示的是404，上传后显示被上传图片预览
        Image(this.mylink.startsWith("app.media")==true?
        $r(this.mylink):this.mylink)
          .width("80%")
          .borderRadius(20)
          .border({width:2,color:Color.Brown,
          style:BorderStyle.Solid})
        Row() {
          Button("AI生成图片")
            .fontSize(20)
            .width("40%")
            .height(30)
          Button("用户上传")
            .fontSize(20)
            .width("40%")
            .height(30)
            .margin({left:20})
            .onClick(async ()=>{
              //这里实时上传图片调用虚拟手机中的相册，模拟器不支持摄像头
              let myoption:picker.PhotoSelectOptions=new picker.PhotoSelectOptions()
              //这里设置图片上传量
              myoption.maxSelectNumber=1
              //然后调用上传图片的方法
              let mypick:picker.PhotoViewPicker=new picker.PhotoViewPicker()
              //当你点击某个图片时就相当于选择了这个图片，在选择图片时有等待时间
              //找到相册中的图片后，给你一个访问的图片地址，这里上传有地址转换过程
              await mypick.select(myoption).then((res)=>{
                //取地址，先找photoUris的key值，然后在其key值的0元素
                this.mylink=res["photoUris"][0]
                console.info("0000000000000000000000000000")
                console.info(JSON.stringify(res))
              })



            })
        }
        .margin({ top: 10, bottom: 10 })
        //这里分类是用户来选择的
        Select(this.mycategory)
          .width("60%")
          .height(30)
          .value("爱心捐助")
          .selected(0)
          .onSelect((index,value)=>{
            this.myindex=index+""
            this.mychoice=value
          })
        TextInput({placeholder:"商品名称"})
          .margin({top:10})
          .onChange((value)=>{
            this.myname=value
          })
        TextInput({placeholder:"有效期"})
          .margin({top:10})
          .onChange((value)=>{
            this.mytime=value
          })
        TextInput({placeholder:"所属公司或个人"})
          .margin({top:10})
          .onChange((value)=>{
            this.mycompany=value
          })
        TextInput({placeholder:"单价"})
          .margin({top:10})
          .onChange((value)=>{
            this.mytotal=value
          })
        TextInput({placeholder:"项目对应的物品说明"})
          .margin({top:10})
          .onChange((value)=>{
            this.myobject=value
          })
        TextInput({placeholder:"上架周期"})
          .margin({top:10})
          .onChange((value)=>{
            this.myserial=value
          })
        TextInput({placeholder:"受益人或者组织"})
          .onChange((value)=>{
            this.myperson=value
          })
          .margin({top:10})
        Button("上传商品")
          .width("80%")
          .height(30)
          .fontSize(20)
          .margin({top:10})
          .onClick(async ()=>{
            //原数据库中id到10结束，防止重复，这里用户上传的id可以长一点
            let good_id:string=""
            if(this.myname.startsWith("自定义")){
              good_id="99999999999"
            }
              good_id=Math.floor(Math.random()*100000)+""
            //首先把用户修改的内容获取
            let mydatagood:mygoods=new mygoods()
              mydatagood.setId(this.myindex+"_"+good_id)
              mydatagood.setCategoryname(this.mychoice)
              mydatagood.setName(this.myname)
              mydatagood.setMytime(this.mytime)
              mydatagood.setCompany(this.mycompany)
              mydatagood.setTotal(this.mytotal)
              mydatagood.setMyobject(this.myobject)
              mydatagood.setSerial(this.myserial)
              mydatagood.setPerson(this.myperson.trim())
              mydatagood.setLink(this.mylink)
            console.info("33333333333333333333333333")
            console.info(JSON.stringify(mydatagood))
            //连接数据库，进行数据库操作
            let mygooddata=cloud.database({
              zoneName:"two",
              objectTypeInfo:MyGoodsInfo
            })
            await mygooddata.collection(mygoods).upsert(mydatagood).
            then((res)=>{
              console.info("999999999999999999999999999")
              console.info(JSON.stringify(res))
              if (res>0) {
                this.onClickAction()
              }
            })
          })
      }
    }
  }
}