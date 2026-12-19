using Elmah;
using Microsoft.AspNet.SignalR;
using Microsoft.AspNet.SignalR.Hubs;
using Newtonsoft.Json.Linq;
using PPN.API.Helper;
using PPN.API.Providers;
using PPN.API.ViewModel;
using PPN.API.ViewModel.Chat;
using PPN.Entities.StoredProcedures.Models.Chat;
using PPN.Service.Chat;
using PPN.Service.Organization;
using PPN.Service.Scheduler;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using System.Web.Configuration;

namespace PPN.API.ViewModelService.Chat
{
    public interface IChatViewModelService
    {
        Task<CommonResponseModel> SaveChat(ChatUpdateInputViewModel model);
        //Task<CommonResponseModel> GetRecentChat(string messageType);
        Task<CommonResponseModel> ChatGroupCreate(ChatGroupCreatetViewModel model);
        CommonResponseModel DeleteChatMessage(ChatDeleteUpdateViewModel model);
        CommonResponseModel ChatLastSeenUpdate(ChatLastSeenUpdateViewModel model);
        CommonResponseModel GroupChatAdminAdd(GroupChatAdminAddViewModel model);
        Task<CommonResponseModel> GroupMemberListGet(int chatId);
        Task<CommonResponseModel> ChatHistroyGet(ChatHistroyGetViewModel model);
        CommonResponseModel ChatGroupMemberDelete(ChatMemberDelete_InputViewModel model);
        CommonResponseModel DeleteChat(int chatId);
        Task<CommonResponseModel> GetChatDetailByGroupIdAsync(Int64 groupId, string groupType);
        Task<CommonResponseModel> GetRecentChat(RecentChatGetViewModel model);
    }
    public class ChatViewModelService<THub> : IChatViewModelService where THub : IHub
    {
        private readonly CustomUserManager _userManager;
        private readonly IChatService _chatService;
        private readonly IOrganizationService _organizationService;
        private readonly IOrgSeasonTeamService _orgSeasonTeamService;
        private readonly IPushNotificationSender _pushNotificationSender;
        private readonly ITaskService _taskService;

        readonly Lazy<IHubContext> hub = new Lazy<IHubContext>(() => GlobalHost.ConnectionManager.GetHubContext<THub>());
        protected IHubContext GetHub()
        {
            return hub.Value;
        }

        public ChatViewModelService(IChatService chatService, IPushNotificationSender pushNotificationSender, IOrganizationService organizationService, IOrgSeasonTeamService orgSeasonTeamService, ITaskService taskService)
        {
            _userManager = Startup.UserManagerFactory();
            _chatService = chatService;
            _pushNotificationSender = pushNotificationSender;
            _organizationService = organizationService;
            _orgSeasonTeamService = orgSeasonTeamService;
            _taskService = taskService;
        }

        private void SendMessageToUser(List<string> userNames, ChatHistroyModel model)
        {
            List<string> c = ChatHub.ActiveChatUsers.Where(x => userNames.Any(n => x.UserName == n)).SelectMany(x => x.Connection).ToList();
            GetHub().Clients.Clients(c).ReceiveMessage(model);
        }
        /// <summary>
        /// 
        /// </summary>
        /// <param name="model"></param>
        /// <returns></returns>
        public async Task<CommonResponseModel> SaveChat(ChatUpdateInputViewModel model)
        {
            var reqUserId = CommonHelper.ReqUserId();

            //model.Message = model.Message + " Active:Users" + string.Join(",", ChatHub.ActiveChatUsers.Select(x => x.UserName + " count:" + x.Connection.Count()).ToList());

            var input = new ChatUpdateInputModel
            {
                ChatId = model.ChatId,
                ChatMemberUserId = model.ChatMemberUserId,
                Message = model.Message,
                MessageType = model.MessageType,
                RequestingUserId = reqUserId
            };
            ChatHistroyModel chatHistroyGetModel;
            try
            {
                var utcNow = DateTime.UtcNow;
                var output = await _chatService.ChatUpdate(input);
                if (output.ChatResponse != null && output.ChatResponse.MsgText == "OK")
                {
                    //push msg to active connections
                    var data = output.ChatMember;
                    var userNames = data.Select(x => x.UserName).ToList();

                    // self user for multiple device case
                    userNames.Add(CommonHelper.ReqUserName());
                    var activeUsers = ChatHub.ActiveChatUsers.Where(x => userNames.Any(n => x.UserName == n)).Select(x => x.UserName).ToList();
                    chatHistroyGetModel = new ChatHistroyModel
                    {
                        RepliedBy = reqUserId,
                        ChatId = output.ChatResponse.ChatId,
                        Message = input.Message,
                        ReplyDate = utcNow,
                        RepliedByFullName = output.ChatResponse.ChatRepliedByName,
                        RepliedUserProfileImage = output.ChatResponse.RepliedUserProfileImage,
                        ChatReplyId = output.ChatResponse.ChatReplyId
                    };


                    this.SendMessageToUser(activeUsers, chatHistroyGetModel);
                    //push notification to devices
                    var customData = new JObject() {
                        { "Module", "Chat"},
                        { "Action", output.ChatResponse.ChatId.ToString() },
                        { "SentBy",output.ChatResponse.ChatRepliedByName??"" },
                        { "SentDate",  utcNow.ToString() }
                    };
                    var msg = input.Message;
                    if (msg.Length > 100)
                    {
                        msg = input.Message.Substring(0, 100).Trim();
                    }
                    _pushNotificationSender.SendNotificationToDevice(data, msg, customData);
                }
                else
                {
                    var errorMsg = CommonHelper.ExceptionMessage();
                    if (output.ChatResponse != null && !string.IsNullOrEmpty(output.ChatResponse.MsgText))
                        errorMsg = output.ChatResponse.MsgText;
                    var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = errorMsg } }, IsError = true };
                    return returndata;
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
                return returndata;
            }

            var outputModel = new CommonResponseModel();
            outputModel.Data = chatHistroyGetModel;
            return outputModel;
        }

        //public async Task<CommonResponseModel> GetRecentChat(string messageType)
        //{
        //    var data = new List<RecentChatModel>();
        //    try
        //    {
        //        data = await _chatService.GetRecentChat(CommonHelper.ReqUserId(), CommonHelper.GetApiRootUrl(), messageType);
        //    }
        //    catch (Exception ex)
        //    {
        //        ErrorSignal.FromCurrentContext().Raise(ex);
        //        var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
        //        return returndata;
        //    }
        //    var outputModel = new CommonResponseModel();
        //    outputModel.Data = data;
        //    return outputModel;

        //}

        public async Task<CommonResponseModel> GetRecentChat(RecentChatGetViewModel model)
        {
            //var data = new List<RecentChatModel>();
            var reqUserId = CommonHelper.ReqUserId();

            if (model == null)
            {
                model = new RecentChatGetViewModel()
                {
                    MsgType = "",
                    PageNumber = 1,
                    PageSize = 50,
                    ShowAll = false
                };
            }

            try
            {
                var modelInput = new RecentChatGet_InputModel()
                {
                    messageType = model.MsgType,
                    PageNumber = model.PageNumber == 0 ? 1 : model.PageNumber,
                    PageSize = model.PageSize == 0 ? 50 : model.PageSize,
                    ShowAll = model.ShowAll,
                    RequestingUserId = CommonHelper.ReqUserId()
                };

                var data = await _chatService.GetRecentChat(modelInput);
                var outputModel = new CommonResponseModel();
                outputModel.Data = data.Item1;
                outputModel.Pagination = data.Item2;
                return outputModel;
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
                return returndata;
            }
        }

        public async Task<CommonResponseModel> ChatGroupCreate(ChatGroupCreatetViewModel model)
        {
            List<int> userIds = new List<int>();

            if (!string.IsNullOrEmpty(model.InvitiesUserIds))
            {
                var tempUserIds = model.InvitiesUserIds.Split(',');
                foreach (var id in tempUserIds)
                {
                    if (!userIds.Contains(int.Parse(id)))
                    {
                        userIds.Add(int.Parse(id));
                    }
                }
            }
            //handle GroupIds
            if (!string.IsNullOrEmpty(model.OrgGroupIds))
            {
                var groupMembers = _organizationService.GetOrgGroupMemberShort(model.OrgGroupIds);
                foreach (var member in groupMembers)
                {
                    if (!userIds.Contains(member.UserId))
                    {
                        userIds.Add(member.UserId);
                    }
                }
            }
            //handle TeamIds
            if (!string.IsNullOrEmpty(model.SeasonTeamIds))
            {
                var seasonTeamMembers = _orgSeasonTeamService.GetSeasonTeamMembers(model.SeasonTeamIds);
                foreach (var member in seasonTeamMembers)
                {
                    if (!userIds.Contains(member.UserId))
                    {
                        userIds.Add(member.UserId);
                    }
                }
            }
            var input = new ChatGroupCreateInputModel
            {
                ChatId = model.ChatId,
                RequestingUserId = CommonHelper.ReqUserId(),
                GroupName = model.GroupName
            };

            //Handle EventMetaId
            if (model.EventMetaId != null && model.EventMetaId > 0)
            {
                //get event signed up invitees and event coaches
                var userList = _taskService.EventAttendeesGetUsers(model.EventMetaId, CommonHelper.ReqUserId());
                input.InvitiesUserIds = string.Join(",", userList.Select(x => x.UserId).ToArray());
                input.GroupType = "E";
                input.GroupId = model.EventMetaId;
            }
            else
            {
                //Check for team and group cases
                if (!string.IsNullOrEmpty(model.OrgGroupIds) && model.OrgGroupIds.Split(',').Select(x => int.Parse(x)).Count() == 1)
                {
                    input.GroupType = "G";
                    input.GroupId = Int64.Parse(model.OrgGroupIds);
                }
                else if (!string.IsNullOrEmpty(model.SeasonTeamIds) && model.SeasonTeamIds.Split(',').Select(x => int.Parse(x)).Count() == 1)
                {
                    input.GroupType = "T";
                    input.GroupId = Int64.Parse(model.SeasonTeamIds);
                }

                input.InvitiesUserIds = string.Join(",", userIds.ToArray());
            }

            var data = new ChatGroupCreateOutputModel();
            try
            {
                data = await _chatService.ChatGroupCreate(input);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
                return returndata;
            }

            var outputModel = new CommonResponseModel();
            outputModel.Data = data;
            return outputModel;

        }

        public CommonResponseModel DeleteChatMessage(ChatDeleteUpdateViewModel model)
        {
            var input = new ChatMessageDelete_SpInputModel
            {
                RequestingUserId = CommonHelper.ReqUserId(),
                ChatReplyId = model.ChatReplyId,
                DeleteForAll = model.DeleteForAll
            };
            try
            {
                _chatService.DeleteChatMessage(ref input);
                if (input.MsgType == "ERROR")
                {
                    var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "ERROR", Value = input.MsgText } }, IsError = true };
                    return returndata;
                }

            }
            catch (Exception ex)
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
                return returndata;
            }

            var outputModel = new CommonResponseModel();
            return outputModel;

        }

        public CommonResponseModel ChatLastSeenUpdate(ChatLastSeenUpdateViewModel model)
        {
            var input = new LastSeenUpdateInputModel
            {
                RequestingUserId = CommonHelper.ReqUserId(),
                ChatId = model.ChatId
            };
            try
            {
                _chatService.ChatLastSeenUpdate(input);
            }
            catch (Exception ex)
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
                return returndata;
            }

            var outputModel = new CommonResponseModel();
            return outputModel;

        }

        public CommonResponseModel GroupChatAdminAdd(GroupChatAdminAddViewModel model)
        {
            var input = new GroupChatAdminAddInputModel
            {
                RequestingUserId = CommonHelper.ReqUserId(),
                ChatId = model.ChatId,
                AdminUserId = model.AdminUserId
            };
            try
            {
                _chatService.GroupChatAdminAdd(input);
            }
            catch (Exception ex)
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
                return returndata;
            }

            var outputModel = new CommonResponseModel();
            return outputModel;

        }

        public async Task<CommonResponseModel> GroupMemberListGet(int chatId)
        {
            var data = new List<GroupMemberListGetModel>();
            try
            {
                data = await _chatService.GroupMemberListGet(chatId, CommonHelper.ReqUserId());

            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
                return returndata;
            }

            var outputModel = new CommonResponseModel();
            outputModel.Data = data;
            return outputModel;

        }

        public async Task<CommonResponseModel> ChatHistroyGet(ChatHistroyGetViewModel model)
        {
            if (model.ChatId == null || model.ChatId <= 0)
                model.ChatId = 0;
            if (model.ChatWithUserId == null || model.ChatWithUserId <= 0)
                model.ChatWithUserId = 0;
            if (model.ChatId == 0 && model.ChatWithUserId == 0)
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "ChatId is not valid" } }, IsError = true };
                return returndata;
            }
            var data = new List<ChatHistroyModel>();
            try
            {
                var inputModel = new ChatHistroyGetInputModel
                {
                    ChatId = model.ChatId ?? 0,
                    ChatWithUserId = model.ChatWithUserId,
                    IsShowAll = model.IsShowAll,
                    RequestingUserId = CommonHelper.ReqUserId(),
                    PageNumber = model.PageNumber ?? 1,
                    PageSize = model.PageSize ?? 20,
                    RootUrl = CommonHelper.GetApiRootUrl()
                };
                data = await _chatService.ChatHistroyGet(inputModel);
                var rootUrl = WebConfigurationManager.AppSettings["ApiURL"];
                foreach (var item in data)
                {
                    if (string.IsNullOrEmpty(item.RepliedUserProfileImage))
                        item.RepliedUserProfileImage = rootUrl + "/UserProfile/defaultuser.jpg";
                }
                //   data = await _chatService.ChatHistroyGet(model.ChatId ?? 0, CommonHelper.ReqUserId(), model.PageNumber ?? 1, model.PageSize ?? 20, model.IsShowAll);

            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
                return returndata;
            }
            var outputModel = new CommonResponseModel
            {
                Data = data
            };
            return outputModel;

        }

        public CommonResponseModel ChatGroupMemberDelete(ChatMemberDelete_InputViewModel model)
        {
            var input = new ChatGroupMemberDelete_SpInputModel
            {
                RequestingUserId = CommonHelper.ReqUserId(),
                ChatId = model.ChatId,
                UserIds = model.UserIds
            };
            try
            {
                _chatService.ChatGroupMemberDelete(ref input);
                if (input.MsgType != "OK")
                {
                    var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "ERROR", Value = input.MsgText } }, IsError = true };
                    return returndata;
                }
            }
            catch (Exception ex)
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
                return returndata;
            }

            var outputModel = new CommonResponseModel();
            return outputModel;

        }

        public CommonResponseModel DeleteChat(int chatId)
        {
            var input = new ChatDelete_SpInputModel
            {
                RequestingUserId = CommonHelper.ReqUserId(),
                ChatId = chatId
            };
            try
            {
                _chatService.DeleteChat(ref input);
                if (input.MsgType == "ERROR")
                {
                    var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "ERROR", Value = input.MsgText } }, IsError = true };
                    return returndata;
                }

            }
            catch (Exception ex)
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
                return returndata;
            }

            var outputModel = new CommonResponseModel();
            return outputModel;

        }

        public async Task<CommonResponseModel> GetChatDetailByGroupIdAsync(Int64 groupId, string groupType)
        {
            var data = new ChatDetail();
            try
            {
                data = await _chatService.GetChatDetailByGroupIdAsync(groupId, groupType, CommonHelper.ReqUserId());

            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } }, IsError = true };
                return returndata;
            }

            var outputModel = new CommonResponseModel();
            outputModel.Data = data;
            return outputModel;
        }

    }
}