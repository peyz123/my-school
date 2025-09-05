//右侧导航需要模拟的json数据
import Mypay from "../components/MyPay"
import MyHeader from "../components/MyHeader"
//加入收藏车的导包
import MyFavoriteInfo from "../raw_file/myfavorite.json"
import {myfavorite} from "../model/myfavorite"
import { router } from "@kit.ArkUI"
import { AddReduceOption } from "../components/AddReduceOption"

@Entry
@Component
export default struct MyCar1{
  //这里接受路由过来的数据,路由过来的数据都是Record
  @State mycardatas:Record<string,Array<myfavorite>>=
    router.getParams() as Record<string,Array<myfavorite>>
  //导入路由过来的变量后，接收mycardatas
  @State mymockdata:Array<myfavorite>=this.mycardatas["mycardatas"]
  //这里把控制文本框内显示的数据设置成全局
  //@State mysimplenum:number=1
  //定义一个对话框的变量
  private mypaydialog:CustomDialogController=new CustomDialogController(
    {
      builder:Mypay({
        onClickAction:()=>{
          this.mypaydialog.close()
        }
      })
    }
  )
  //购物车的数据
  //@State mymockdata:Array<MyNewCart>=mydata
  //定义一个变量，起到一个加减的操作
  //注意初值不清楚有几个商品
  //@State mysum:Array<object>=this.mycardatas["mynewsum"]
  //定义数组中存储商品，当你点击前面的选择框时，计算当前的商品就可以
  @State myanalyse:Array<myfavorite>=[]
  //最终需要定义显示结算值的变量
  @State sum_analsye:number=0
  //调用鸿蒙页面生命周期中，在build方法之前执行的方法
 /* aboutToAppear(){
    *//*let mysize=mydata.length
    for(let i=0;i<mysize;i++){
      //除了商品数量添加数组外
      this.mysum.push(1)
    }*//*
  }*/
  build() {
    //两个List滚动框是横向排列
    Column() {
      //把MyHeader加上
      MyHeader({
        mytitle:"收藏车",
        myboolean:true
      })
      //右边是具体商品的List，onScrollIndex就是滚动发生的事件
      List() {
        //第一重遍历作用是查看商品中有多少分类
        //第一重中的item是分类，有4个goodlist
        ForEach(this.mymockdata, (good_item: myfavorite,index:number) => {
              ListItem() {
              Row() {
                //每一个窗口的前面是一个单选框
                Checkbox()
                  .width(20)
                  .height(20)
                  .shape(CheckBoxShape.ROUNDED_SQUARE)
                  .onChange((value)=>{
                    //这个value判断一下当前的选择状态
                    //如果是true，原来数组中没有商品，就把商品加进去
                    //如果是false，数组中商品还需要减出去
                    if(value==true){
                      //当myanalyse找点击商品，没有值为-1
                      if(this.myanalyse.indexOf(good_item)==-1){
                        this.myanalyse.push(good_item)
                      }
                    }else{
                      //当前商品在列表中存在
                      if (this.myanalyse.indexOf(good_item)!=-1) {
                        //找到商品的位置
                        let newindex:number=this.myanalyse.indexOf(good_item)
                        //找到后，数组的删除方法是splice
                        this.myanalyse.splice(newindex,1)
                        //删除后还需把价格还原
                        if(good_item.category==1){
                          this.sum_analsye-=parseInt(this.mymockdata[index]["mysum"])*1
                        }else {
                          this.sum_analsye-=parseInt(this.mymockdata[index]["mysum"])*good_item.total
                        }
                      }
                    }
                    //改变完true和false的状态后就要进行统计,增强for(类型 子项:数组)
                    //鸿蒙next中增强for: let 子项循环变量 of 数组
                    for(let mynewcar of this.myanalyse) {
                      if (mynewcar == this.mymockdata[index]) {
                        if (mynewcar.category == 1) {
                          //捐款，每个商品1次1元
                          console.info("----------------" + this.mymockdata["mysum"][index])
                          this.sum_analsye += parseInt(this.mymockdata[index]["mysum"]+"") * 1
                        } else {
                          //其他按实际价格来计算
                          this.sum_analsye += parseInt(this.mymockdata[index]["mysum"]+"") * mynewcar.total
                        }
                        console.info(this.sum_analsye + "")
                      }
                    }
                  })
                //这里图片链接是app.media.pic，所以加上一个索引的值
                //索引的换算方法外层索引*10+里面索引值
                Image($r(good_item.link ))
                  .width(120)
                Flex({
                  direction: FlexDirection.Column,
                  justifyContent: FlexAlign.Center,
                  alignItems: ItemAlign.Center
                }) {
                  Text(good_item.name)
                    .fontSize(13)
                    .margin({ bottom: 5 })
                  //如果价格是数值型，必须加双引号
                  Text(good_item.total + " 元")
                    .fontSize(20)
                    .margin({ bottom: 5 })
                    .fontColor(Color.Red)
                  Text(good_item.myobject)
                    .fontSize(13)
                    .margin({ bottom: 5 })
                  Text(good_item.person)
                    .fontSize(13)
                    .margin({bottom:10})
                    .fontColor(Color.Brown)
                  Row(){
                    Button("+")
                      .margin({right:10})
                      .fontSize(15)
                      .height(40)
                      .onClick(()=>{
                        let mysimplesum:number=parseInt(this.mymockdata[index]["mysum"])
                        mysimplesum++
                        this.mymockdata[index]["mysum"]=mysimplesum+""
                        console.info("qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq")
                        console.info(mysimplesum+"")
                        console.info(this.mymockdata[index]["mysum"]+"")
                        //遍历数组，进行统计运算
                        for(let mynewcar of this.myanalyse) {
                          if (mynewcar == this.mymockdata[index]) {
                            if (mynewcar.category == 1) {
                              this.sum_analsye += 1
                            } else {
                              this.sum_analsye += mynewcar.total
                            }
                          }

                          console.info(this.sum_analsye+"")
                        }
                      })
                    TextInput({text:this.mymockdata[index]["mysum"]+""})
                      .fontSize(15)
                      .height(40)
                      .width(80)
                    Button("-")
                      .margin({left:10})
                      .height(40)
                      .fontSize(15)
                      .onClick(()=>{
                        let mysimple:number=parseInt(this.mymockdata[index]["mysum"])
                        mysimple--
                        this.mymockdata[index]["mysum"]=mysimple+""
                        console.info("ppppppppppppppppppppppppppppppppppppppppp")
                        console.info(mysimple+"")
                        console.info(this.mymockdata[index]["mysum"]+"")
                        //这里还需要对选中的商品进行核算
                        //把判断逻辑提前
                        for(let mynewcar of this.myanalyse) {
                          if (mynewcar == this.mymockdata[index]) {
                            if (mynewcar.category == 1) {
                              //减完1之后，如果不为0则做减1操作
                              if (this.mymockdata[index]["mysum"] != "0") {
                                this.sum_analsye -= 1
                              }

                            } else {
                              //减完1之后，如果不为0则做减1操作
                              if (this.mymockdata[index]["mysum"] != "0") {
                                this.sum_analsye -= mynewcar.total
                              }

                            }
                            console.info(this.sum_analsye + "")
                          }
                        }
                        this.mymockdata[index]["mysum"]=
                          parseInt(this.mymockdata[index]["mysum"])<1?"1"
                            :this.mymockdata[index]["mysum"]
                      })

                  }
                }
                .margin({ left: 10 })
              }
              .width("100%")
              .height(140)
              .margin({ left: 5 ,top:20,bottom:20})
              .border({
                width: { bottom: 3 }, color: { bottom: Color.Brown },
                style: { bottom: BorderStyle.Solid }
              })
            }
            .width("100%")
        })
      }
      .width("100%")
      .height(630)
      //在List下面的统计购物车内数值的布局
      Row() {
        Row() {
          Text("合计："+this.sum_analsye+"元")
            .fontSize(30)
            .fontColor(Color.White)
            .width("70%")
          Button("结算")
            .fontSize(20)
            .width("30%")
            .height(50)
            .backgroundColor(Color.Red)
            .onClick(() => {
              this.mypaydialog.open()
            })
        }
        .width("100%")
        .height(50)
        .backgroundColor(Color.Brown)
      }
      .width("100%")
    }
  }
}