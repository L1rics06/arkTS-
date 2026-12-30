import axios, { AxiosRequestConfig, AxiosResponse, CancelTokenSource, FormData } from "@ohos/axios";


import { fileIo } from "@kit.CoreFileKit";


// 定义接口返回数据结构
export interface ResponseDao<T> {
  success: boolean;
  message: string | null;
  code: string;
  data: T;
}

// 用户信息接口
export interface IUserInfo {
  phone: string;
  id: string;
  email: string;
  nickname: string;
  gender: number;
  avatar: string;
  background?: string;
  birthday?: string;
  introduction?: string;
  createTime?: string;
  updateTime?: string;
}

// 用户信息请求（与上面的不一样是因为写的时间不一样 没时间统一接口了）
interface UserInfo {
  favoriteCount: number;
  groupCount: number;
  friendCount: number;
  createTime: string;
  isDeleted: boolean | null;
  updateTime: string | null;
  id: string;
  email: string;
  nickname: string;
  avatar: string;
  gender: number;
  password: string | null;
  background: string;
  birthday: string;
  introduction: string;
  isActivated: boolean | null;
}

// 登录信息接口
export interface LoginInfo {
  email: string;
  password: string;
}

// 登录返回数据结构
export interface IUserDao {
  userInfo: IUserInfo;
  token: string;
}

// 注册信息接口
export interface RegisterInfo {
  email: string;
  nickname: string;
  gender: string;
  password1: string;
  password2: string;
  avatar:string
}

// 用户ID接口
export interface UserIdParam {
  id: string;
}

// 头像上传返回数据
export interface AvatarResponse {
  compressUrl: string;
  url: string;
}

// 头像上传文件项
export interface UploadFileItem {
  filename: string;
  type: string;
  uri: string;
}

// 好友列表项
export interface FriendItem {
  friend_id: string;
  update_time: string;
  unread: number;
  notation: string;
  is_hidden: boolean;
  session_id: string;
  last_message: string;
  id: number;
  avatar: string;
}

// 用户列表项
export interface UserItem {
  id: string;
  email: string;
  nickname: string;
  avatar: string;
  isDeleted: boolean;
  createTime: string;
  updateTime: string;
}

// 用户列表响应
export interface UserListResponse {
  userList: UserItem[];
  groupList?: GroupItem[];
}

// 通知列表项
export interface NoticeItem {
  id: string;
  senderId: string;
  receiverId: string;
  createTime: string;
  updateTime: string;
  isRead: boolean;
  information: string;
  type: string;
}

// 通知列表响应
export interface NoticeListResponse {
  noticeList: NoticeItem[];
  count: number;
}

// 消息列表项
export interface MessageItem {
  id: string;
  senderId: string;
  receiverId: string;
  sessionId: string;
  content: string;
  messageType: string;
  sendTime: string;
  createTime: string;
  updateTime: string;
  isWithdrawn: number;
  readTime?: string;
}

// 分页信息
export interface PageInfo {
  total: string;
  current: string;
  hitCount: boolean;
  size: string;
  optimizeCountSql: boolean;
  records: MessageItem[];
  //orders: any[]; // 文档中未定义具体结构
  isSearchCount: boolean;
}

// 消息列表响应
export interface MessageListResponse {
  pageInfo: PageInfo;
  sessionId: string;
}

// 群聊列表项
export interface GroupItem {
  id: number;
  group_id: string;
  member_id: string;
  name: string;
  avatar: string;
  last_message: string;
  unread: number;
  create_time: string;
  update_time: string;
}

// 好友列表请求参数
export interface FriendListParams {
  myId: string;
}

// 用户搜索请求参数
export interface UserSearchParams {
  keyword: string;
}

// 通知列表请求参数
export interface NoticeListParams {
  id: string;
}

// 清空未读请求参数
export interface ClearUnreadParams {
  myId: string;
  friendId: string;
}

// 聊天消息请求参数
export interface ChatMessagesParams {
  sessionId: string;
  pageNum: number;
  pageSize: number;
}

// 群聊列表请求参数
export interface GroupListParams {
  id: string;
}

export interface RegisterResult {
  registerResult: ResponseDao<string>;
  avatarResult?: ResponseDao<AvatarUploadResult>;
}



interface AuthHeader {
  Authorization: string;
}

export interface AvatarUploadResult {
  compressUrl: string;
  url: string;
}
// 基础URL配置
const BASE_URL = "http://47.109.74.84:9999";
let authToken: string = "";

// 自定义FormData实现


// 网络请求工具类

export class NetworkUtil {
  // 设置认证Token
  static setAuthToken(token: string): void {
    authToken = token;
  }

  // 获取认证头
  static getAuthHeader(): AuthHeader | Record<string, never> {
    return authToken ? { Authorization: `Bearer ${authToken}` } : {};
  }
  // 合并请求头
  static mergeHeaders(contentType: string): Record<string, string> {
    const headers: Record<string, string> = {
       "Content-Type": contentType,
      "token": authToken
    };

    const authHeader = NetworkUtil.getAuthHeader();
    if (authHeader.Authorization) {
      headers.Authorization = authHeader.Authorization;
    }

    return headers;
  }

  // 用户登录
  static async requestLogin(user: LoginInfo): Promise<ResponseDao<IUserDao>> {
    try {
      const response: AxiosResponse<ResponseDao<IUserDao>> = await axios.post(
        `${BASE_URL}/ddchat/index/login`,
        user,
        {
          headers: NetworkUtil.mergeHeaders("application/json")
        }
      );

      if (response.data.code === "S1") {
        NetworkUtil.setAuthToken(response.data.data.token);
      }
      return response.data;
    } catch (error) {
      console.error("Login error:", JSON.stringify(error));
      throw new Error(`Login failed: ${JSON.stringify(error)}`);
    }
  }

  // 用户注册
  static async requestRegister(
    user: RegisterInfo,
    avatarFile: string,
  ): Promise<RegisterResult> {

    let registerResult: ResponseDao<string>;
    try {
      const response: AxiosResponse<ResponseDao<string>> = await axios.post(
        `${BASE_URL}/ddchat/index/register`,
        user,
        {
          headers: NetworkUtil.mergeHeaders('application/json'),
        }
      );
      registerResult = response.data;
    } catch (error) {
      console.error('Register error:', JSON.stringify(error));
      throw new Error(`Registration failed: ${JSON.stringify(error)}`);
    }
    const file: fileIo.File = await fileIo.open(avatarFile, fileIo.OpenMode.READ_ONLY);
    let avatarName: string;
    try {
      avatarName = file.name;
      const filePath: string = getContext().cacheDir + '/' + avatarName;
      await fileIo.copyFile(file.fd, filePath);
    } finally {
      await fileIo.close(file);
    }

    const userId = registerResult.data;
    const formData = new FormData();

    formData.append('userId', userId+'');
    formData.append('image', `internal://cache/${avatarName}`);

    axios({
      method: 'POST',
      url: `${BASE_URL}/ddchat/image/uploadAvatar`,
      data: formData,
      headers:{
        'Content-Type': 'multipart/form-data'
      },
      context:null
    }).then((res:AxiosResponse<ResponseDao<AvatarUploadResult>>)=>{
        console.log("respond:"+JSON.stringify(res))
        const data:ResponseDao<AvatarUploadResult> = res.data;
        if(data.code === "S1"){
          console.log('头像上传成功')
        }
    })
    return {
      registerResult,
    };
  }



  //
  static async requestUserInfo(userId: string): Promise<ResponseDao<UserInfo>> {
    try {
      const formData = new FormData();
      formData.append('id', userId);

      const config: AxiosRequestConfig = {
        method: "POST",
        url: `${BASE_URL}/ddchat/image/uploadAvatar`,
        data: formData,
        headers: NetworkUtil.mergeHeaders("multipart/form-data"),
      };

      const response: AxiosResponse<ResponseDao<UserInfo>> = await axios(config);
      const responseData: ResponseDao<UserInfo> = response.data;
      console.log('用户信息响应:', responseData);

      if (responseData.code === "S1") {
        return responseData;
      } else {
        throw new Error(responseData.message || "获取用户信息失败");
      }
    } catch (error) {
      if (axios.isCancel(error)) {
        console.warn("请求已取消:", error.message);
        throw new Error("请求取消");
      }
      console.error("获取用户信息异常:", error);
      throw new Error(`获取用户信息失败: ${error instanceof Error ? error.message : "未知错误"}`);
    }
  }



  // 上传头像
  static async uploadAvatar(userId: string, fileUri: string): Promise<ResponseDao<AvatarResponse>> {
    try {

      const formData = new FormData();

      // 添加用户ID
      formData.append("userId", userId +'');

      // 添加图片文件
      const file: UploadFileItem = {
        filename: `avatar_${Date.now()}.png`,
        type: 'image/png',
        uri: fileUri
      };
      formData.append("image", file);

      const response: AxiosResponse<ResponseDao<AvatarResponse>> = await   axios({
        method: "POST",
        url: `${BASE_URL}/ddchat/image/uploadAvatar`,
        data: formData,
        headers: {
          token: NetworkUtil.getAuthToken()
        }
      })
      return response.data;
    } catch (error) {
      console.error("Upload avatar error:", JSON.stringify(error));
      throw new Error(`Avatar upload failed: ${JSON.stringify(error)}`);
    }
  }

  // 获取好友列表

  static getFriendList(myId: string): Promise<ResponseDao<FriendItem[]>> {
    // 获取当前token
    const token = NetworkUtil.getAuthToken();

    // 确保token存在
    if (!token) {
      console.error("未找到认证token，请先登录");
      return Promise.reject("未找到认证token，请先登录");
    }

    const params: FriendListParams = { myId };

    return new Promise((resolve, reject) => {
      axios({
        method: "POST",
        url: `${BASE_URL}/ddchat/friend/getList`,
        data: params,
        headers: {
          token: token
        }
      })
        .then((res: AxiosResponse<ResponseDao<FriendItem[]>>) => {
          console.log('获取好友列表响应:', JSON.stringify(res));

          const responseData = res.data;

          if (responseData.code === "S1") {
            console.log("成功获取好友列表");
            resolve(responseData);
          } else {
            console.error("获取好友列表失败:", responseData.message);
            reject(responseData.message || "未知错误");
          }
        })
        .catch((error: Error) => {
          let errorMessage = "未知错误";

          if (error instanceof Error) {
            errorMessage = error.message;
          }

          console.error("获取好友列表错误:", errorMessage);
          reject(`网络请求失败: ${errorMessage}`);
        });
    });
  }

  // 搜索用户
  static async searchUsers(keyword: string = ""): Promise<ResponseDao<UserListResponse>> {
    try {
      const params: UserSearchParams = { keyword };

      const response: AxiosResponse<ResponseDao<UserListResponse>> = await axios.post(
        `${BASE_URL}/ddchat/user/search`,
        params,
        {
          headers: NetworkUtil.mergeHeaders("application/json")
        }
      );
      return response.data;
    } catch (error) {
      console.error("Search users error:", JSON.stringify(error));
      throw new Error(`User search failed: ${JSON.stringify(error)}`);
    }
  }

  // 获取通知列表
  static async getNoticeList(userId: string): Promise<ResponseDao<NoticeListResponse>> {
    try {
      const params: NoticeListParams = { id: userId };

      const response: AxiosResponse<ResponseDao<NoticeListResponse>> = await axios.post(
        `${BASE_URL}/ddchat/notice/getList`,
        params,
        {
          headers: NetworkUtil.mergeHeaders("application/json")
        }
      );
      return response.data;
    } catch (error) {
      console.error("Get notice list error:", JSON.stringify(error));
      throw new Error(`Failed to get notice list: ${JSON.stringify(error)}`);
    }
  }

  // 清空未读消息
  static async clearUnread(myId: string, friendId: string): Promise<ResponseDao<null>> {
    try {
      const params: ClearUnreadParams = { myId, friendId };

      const response: AxiosResponse<ResponseDao<null>> = await axios.post(
        `${BASE_URL}/ddchat/friend/clearUnread`,
        params,
        {
          headers: NetworkUtil.mergeHeaders("application/json")
        }
      );
      return response.data;
    } catch (error) {
      console.error("Clear unread error:", JSON.stringify(error));
      throw new Error(`Failed to clear unread messages: ${JSON.stringify(error)}`);
    }
  }

  // 获取聊天消息
  static async getChatMessages(
    sessionId: string,
    pageNum: number = 1,
    pageSize: number = 20
  ): Promise<ResponseDao<MessageListResponse>> {
    try {
      const params: ChatMessagesParams = { sessionId, pageNum, pageSize };

      const response: AxiosResponse<ResponseDao<MessageListResponse>> = await axios.post(
        `${BASE_URL}/ddchat/message/person`,
        params,
        {
          headers: NetworkUtil.mergeHeaders("application/json")
        }
      );
      return response.data;
    } catch (error) {
      console.error("Get chat messages error:", JSON.stringify(error));
      throw new Error(`Failed to get chat messages: ${JSON.stringify(error)}`);
    }
  }

  // 获取群聊列表
  static async getGroupList(userId: string): Promise<ResponseDao<GroupItem[]>> {
    try {
      const params: GroupListParams = { id: userId };

      const response: AxiosResponse<ResponseDao<GroupItem[]>> = await axios.post(
        `${BASE_URL}/ddchat/group/getList`,
        params,
        {
          headers: NetworkUtil.mergeHeaders("application/json")
        }
      );
      return response.data;
    } catch (error) {
      console.error("Get group list error:", JSON.stringify(error));
      throw new Error(`Failed to get group list: ${JSON.stringify(error)}`);
    }
  }

  // 添加获取token的方法
  private static getAuthToken(): string {
    return authToken;
  }
}