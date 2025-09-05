import { router } from "@kit.ArkUI"

@Entry
@Component
struct start{
  build() {
    //Swiper组件就是启动页轮播的实现
    Swiper(){
      //这Swiper轮播页面中插入两个图片，这里启动页中有两个图片
      Image($r("app.media.start1"))
        .width("100%")
        .height("100%")
      Image($r("app.media.start2"))
        .width("100%")
        .height("100%")
        .onClick(()=>{
          //这里也需要导入router模块
          router.pushUrl({
            url:"pages/login"
          })
        })
      }
      .width("100%")
      .height("100%")
    }
  }
