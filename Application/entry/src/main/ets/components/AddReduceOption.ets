import { myfavorite } from "../model/myfavorite"

//@Entry
@Component
export struct AddReduceOption {
  //接收结算商品的空数组
  @Link mychoice:Array<myfavorite>
  @Prop mygood_item: myfavorite
  @Link mysum_analyse: number
  @State myreducenum: number = 1
  //记录当前checkbox的状态
  @State mycheck:boolean=false
  build() {
    Row() {
      //每一个商品的前面是一个单选框
      Checkbox()
        .width(20)
        .height(20)
        .shape(CheckBoxShape.ROUNDED_SQUARE)
        .onChange((value)=>{
          //这个value判断一下当前的选择状态
          this.mycheck=value
          //如果是true，原来数组中没有商品，就把商品加进去
          //如果是false，数组中商品还需要减出去
          if(value==true){
            this.mychoice.push(this.mygood_item)
            //直接统计数值
            if(this.mygood_item.category=="爱心捐助"){
              this.mysum_analyse += this.myreducenum *1
            }else{
              this.mysum_analyse += this.myreducenum *
              parseInt(this.mygood_item.total)
            }
          }else {
            let myindex=this.mychoice.indexOf(this.mygood_item)
            this.mychoice.splice(myindex,1)
            if(this.mygood_item.category=="爱心捐助"){
              this.mysum_analyse -= this.myreducenum *1
            }else{
              this.mysum_analyse -= this.myreducenum *
              parseInt(this.mygood_item.total)
            }
          }
        })
      //这里图片链接是app.media.pic，所以加上一个索引的值
      //索引的换算方法外层索引*10+里面索引值
      Image($r(this.mygood_item.link ))
        .width(120)
      Flex({
        direction: FlexDirection.Column,
        justifyContent: FlexAlign.Center,
        alignItems: ItemAlign.Center
      }) {
        Text(this.mygood_item.name)
          .fontSize(13)
          .margin({ bottom: 5 })
        //如果价格是数值型，必须加双引号
        Text(this.mygood_item.total + " 元")
          .fontSize(20)
          .margin({ bottom: 5 })
          .fontColor(Color.Red)
        Text(this.mygood_item.myobject)
          .fontSize(13)
          .margin({ bottom: 5 })
        Text(this.mygood_item.person)
          .fontSize(13)
          .margin({bottom:10})
          .fontColor(Color.Brown)
        Row(){
          Button("+")
            .margin({right:10})
            .fontSize(15)
            .height(40)
            .onClick(()=>{
              this.myreducenum++;
              if(this.mycheck){
                if(this.mygood_item.category =="爱心捐助"){
                  this.mysum_analyse += 1
                }else{
                  this.mysum_analyse +=
                  parseInt(this.mygood_item.total)
                }
              }
            })
          TextInput({text:this.myreducenum+""})
            .fontSize(15)
            .height(40)
            .width(80)
          Button("-")
            .margin({left:10})
            .height(40)
            .fontSize(15)
            .onClick(()=>{
              this.myreducenum--;
              this.myreducenum=this.myreducenum<1?1:this.myreducenum
              if(this.mycheck){
                if(this.mygood_item.category =="爱心捐助"){
                  this.mysum_analyse -= 1
                }else{
                  this.mysum_analyse -=
                  parseInt(this.mygood_item.total)
                }
              }
            })

        }
      }
    }
    .width("100%")
    .height(140)
    .margin({ left: 5 ,top:20,bottom:20})
    .border({
      width: { bottom: 3 }, color: { bottom: Color.Brown },
      style: { bottom: BorderStyle.Solid }
    })
  }
}