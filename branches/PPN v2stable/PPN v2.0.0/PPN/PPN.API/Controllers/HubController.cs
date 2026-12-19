using Microsoft.AspNet.SignalR;
using Microsoft.AspNet.SignalR.Hubs;
using PPN.Entities.Models.Notification;
using PPN.Service.Message;
using PPN.Service.Notification;
using Repository.Pattern.UnitOfWork;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Web.Http;

namespace PPN.API.Controllers
{
    public abstract class HubController<THub> : ApiController
        where THub : IHub
    {
        private readonly IUnitOfWorkAsync _unitOfWorkAsync;
        private readonly INotificationService _notificationService;
        private readonly INoticeReceiverService _noticeReceiverService;
        private readonly IMessageService _messageService;
        Lazy<IHubContext> hub = new Lazy<IHubContext>(() => GlobalHost.ConnectionManager.GetHubContext<THub>());

        protected IHubContext Hub
        {
            get { return hub.Value; }
        }

        //public HubController()
        //{ }
        public HubController(INoticeReceiverService noticeReceiverService, IUnitOfWorkAsync unitOfWorkAsync, INotificationService notificationService)
        {
            _unitOfWorkAsync = unitOfWorkAsync;
            _notificationService = notificationService;
            _noticeReceiverService = noticeReceiverService;
        }

        public HubController(INoticeReceiverService noticeReceiverService, IUnitOfWorkAsync unitOfWorkAsync, INotificationService notificationService, IMessageService messageService)
        {
            _unitOfWorkAsync = unitOfWorkAsync;
            _notificationService = notificationService;
            _noticeReceiverService = noticeReceiverService;
            _messageService = messageService;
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
        public void PushPrivateMessageNotificationToClientsWithCount(Dictionary<string, int> model)
        {
            foreach (var item in model)
            {
                var subscribed = Hub.Clients.Group(item.Key);
                // client-side js function = UpdateNotificationCount
                var nCount = item.Value;
                subscribed.UpdatePrivateMessageNotificationCount(nCount);
            }
        }


        //public void PushNotification(int messageFrom, int? messageTo, int[] receivers, string messageCategory, string shortMessage, string messageDetail, DateTime? emailOn, string msgFromType, string msgToType, string url)
        //{
        //    var notif = new Notification()
        //    {
        //        CreatedDate = DateTime.UtcNow,
        //        EmailOn = emailOn,
        //        FromType = msgFromType,
        //        MessageCategory = messageCategory,
        //        MessageDetail = messageDetail,
        //        MessageFrom = messageFrom,
        //        MessageTo = messageTo,
        //        //NotificationId = model.NotificationId,
        //        ShortMessage = shortMessage,
        //        ToType = msgToType,
        //        URL = url
        //    };
        //    _notificationService.Insert(notif);
        //    _unitOfWorkAsync.SaveChanges();

        //    foreach (var item in receivers)
        //    {
        //        var receiver = new NoticeReceiver()
        //        {
        //            NotificationId = notif.NotificationId,
        //            ReadOn = null,
        //            UserId = item
        //        };
        //        _noticeReceiverService.Insert(receiver);
        //    }
        //    _unitOfWorkAsync.SaveChanges();
            
        //    var userWithCounts = _noticeReceiverService.GetNotificationCountForIds(receivers);
        //    this.PushToClientsWithCount(userWithCounts);
        //}
    }
}
