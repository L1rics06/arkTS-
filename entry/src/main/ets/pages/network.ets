import axios, { AxiosResponse } from "@ohos/axios";


export interface ResponseDao<T> {
  success: boolean;
  message: string;
  code: string;
  data: T;
}
export interface IUserInfo {
  id: string; // 用户id
  email: string; // 邮箱
  nickname: string; // 昵称
  gender: number; // 性别
  avatar: string; // 头像
  createdAt?: string;
  introduction?: string;
  birthday?: string;
}

export interface loginInfo{
  email:string;
  password:string;
}

export interface IUserDao {
  userInfo: IUserInfo;
  token: string;
}

export interface registerInfo{
  email:string;
  nickname:string;
  gender:string;
  password1:string;
  password2:string;
}

export interface userId{
  id:string;
}


@Entry
@Component

export struct network {


  requestLogin(user:loginInfo){
    axios({
      method:"POST",
      url:"http://47.109.74.84:9999/ddchat/index/login",
      data:user
    }).then((res: AxiosResponse<ResponseDao<IUserDao>>)=>{
      console.log(JSON.stringify(res))
      const data:ResponseDao<IUserDao> = res.data
      if(data.code == "S1"){
        console.log("login success")

        console.log(data.data.userInfo.nickname)
      }
    })
  }

  requestRegister(user:registerInfo){
    axios({
      method:"POST",
      url:"http://47.109.74.84:9999/ddchat/index/register",
      data:user
    }).then((res: AxiosResponse<ResponseDao<IUserDao>>)=>{
      console.log(JSON.stringify(res))
      const data:ResponseDao<IUserDao> = res.data
      if(data.code == "S1"){
        console.log("register success")

      }
    })
  }

  requestInfo(user:userId){
    axios({
      method:"POST",
      url:"http://47.109.74.84:9999/ddchat/index/getUserInfo",
      data:user
    }).then((res: AxiosResponse<ResponseDao<IUserInfo>>)=>{
      console.log(JSON.stringify(res))
      const data:ResponseDao<IUserInfo> = res.data
      if(data.code == "S1"){
        console.log("info get success")
      }
    })
  }

  uploadAvatar(){

  }





  build() {

  }
}