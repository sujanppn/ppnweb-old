using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;

namespace PPN.API.ViewModel.Chat
{
    public class ActiveChatUserModel
    {
        public string UserName { get; set; }
        public string UserFullName { get; set; }
        public string UserImage { get; set; }
        public DateTime LoginTime { get; set; }
        public List<string> Connection{ get; set; }
    }
    public class ChatUpdateInputViewModel
    {
        public Int64 ChatId { get; set; }
        public int ChatMemberUserId { get; set; }
        [Required]
        public string Message { get; set; }
        public string MessageType { get; set; }
    }

    public class RecentChatGetVeiwModel
    {
        public Int64 ChatId { get; set; }
        public int LastReplyUser { get; set; }
        public string Message { get; set; }
        public DateTime? LastReplyDate { get; set; }
        public Int64 LastChatReply { get; set; }
        public DateTime? LastSeenDate { get; set; }
        public Int64 LastSeenId { get; set; }
        public string LastReplyUserName { get; set; }
        public string UserProfileImage { get; set; }
        public string ChatUserImage { get; set; }
        public int ChatToUser { get; set; }
        public int UnReadCount { get; set; }
    }
    public class ChatGroupCreatetViewModel
    {
        public Int64 ChatId { get; set; }
        public string InvitiesUserIds { get; set; }
        public string SeasonTeamIds { get; set; }
        public string OrgGroupIds { get; set; }
        public string GroupName { get; set; }
        public Int64? EventMetaId { get; set; }
    }


    public class RecentChatGetViewModel
    {
        public string MsgType { get; set; } = "";
        public int? PageNumber { get; set; } = 1;
        public int? PageSize { get; set; } = 50;
        public bool? ShowAll { get; set; } = false;
    }


    public class ChatDeleteUpdateViewModel
    {
        public Int64 ChatReplyId { get; set; }
        public bool DeleteForAll { get; set; }
    }

    public class ChatLastSeenUpdateViewModel
    {
        public Int64 ChatId { get; set; }
    }

    public class GroupChatAdminAddViewModel
    {
        public Int64 ChatId { get; set; }
        public int AdminUserId { get; set; }
    }

    public class GroupMemberListGetViewModel
    {
        public Int64 ChatId { get; set; }
        public int UserId { get; set; }
        public string Name { get; set; }
        public string UserImage { get; set; }
        public Int64 LastSeenId { get; set; }
        public DateTime LastSeenDate { get; set; }
    }

    public class ChatHistroyGetViewModel
    {
        public Int64? ChatId { get; set; }
        public int? PageSize { get; set; }
        public int? PageNumber { get; set; }
        public bool IsShowAll { get; set; }
        public int? ChatWithUserId { get; set; }
    }

    public class ChatMemberDelete_InputViewModel
    {
        public int ChatId { get; set; }
        public string UserIds { get; set; }
    }

}

