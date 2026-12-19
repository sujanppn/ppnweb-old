using CodeFirstStoredProcsV2;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models.Chat;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Threading.Tasks;
using System.Linq;
using System;
using System.Data;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Service.Chat
{
    public interface IChatService
    {
        Task<ChatUpdateResponseWithDevice> ChatUpdate(ChatUpdateInputModel model);
        //Task<List<RecentChatModel>> GetRecentChat(int requestingUserId, string rootUrl, string messageType);
        Task<ChatGroupCreateOutputModel> ChatGroupCreate(ChatGroupCreateInputModel model);
        void DeleteChatMessage(ref ChatMessageDelete_SpInputModel model);
        void ChatLastSeenUpdate(LastSeenUpdateInputModel model);
        void GroupChatAdminAdd(GroupChatAdminAddInputModel model);
        Task<List<GroupMemberListGetModel>> GroupMemberListGet(Int64 chatId, int requestingUserId);
        Task<List<ChatHistroyModel>> ChatHistroyGet(ChatHistroyGetInputModel model);
        void ChatGroupMemberDelete(ref ChatGroupMemberDelete_SpInputModel model);
        void DeleteChat(ref ChatDelete_SpInputModel model);
        Task<ChatDetail> GetChatDetailByGroupIdAsync(Int64 groupId, string groupType, int requestingUserId);
        Task<Tuple<IEnumerable<RecentChatModel>, Pagination>> GetRecentChat(RecentChatGet_InputModel model);
    }

    public class ChatService : IChatService
    {
        private readonly PPNChatContext _ppnChatContext;
        public ChatService()
        {
            _ppnChatContext = new PPNChatContext();
        }
        public async Task<ChatUpdateResponseWithDevice> ChatUpdate(ChatUpdateInputModel model)
        {
            var sp = new StoredProc<ChatUpdateInputModel>(typeof(ChatUpdateResponseModel), typeof(ChatMemberWithDeviceModel)).HasName("[ChatReply.Update]");
            var rl = await _ppnChatContext.ExecSpAsync(sp, model);
            var output = new ChatUpdateResponseWithDevice
            {
                ChatResponse = rl.ToList<ChatUpdateResponseModel>().FirstOrDefault()
            };
            if (output.ChatResponse == null || output.ChatResponse.MsgType != "OK")
                output.ChatMember = new List<ChatMemberWithDeviceModel>();
            else
                output.ChatMember = rl.ToList<ChatMemberWithDeviceModel>();
            return output;
        }

        //public async Task<List<RecentChatModel>> GetRecentChat(int requestingUserId, string rootUrl, string messageType)
        //{
        //    var sp = new StoredProc("[RecentChat.GetV3]", typeof(RecentChatModel));
        //    var p = new SqlParameter[3];
        //    p[0] = new SqlParameter("@RequestingUserId", requestingUserId);
        //    p[1] = new SqlParameter("@RootUrl", rootUrl);
        //    p[2] = new SqlParameter("@MessageType", messageType);
        //    var result = await _ppnChatContext.ExecSpAsync(sp, p);
        //    return result.ToList<RecentChatModel>();
        //}

        public async Task<Tuple<IEnumerable<RecentChatModel>, Pagination>> GetRecentChat(RecentChatGet_InputModel model)
        {
            var sp = new StoredProc<RecentChatGet_InputModel>(typeof(RecentChatModel), typeof(Pagination)).HasName("[RecentChat.GetV3]");
            var rl = await _ppnChatContext.ExecSpAsync(sp, model);
            var paginationList = rl.ToList<Pagination>();

            var recentChatModelList = rl.ToList<RecentChatModel>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }

            return new Tuple<IEnumerable<RecentChatModel>, Pagination>(recentChatModelList, paginationItm);
        }

        public async Task<ChatGroupCreateOutputModel> ChatGroupCreate(ChatGroupCreateInputModel model)
        {
            var sp = new StoredProc<ChatGroupCreateInputModel>(typeof(ChatGroupCreateOutputModel)).HasName("[ChatGroup.Create]");
            var result = await _ppnChatContext.ExecSpAsync(sp, model);
            return result.ToList<ChatGroupCreateOutputModel>().FirstOrDefault();
        }

        public void DeleteChatMessage(ref ChatMessageDelete_SpInputModel model)
        {
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@ChatReplyId", model.ChatReplyId);
            p[1] = new SqlParameter("@DeleteForAll", model.DeleteForAll);
            p[2] = new SqlParameter("@RequestingUserId", model.RequestingUserId);
            p[3] = new SqlParameter("@MsgType", SqlDbType.VarChar, 10)
            {
                Direction = ParameterDirection.Output
            };
            p[4] = new SqlParameter("@MsgText", SqlDbType.VarChar, 200)
            {
                Direction = ParameterDirection.Output
            };
            _ppnChatContext.ExecSp(new StoredProc("[ChatDelete.Update]"), p);
            model.MsgType = p[3].Value.ToString();
            model.MsgText = p[4].Value.ToString();

            //var sp = new StoredProc<ChatMessageDelete_SpInputModel>().HasName("[ChatDelete.Update]");
            //_ppnChatContext.ExecSp(sp, model);
        }

        public async void ChatLastSeenUpdate(LastSeenUpdateInputModel model)
        {
            var sp = new StoredProc<LastSeenUpdateInputModel>().HasName("[LastSeenUpdate]");
            await _ppnChatContext.ExecSpAsync(sp, model);
        }

        public async void GroupChatAdminAdd(GroupChatAdminAddInputModel model)
        {
            var sp = new StoredProc<GroupChatAdminAddInputModel>().HasName("[GroupChatAdminAdd]");
            await _ppnChatContext.ExecSpAsync(sp, model);
        }

        public async Task<List<GroupMemberListGetModel>> GroupMemberListGet(Int64 chatId, int requestingUserId)
        {
            var sp = new StoredProc("[GroupMemberList.Get]", typeof(GroupMemberListGetModel));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@ChatId", chatId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            var result = await _ppnChatContext.ExecSpAsync(sp, p);
            return result.ToList<GroupMemberListGetModel>();
        }

        public async Task<List<ChatHistroyModel>> ChatHistroyGet(ChatHistroyGetInputModel model)
        {
            var sp = new StoredProc<ChatHistroyGetInputModel>(typeof(ChatHistroyModel)).HasName("[ChatHistory.Get]");
            var result = await _ppnChatContext.ExecSpAsync(sp, model);
            return result.ToList<ChatHistroyModel>();
        }

        public void ChatGroupMemberDelete(ref ChatGroupMemberDelete_SpInputModel model)
        {
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@ChatId", model.ChatId);
            p[1] = new SqlParameter("@UserIds", model.UserIds);
            p[2] = new SqlParameter("@RequestingUserId", model.RequestingUserId);
            p[3] = new SqlParameter("@MsgType", SqlDbType.VarChar, 10)
            {
                Direction = ParameterDirection.Output
            };
            p[4] = new SqlParameter("@MsgText", SqlDbType.VarChar, 200)
            {
                Direction = ParameterDirection.Output
            };
            _ppnChatContext.ExecSp(new StoredProc("[ChatGroupMember.Delete]"), p);
            model.MsgType = p[3].Value.ToString();
            model.MsgText = p[4].Value.ToString();
        }

        public void DeleteChat(ref ChatDelete_SpInputModel model)
        {
            var sp = new StoredProc<ChatDelete_SpInputModel>().HasName("[IndividualChat.Delete]");
            _ppnChatContext.ExecSp(sp, model);
        }

        public async Task<ChatDetail> GetChatDetailByGroupIdAsync(Int64 groupId, string groupType, int requestingUserId)
        {
            var sp = new StoredProc("[ChatDetail.GetByGroupId]", typeof(ChatDetail));
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[1] = new SqlParameter("@GroupId", groupId);
            p[2] = new SqlParameter("@GroupType", groupType);

            var result = await _ppnChatContext.ExecSpAsync(sp, p);
            return result.ToList<ChatDetail>().FirstOrDefault();
        }

    }
}
