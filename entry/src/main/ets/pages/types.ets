export interface Comment {
  user: string;
  text: string;
  time: string;
}
export interface Post {
  id: number;
  userName: string;
  avatar: Resource;
  text: string;
  images: Resource[];
  video?: Resource | null;
  time: string;
  likes: number;
  comments: Comment[];
  hasLiked: boolean;
}