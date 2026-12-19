using CodeFirstStoredProcs;
using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;

namespace PPN.Entities.StoredProcedures.Models.Chat
{
    public class ChatUpdateInputModel
    {

        [StoredProcAttributes.Name("ChatId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? ChatId { get; set; }

        [StoredProcAttributes.Name("MessageType")]
        [StoredProcAttributes.ParameterType(SqlDbType.Char)]
        public string MessageType { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ChatMemberUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]

        public int ChatMemberUserId { get; set; }

        [StoredProcAttributes.Name("Message")]
        [StoredProcAttributes.ParameterType(SqlDbType.NVarChar)]

        public string Message { get; set; }

       

    }

    public class ChatUpdateGetModel
    {
        public Int64? ChatId { get; set; }      
        public string MessageType { get; set; }
        public int? RequestingUserId { get; set; }
        public int ChatMemberUserId { get; set; }
        public string Message { get; set; }
    }

    public class ChatMemberMobileDevice
    {
        public string SmartphonePlatform { get; set; }
        public string PushNotificationsRegistrationId { get; set; }
        public string DeviceId { get; set; }
    }

    public class ChatUpdateResponseModel
    {
        public Int64 ChatId { get; set; }
        public string ChatRepliedByName { get; set; }
        public Int64 ChatReplyId { get; set; }
        public string RepliedUserProfileImage { get; set;}
        public string MsgType { get; set; }
        public string MsgText { get; set; }

    }
    public class ChatUpdateResponseWithDevice
    {
        public ChatUpdateResponseModel ChatResponse { get; set; }
        public List<ChatMemberWithDeviceModel> ChatMember { get; set; }

    }

    public class ChatMemberWithDeviceModel
    {
        public int UserId { get; set; }
        public string UserName { get; set; }
        public string UserFullName { get; set; }
        public string UserProfileImage { get; set; }
        private object _devices;
        public object Devices
        {
            get
            {
                return _devices == null ? "" : JsonConvert.DeserializeObject(_devices.ToString());
            }
            set
            {
                _devices = value;
            }
        }
    
    }

    public class RecentChatModel
    {
        public Int64? ChatId { get; set; }
        public string GroupName { get; set; }
        public int LastReplyUser { get; set; }
        public string Message { get; set; }
        public DateTime? LastReplyDate { get; set; }
        public Int64 LastChatReply { get; set; }
        public DateTime? LastSeenDate { get; set; }
        public Int64? LastSeenId { get; set; }
        public string LastReplyUserName { get; set; }
        public string LastUserProfileImage { get; set; }
        public string ChatWithUserImage { get; set; }
        public string ChatWithUserFullName { get; set; }
        public int? ChatWithUserId { get; set; }
        public int UnReadCount { get; set; }
        private object _adminUserIds;
        public object AdminUserIds
        {
            get
            {
                return _adminUserIds == null ? new List<int>() : _adminUserIds.ToString().Split(',').Select(int.Parse).ToList();
            }
            set
            {
                _adminUserIds = value;
            }
        }
    }

    public class ChatGroupCreateInputModel
    {
        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ChatId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        public Int64? ChatId { get; set; }

        [StoredProcAttributes.Name("InvitiesUserIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string InvitiesUserIds { get; set; }

        [StoredProcAttributes.Name("GroupName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string GroupName { get; set; }

        [StoredProcAttributes.Name("GroupId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? GroupId { get; set; }

        [StoredProcAttributes.Name("GroupType")]
        [StoredProcAttributes.ParameterType(SqlDbType.Char)]
        [StoredProcAttributes.Size(1)]
        public string GroupType { get; set; }
    }


    public class RecentChatGet_InputModel
    {
        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("messageType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string messageType { get; set; }

        [StoredProcAttributes.Name("RootUrl")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RootUrl { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public bool? ShowAll { get; set; }
    }

    public class ChatMessageDelete_SpInputModel
    {
        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ChatReplyId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? ChatReplyId { get; set; }


        [StoredProcAttributes.Name("DeleteForAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool DeleteForAll { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }



    }

    public class LastSeenUpdateInputModel
    {
        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ChatId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? ChatId { get; set; }
    }

    public class ChatDelete_SpInputModel
    {
        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ChatId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? ChatId { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }

    }

    public class GroupChatAdminAddInputModel
    {
        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ChatId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? ChatId { get; set; }

        [StoredProcAttributes.Name("AdminUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? AdminUserId { get; set; }
    }


    public class GroupMemberListGetModel
    {
        public int? UserId { get; set; }
        public string UserName { get; set; }
        public string Name { get; set; }
        public DateTime? LastSeenDate { get; set; }
        public Int64? LastSeenId { get; set; }
        public string UserProfileImage { get; set; }
        public bool? IsChatAdmin { get; set; }
    }

    public class ChatHistroyModel
    {
        public int? RepliedBy { get; set; }
        public Int64? ChatId { get; set; }
        public string RepliedByFullName { get; set; }
        public Int64 ChatReplyId { get; set; }
        public string Message { get; set; }
        public DateTime ReplyDate { get; set; }
        public string RepliedUserProfileImage { get; set; }
    }
    public class ChatHistroyGetInputModel
    {

        //Int64 chatId, int requestingUserId, int pageNumber, int pageSize, bool isShowAll

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ChatId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64? ChatId { get; set; }

        [StoredProcAttributes.Name("ChatWithUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? ChatWithUserId { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("IsShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public bool IsShowAll { get; set; }

        [StoredProcAttributes.Name("RootUrl")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RootUrl { get; set; }

    }

    public class ChatGroupCreateOutputModel
    {
        public Int64 ChatId { get; set; }
        public string GroupName { get; set; }
    }

    public partial class ChatGroupMemberDelete_SpInputModel
    {
        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ChatId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64 ChatId { get; set; }

        [StoredProcAttributes.Name("UserIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string UserIds { get; set; }
                
        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }

    }

    public class ChatDetail
    {
        public Int64? ChatId { get; set; }
        public string GroupName { get; set; }
    }
}
