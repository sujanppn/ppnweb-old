using Microsoft.AspNet.SignalR;
using PPN.API.ViewModel.Chat;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace PPN.API.Providers
{
    [Authorize]
    public class ChatHub : Hub
    {
        public static List<ActiveChatUserModel> ActiveChatUsers = new List<ActiveChatUserModel>();

        public ChatHub () {}
        public override Task OnConnected()
        {
            //string user = Thread.CurrentPrincipal.Identity.Name;
            string user = Context.User.Identity.Name;

            var id = Context.ConnectionId;
            if (!ActiveChatUsers.Any(x => x.UserName == user))
            {
                var userImg = "";
                var logintime = DateTime.UtcNow;
                var chatUserModel = new ActiveChatUserModel {
                    UserFullName = "",
                    UserName = user,
                    UserImage = userImg,
                    LoginTime = logintime,
                    Connection = new List<string> { id }
                };
                ActiveChatUsers.Add(chatUserModel);
                // send to caller
                //Clients.Caller.onConnected(id, chatUserModel.UserId, ActiveChatUsers, CurrentMessage);
                // send to all except caller client
                //Clients.AllExcept(id).onNewUserConnected(id, userName, UserImg, logintime);
            }
            else
            {
                var index = ActiveChatUsers.FindIndex(x => x.UserName == user);
                if (ActiveChatUsers[index].UserName == user)
                {
                    ActiveChatUsers[index].Connection.Add(id);
                }
            }

            //LogWriter.WriteLogToFile("ChatConnections.txt", string.Join(", ", ChatHub.ActiveChatUsers.Select(x => x.UserName + "_" + x.Connection.Count()).ToList()) + " -- Count = " + ActiveChatUsers.Count().ToString());

            return base.OnConnected();
        }


        //public async Task<bool> Subscribe(string userFullName)
        //{
        //    var id = Context.ConnectionId;
        //    var user =  Thread.CurrentPrincipal.Identity.Name;
        //    if (!ActiveChatUsers.Any(x => x.UserName == user))
        //    {
        //        var userImg = "";
        //        var logintime = DateTime.UtcNow;
        //        var chatUserModel = new ActiveChatUserModel {
        //            UserFullName = userFullName,
        //            UserName = user,
        //            UserImage = userImg,
        //            LoginTime = logintime,
        //            Connection = new List<string> { id }
        //        };
        //        ActiveChatUsers.Add(chatUserModel);
        //        // send to caller
        //        //Clients.Caller.onConnected(id, chatUserModel.UserId, ActiveChatUsers, CurrentMessage);
        //        // send to all except caller client
        //        //Clients.AllExcept(id).onNewUserConnected(id, userName, UserImg, logintime);
        //    }
        //    else
        //    {
        //        var index = ActiveChatUsers.FindIndex(x => x.UserName == user);
        //        if (ActiveChatUsers[index].UserName == user)
        //        {
        //            ActiveChatUsers[index].Connection.Add(id);
        //        }
        //    }
        //    if(!string.IsNullOrEmpty(user))
        //    return true;
        //    return false;
            
        //}
        
        public override Task OnDisconnected(bool stopCalled)
        {
            var id = Context.ConnectionId;
            var user = ActiveChatUsers.Where(x => x.Connection.Contains(id)).FirstOrDefault();

            if (user != null)
            {
                if (user.Connection.Count() > 1)
                {
                    var idx = ActiveChatUsers.IndexOf(user);
                    ActiveChatUsers[idx].Connection.Remove(id);
                }
                else
                    ActiveChatUsers.Remove(user);

                Clients.All.onUserDisconnected(id, user);

            }
        
            return base.OnDisconnected(stopCalled);
        }
    }


    public class NotificationHub : Hub
    {
        //private readonly INoticeReceiverService _noticeReceiverService;
        public NotificationHub()
        {
            //_noticeReceiverService = noticeReceiverService;
        }
        public void Subscribe(string userId)
        {
            Groups.Add(Context.ConnectionId, userId);
            //var userwithCount = _noticeReceiverService.GetNotificationCountForNames(new string[] { userId });
            //if (userwithCount != null)
            //{
            //    return userwithCount[userId];
            //}
            //return 0;
        }

        public void Unsubscribe(string userId)
        {
            Groups.Remove(Context.ConnectionId, userId);
        }
    }

    public class InvitationHub : Hub
    {
        public InvitationHub()
        {
        }
        public void Subscribe(string userId)
        {
            Groups.Add(Context.ConnectionId, userId);
        }

        public void Unsubscribe(string userId)
        {
            Groups.Remove(Context.ConnectionId, userId);
        }
    }
    public class CommonHub : Hub
    {
        public CommonHub()
        {
        }
        public void Subscribe(string userId)
        {
            Groups.Add(Context.ConnectionId, userId);
        }

        public void Unsubscribe(string userId)
        {
            Groups.Remove(Context.ConnectionId, userId);
        }
    }
    public class MessageHub : Hub
    {
        public MessageHub()
        {
        }
        public void Subscribe(string userId)
        {
            Groups.Add(Context.ConnectionId, userId);
        }

        public void Unsubscribe(string userId)
        {
            Groups.Remove(Context.ConnectionId, userId);
        }
    }
}