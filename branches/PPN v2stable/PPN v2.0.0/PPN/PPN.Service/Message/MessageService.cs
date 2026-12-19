using System.Collections.Generic;
using System.Data.SqlClient;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.Message;
using System;
using System.Data;
using System.Linq;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Service.Message
{
    public interface IMessageService
    {
        IList<MySelectModelString> GetTeamAndIndividual(int userId, int organizationId, string searchText = "");
        TeamAndIndividualPaginationModel GetTeamAndIndividual(TeamAndIndividualInputModel model);
        void PrivateMessageUpdate(ref PrivateMessageSendInputModel model);
        SentMessageModelPagination GetSentMessages(int authorId, string msgState, bool isDeletedByAuthor, int pageNumber = 1, int pageSize = 5, bool showAll = false);
        InboxMessageModelPagination GetInboxMessages(int userId, bool isDeletedByReceiver, bool? isRead, int pageNumber = 1, int pageSize = 5, bool showAll = false);
        MessageDetailModel GetMessageDetail(int userId, Guid guid);

        MessageAttachmentDetailModel GetMessageAttachmentDetail(Guid attachmentGuid, int requestingUserId, ref string msgType, ref string msgText);

        void DeleteInboxMessage(string guidXml, int userId, out string msgText, out string msgType);
        void DeletePrivateMessage(string guidXml, int userId, out string msgText, out string msgType);
        List<PrivateMessageNotificationCountModel> PrivateMessageNotificationCount(int requestingUserId, string inviteesListXml);

        PrivateMessageNotificationCountModel PrivateMessageCount(int userId);
        void MarkPrivateMessageAsRead(string guidXml, int userId, bool markRead, out string msgText, out string msgType);

        void SaveMessageSignature(string signature, int userId, bool useSignature, int? organizationId, out string msgText, out string msgType);

        MessageSignatureModel GetMessageSignature(int userId, int? organizationId);
        AdhocPlayersPaginationModel GetPlayersByFiltering(int userId, int contractStatusId, int orgId, string searchText, int pageNumber, int pageSize);
        List<SendUserProfileToEmailModel> GetSendUserProfileToEmailList(SendUserProfileToEmailInputModel model);



        List<GetUnreadCountOfChatNotifAndMessage> GetUnreadCountOfChatNotifAndMessage(int requestingUserId);


        void DeleteMessageAttechement(Guid guid, Guid messageGUID, int userId, out string msgText, out string msgType);

        List<MessageAttachedFilePathModel> GetMessageAttachedFilePath(Guid privateMessageGUID, int requestingUserId);
    }

    public class MessageService : IMessageService
    {
        private readonly PPNContextSp _ppnStoredProcs;

        private readonly StoredProc _privateMessageGetSp = new StoredProc("[sp.PrivateMessage.Get]", typeof(SentMessageModel), typeof(Pagination));

        private readonly StoredProc _privateMessageInboxGetSp = new StoredProc("[sp.PrivateMessageInbox.Get]", typeof(InboxMessageModel), typeof(Pagination));

        private readonly StoredProc _privateMessageDetailSp = new StoredProc("[sp.PrivateMessageDetail.Get]", typeof(MessageDetailModel));

        private readonly StoredProc<PrivateMessageSendInputModel> _privateMessageSendInputModelSp = new StoredProc<PrivateMessageSendInputModel>().HasName("[sp.PrivateMessage.Update]");

        private readonly StoredProc _privateMessageInboxDeleteSp = new StoredProc("[sp.PrivateMessageInbox.Delete]");

        private readonly StoredProc _privateMessageAttachementDeleteSp = new StoredProc("[sp.PrivateMessageAttachement.Delete]");


        private readonly StoredProc _privateMessageDeleteSp = new StoredProc("[sp.PrivateMessage.Delete]");

        private readonly StoredProc _privateMessageNotificationCountSp = new StoredProc("[sp.PrivateMessageNotificationCount.Get]", typeof(PrivateMessageNotificationCountModel));

        private readonly StoredProc _getAdhocPlayerSp = new StoredProc("[sp.AdhocPlayers.Get]", typeof(AdhocPlayerModel), typeof(Pagination));
        public MessageService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public IList<MySelectModelString> GetTeamAndIndividual(int userId, int organizationId, string searchText = "")
        {
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@UserId", userId);
            p[1] = new SqlParameter("@OrganizationId", organizationId);
            p[2] = new SqlParameter("@SearchText", searchText);

            var teamAndIndividualSp = new StoredProc("[sp.TeamAndIndividual.Get_V2]", typeof(MySelectModelString));
            var data = _ppnStoredProcs.ExecSp(teamAndIndividualSp, p);
            return data.ToList<MySelectModelString>();
        }

        public TeamAndIndividualPaginationModel GetTeamAndIndividual(TeamAndIndividualInputModel model)
        {
            var sp = new StoredProc<TeamAndIndividualInputModel>(typeof(TeamAndIndividualModel), typeof(Pagination)).HasName("[sp.TeamAndIndividualWithFilter.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp,240, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItem = null;
            if (paginationList.Count > 0) { paginationItem = paginationList[0]; }
            var result = new TeamAndIndividualPaginationModel { TeamAndIndividuals = rl.ToList<TeamAndIndividualModel>(), Pagination = paginationItem };
            return result;
        }

        public void PrivateMessageUpdate(ref PrivateMessageSendInputModel model)
        {
            _ppnStoredProcs.ExecSp(_privateMessageSendInputModelSp, model);
        }

        public SentMessageModelPagination GetSentMessages(int authorId, string msgState, bool isDeletedByAuthor, int pageNumber, int pageSize, bool showAll = false)
        {
            var p = new SqlParameter[6];
            p[0] = new SqlParameter("@AuthorId", authorId);
            p[1] = new SqlParameter("@MessageState", msgState);
            p[2] = new SqlParameter("@IsDeletedByAuthor", false);
            p[3] = new SqlParameter("@PageNumber", pageNumber);
            p[4] = new SqlParameter("@PageSize", pageSize);
            p[5] = new SqlParameter("@ShowAll", showAll);
            var rl = _ppnStoredProcs.ExecSp(_privateMessageGetSp, p);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var data = new SentMessageModelPagination
            {
                SentMessageList = rl.ToList<SentMessageModel>(),
                Pagination = paginationItm
            };
            return data;
        }

        public InboxMessageModelPagination GetInboxMessages(int userId, bool isDeletedByReceiver, bool? isRead, int pageNumber, int pageSize, bool showAll = false)
        {
            var p = new SqlParameter[6];
            p[0] = new SqlParameter("@UserId", userId);
            p[1] = new SqlParameter("@IsDeletedByReceiver", isDeletedByReceiver);
            p[2] = new SqlParameter("@PageNumber", pageNumber);
            p[3] = new SqlParameter("@PageSize", pageSize);
            p[4] = new SqlParameter("@ShowAll", showAll);
            p[5] = new SqlParameter("@IsRead", isRead);
            // var data = _ppnStoredProcs.ExecSp(_privateMessageInboxGetSp, p);
            //return data.ToList<InboxMessageModel>();
            var rl = _ppnStoredProcs.ExecSp(_privateMessageInboxGetSp, p);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var data = new InboxMessageModelPagination
            {
                InboxMessageList = rl.ToList<InboxMessageModel>(),
                Pagination = paginationItm
            };
            return data;

        }

        public MessageDetailModel GetMessageDetail(int userId, Guid guid)
        {
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@RequestingUserId", userId);
            p[1] = new SqlParameter("@GUID", guid.ToString());
            p[2] = new SqlParameter("@IsReceiver", true);
            var data = _ppnStoredProcs.ExecSp(_privateMessageDetailSp, p);
            return data.ToList<MessageDetailModel>()[0];
        }

        public void DeleteInboxMessage(string guidXml, int userId, out string msgText, out string msgType)
        {
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@GUIDXML", guidXml);
            p[1] = new SqlParameter("@UserId", userId);
            p[2] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[3] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            _ppnStoredProcs.ExecSp(_privateMessageInboxDeleteSp, p);
            msgType = p[2].Value.ToString();
            msgText = p[3].Value.ToString();
        }


        public void DeleteMessageAttechement(Guid guid, Guid messageGUID, int userId, out string msgText, out string msgType)
        {
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@FileGUID", guid);
            p[1] = new SqlParameter("@MessageGUID", messageGUID);
            p[2] = new SqlParameter("@RequestingUserId", userId);
            p[3] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[4] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            _ppnStoredProcs.ExecSp(_privateMessageAttachementDeleteSp, p);
            msgType = p[3].Value.ToString();
            msgText = p[4].Value.ToString();
        }

        public void DeletePrivateMessage(string guidXml, int userId, out string msgText, out string msgType)
        {
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@GUIDXML", guidXml);
            p[1] = new SqlParameter("@AuthorId", userId);
            p[2] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[3] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            _ppnStoredProcs.ExecSp(_privateMessageDeleteSp, p);
            msgType = p[2].Value.ToString();
            msgText = p[3].Value.ToString();
        }




        public List<PrivateMessageNotificationCountModel> PrivateMessageNotificationCount(int requestingUserId, string inviteesListXml)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[1] = new SqlParameter("@InviteesListXML", inviteesListXml);
            var data = _ppnStoredProcs.ExecSp(_privateMessageNotificationCountSp, p);
            return data.ToList<PrivateMessageNotificationCountModel>();
        }


        public List<MessageAttachedFilePathModel> GetMessageAttachedFilePath(Guid privateMessageGUID, int requestingUserId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@PrivateMessageGUID", privateMessageGUID);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            var data = _ppnStoredProcs.ExecSp(new StoredProc("[Sp.PrivateMessage.GetAttachedFileList]", typeof(MessageAttachedFilePathModel)), p);
            return data.ToList<MessageAttachedFilePathModel>();
        }

        public PrivateMessageNotificationCountModel PrivateMessageCount(int userId)
        {
            var recipientsXml = string.Format("<Invitees><Invitee><InviteeId>{0}</InviteeId><InviteeType>I</InviteeType></Invitee></Invitees>", userId);
            var data = this.PrivateMessageNotificationCount(userId, recipientsXml);
            return data.FirstOrDefault();
        }

        public void MarkPrivateMessageAsRead(string guidXml, int userId, bool markRead, out string msgText, out string msgType)
        {
            var markMessageAsReadSp = new StoredProc("[sp.PrivateMessageInbox.MarkAsRead]");

            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@GUIDXML", guidXml);
            p[1] = new SqlParameter("@UserId", userId);
            p[2] = new SqlParameter("@MarkRead", markRead);
            p[3] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[4] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            _ppnStoredProcs.ExecSp(markMessageAsReadSp, p);
            msgType = p[3].Value.ToString();
            msgText = p[4].Value.ToString();
        }

        public void SaveMessageSignature(string signature, int userId, bool useSignature, int? organizationId, out string msgText,
            out string msgType)
        {
            var markMessageAsReadSp = new StoredProc("[sp.UserSignature.Update]");

            var p = new SqlParameter[6];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@UserId", userId);
            p[2] = new SqlParameter("@Signature", signature);
            p[3] = new SqlParameter("@UseSignature", useSignature);
            p[4] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[5] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            _ppnStoredProcs.ExecSp(markMessageAsReadSp, p);
            msgType = p[4].Value.ToString();
            msgText = p[5].Value.ToString();
        }

        public MessageSignatureModel GetMessageSignature(int userId, int? organizationId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@UserId", userId);
            p[1] = new SqlParameter("@OrganizationId", organizationId);
            var sp = new StoredProc("[sp.UserSignature.Get]", typeof(MessageSignatureModel));
            var data = _ppnStoredProcs.ExecSp(sp, p);
            return data.ToList<MessageSignatureModel>().FirstOrDefault();
        }

        public AdhocPlayersPaginationModel GetPlayersByFiltering(int userId, int contractStatusId, int orgId, string searchText, int pageNumber, int pageSize)
        {
            var p = new SqlParameter[6];
            p[0] = new SqlParameter("@ContractStatusId", contractStatusId);
            p[1] = new SqlParameter("@RequestingUserId", userId);
            p[2] = new SqlParameter("@OrganizationId", orgId);
            p[3] = new SqlParameter("@SearchText", searchText);
            p[4] = new SqlParameter("@PageNumber", pageNumber);
            p[5] = new SqlParameter("@PageSize", pageSize);
            var rl = _ppnStoredProcs.ExecSp(_getAdhocPlayerSp, p);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItem = null;
            if (paginationList.Count > 0) { paginationItem = paginationList[0]; }
            var result = new AdhocPlayersPaginationModel { AdhocPlayers = rl.ToList<AdhocPlayerModel>(), Pagination = paginationItem };
            return result;
        }

        public List<SendUserProfileToEmailModel> GetSendUserProfileToEmailList(SendUserProfileToEmailInputModel model)
        {
            var sp = new StoredProc<SendUserProfileToEmailInputModel>(typeof(SendUserProfileToEmailModel)).HasName("[sp.UserProfiles.ByMemberType]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var data = rl.ToList<SendUserProfileToEmailModel>();
            return data;

        }

        public MessageAttachmentDetailModel GetMessageAttachmentDetail(Guid attachmentGuid, int requestingUserId, ref string msgType, ref string msgText)
        {
            if (msgText == null) throw new ArgumentNullException("msgText");

            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@AttachmentGuid", attachmentGuid.ToString());
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);

            p[2] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[3] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            var sp = new StoredProc("[sp.MessageAttachmentDetail.Get]", typeof(MessageAttachmentDetailModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            msgType = p[2].Value.ToString();
            msgText = p[3].Value.ToString();
            return rl.ToList<MessageAttachmentDetailModel>().FirstOrDefault();

        }

        public List<GetUnreadCountOfChatNotifAndMessage> GetUnreadCountOfChatNotifAndMessage(int requestingUserId)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@RequestingUserId", requestingUserId);
            var sp = new StoredProc("[sp.TotalUnreadCount.Get]", typeof(GetUnreadCountOfChatNotifAndMessage));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<GetUnreadCountOfChatNotifAndMessage>();
        }
    }
}
