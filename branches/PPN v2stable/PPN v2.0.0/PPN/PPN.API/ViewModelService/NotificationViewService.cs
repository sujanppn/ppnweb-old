using System;
using System.Collections.Generic;
using Elmah;
using Microsoft.AspNet.SignalR;
using Microsoft.AspNet.SignalR.Hubs;
using PPN.Service.Notification;

namespace PPN.API.ViewModelService
{
    public interface INotificationViewService
    {
        void PushToClients(string[] userNames);
        void PushToClientsWithCount(Dictionary<string, int> model);

        //void PushToClientWithData(string client, object model);
        void PushNotification(int messageFrom, int? messageTo, int[] receivers, string messageCategory, string shortMessage, string messageDetail, DateTime? emailOn, string msgFromType, string msgToType, string url, string messageDetailMobile=null, string module =null, string action = null);
    }

    public interface ICommonNotificationViewService
    {
        void PushToClientWithData(string client, object model);
    }

    public interface IInvitationNotifyViewService
    {
        void PushInvitationsToClientsWithCount(Dictionary<string, int> model);
    }

    public interface IMessageNotifyViewService
    {
        void PushPrivateMessageNotificationToClientsWithCount(Dictionary<string, int> model);
    }

    public class NotificationViewService<THub>:INotificationViewService where THub: IHub
    {
       
        private readonly INoticeReceiverService _noticeReceiverService;

        readonly Lazy<IHubContext> hub = new Lazy<IHubContext>(() => GlobalHost.ConnectionManager.GetHubContext<THub>());

        protected IHubContext Hub
        {
            get { return hub.Value; }
        }

        public NotificationViewService(INoticeReceiverService noticeReceiverService)
        {
            _noticeReceiverService = noticeReceiverService;
        }
        public void PushToClients(string[] userNames)
        {
            foreach (var item in userNames)
            {
                var subscribed = Hub.Clients.Group(item);
                // client-side js function = UpdateNotificationCount
                var nCount = _noticeReceiverService.GetUnreadNotificationCount(item);
                subscribed.UpdateNotificationCount(nCount);
            }
        }
        public void PushToClientsWithCount(Dictionary<string,int> model)
        {
            foreach (var item in model)
            {
                var subscribed = Hub.Clients.Group(item.Key);
                // client-side js function = UpdateNotificationCount
                var nCount = item.Value;
                 subscribed.UpdateNotificationCount(nCount);
            }
        }

        public void PushNotification(int messageFrom, int? messageTo, int[] receivers, string messageCategory, string shortMessage, string messageDetail, DateTime? emailOn, string msgFromType, string msgToType, string url, string messageDetailMobile = null, string module = null, string action = null)
        {
            if (messageDetailMobile == null)
                messageDetailMobile = messageDetail;
            var notifReceivers = receivers == null? string.Empty: string.Join(",", receivers);
            string msgType = "", msgText = "";
            var userWithCounts = _noticeReceiverService.AddNotification(messageFrom, messageTo, notifReceivers, messageCategory, shortMessage, messageDetail, emailOn, msgFromType, msgToType, url, messageDetailMobile, module, action, ref msgType, ref msgText);
            if (msgType != "OK")
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception(msgText));
            }
            PushToClientsWithCount(userWithCounts);
        }
    }

    public class CommonNotificationViewService<THub> : ICommonNotificationViewService where THub : IHub
    {
        Lazy<IHubContext> hub = new Lazy<IHubContext>(() => GlobalHost.ConnectionManager.GetHubContext<THub>());

        protected IHubContext Hub
        {
            get { return hub.Value; }
        }
        public void PushToClientWithData(string client,object model)
        {

            var subscribed = Hub.Clients.Group(client);
            subscribed.UpdateCommonNotification(model);
            
        }
    }


    public class InvitationNotifyViewService<THub> : IInvitationNotifyViewService where THub : IHub
    {
        Lazy<IHubContext> hub = new Lazy<IHubContext>(() => GlobalHost.ConnectionManager.GetHubContext<THub>());
        protected IHubContext Hub
        {
            get { return hub.Value; }
        }
        public void PushInvitationsToClientsWithCount(Dictionary<string, int> model)
        {
            foreach (var item in model)
            {
                var subscribed = Hub.Clients.Group(item.Key);
                // client-side js function = UpdateNotificationCount
                var nCount = item.Value;
                subscribed.UpdateInvitationCount(nCount);
            }
        }
    }

    public class MessageNotifyViewService<THub> : IMessageNotifyViewService where THub : IHub
    {
        Lazy<IHubContext> hub = new Lazy<IHubContext>(() => GlobalHost.ConnectionManager.GetHubContext<THub>());
        protected IHubContext Hub
        {
            get { return hub.Value; }
        }
       public void PushPrivateMessageNotificationToClientsWithCount(Dictionary<string, int> model)
        {
            foreach (var item in model)
            {
                var subscribed = Hub.Clients.Group(item.Key);
                // client-side js function = UpdatePrivateMessageNotificationCount
                var nCount = item.Value;
                subscribed.UpdatePrivateMessageNotificationCount(nCount);
            }
        }
    }
}