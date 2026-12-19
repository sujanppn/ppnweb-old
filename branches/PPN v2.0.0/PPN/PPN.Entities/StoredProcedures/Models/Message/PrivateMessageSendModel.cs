using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Data;
using System.Linq;
using CodeFirstStoredProcs;
using Newtonsoft.Json;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.StoredProcedures.Models.Message
{
    public class PrivateMessageSendInputModel
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("PrivateMessageGuid")]
        [StoredProcAttributes.ParameterType(SqlDbType.UniqueIdentifier)]
        public Guid? PrivateMessageGUID { get; set; }

        [StoredProcAttributes.Name("AuthorId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int AuthorId { get; set; }

        [StoredProcAttributes.Name("Subject")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Subject { get; set; }

        [StoredProcAttributes.Name("Text")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Text { get; set; }

        [StoredProcAttributes.Name("MessageState")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Size(1)]
        public string MessageState { get; set; }

        [StoredProcAttributes.Name("CreatedOnUtc")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime CreatedOnUtc { get; set; }

        [StoredProcAttributes.Name("SentOnUtc")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime2)]
        public DateTime SentOnUtc { get; set; }

        [StoredProcAttributes.Name("DeletedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime2)]
        public DateTime? DeletedDate { get; set; }

        [StoredProcAttributes.Name("IsPartnerEmail")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsPartnerEmail { get; set; }

        [StoredProcAttributes.Name("ParentGuid")]
        [StoredProcAttributes.ParameterType(SqlDbType.UniqueIdentifier)]
        public Guid? ParentGUID { get; set; }

        [StoredProcAttributes.Name("InviteesListXML")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string InviteesListXml { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryGUID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(50)]
        public string ReturnPrimaryGUID { get; set; }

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

        [StoredProcAttributes.Name("PrivateMessageAttachment")]
        [StoredProcAttributes.ParameterType(SqlDbType.Structured)]
        public IEnumerable<PrivateMessageAttachmentModel> PrivateMessageAttachment { get; set; }

    }

    [StoredProcAttributes.Schema("dbo")]
    [StoredProcAttributes.TableName("PrivateMessageAttachmentType")]
    public class PrivateMessageAttachmentModel
    {
        [StoredProcAttributes.Name("FileName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Size(200)]
        public string FileName { get; set; }

        [StoredProcAttributes.Name("FileType")]
        [StoredProcAttributes.ParameterType(SqlDbType.Char)]
        [StoredProcAttributes.Size(1)]
        public string FileType { get; set; }

        [StoredProcAttributes.Name("FileExtension")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Size(10)]
        public string FileExtension { get; set; }

        [StoredProcAttributes.Name("MimeType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Size(100)]
        public string MimeType { get; set; }

        [StoredProcAttributes.Name("Codec")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Size(100)]
        public string Codec { get; set; }

        [StoredProcAttributes.Name("FilePath")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Size(1000)]
        public string FilePath { get; set; }

        [StoredProcAttributes.Name("FileSizeInBytes")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64 FileSizeInBytes { get; set; }

    }

    public class PrivateMessageSendModel
    {

        public string[] Recipients { get; set; }
        public string Subject { get; set; }
        public string Text { get; set; }
        public string PrivateMessageGuid { get; set; }
        public string MessageState { get; set; }
        public string ParentId { get; set; }
        public int? OrganizationId { get; set; }
        public bool? SendMessageAndMail { get; set; }
        public string ToPartnerEmail { get; set; }
        public int? SelectedPartnerId { get; set; }

        [NotMapped]
        public string RecipientsXml
        {
            get
            {
                var model = "<Invitees>";
                if (Recipients != null && Recipients.Any())
                {
                    foreach (var item in Recipients)
                    {
                        //attendees format "1053:Team"
                        var split = item.Split(':');
                        if (split.Count() <= 1) continue;
                        var type = split[1].ToCharArray()[0];
                        model += string.Format("<Invitee><InviteeId>{0}</InviteeId><InviteeType>{1}</InviteeType></Invitee>", split[0], type);
                    }
                }
                model += "</Invitees>";
                return model;
            }
        }
    }


    public class AttachedFileDeleteModel
    {

        public string Path { get; set; }
        public Guid Guid { get; set; }
        public Guid MessageGUID { get; set; }
    }


    public class SentMessageModelPagination
    {
        public IList<SentMessageModel> SentMessageList { get; set; }
        public Pagination Pagination { get; set; }
    }

    public class SentMessageModel
    {
        public string GUID { get; set; }
        public int AuthorId { get; set; }
        public string Subject { get; set; }
        public string Message { get; set; }
        public bool IsDeletedByAuthor { get; set; }
        public string MessageState { get; set; }
        public string InviteesList { get; set; }
        public DateTime? CreatedOnUtc { get; set; }
        public DateTime? SentOnUtc { get; set; }
        public DateTime? DeletedDate { get; set; }
    }

    public class InboxMessageModelPagination
    {
        public IList<InboxMessageModel> InboxMessageList { get; set; }
        public Pagination Pagination { get; set; }
    }

    public class InboxMessageModel
    {
        public int AuthorId { get; set; }
        public Guid GUID { get; set; }
        public string AuthorName { get; set; }
        public string Subject { get; set; }
        public string Message { get; set; }
        public DateTime? SentOnUtc { get; set; }
        public DateTime? ReadOnUtc { get; set; }

    }
    public class MessageAttachmentDetailModel
    {
        public string FileName { get; set; }
        public string FileType { get; set; }
        public string FileExtension { get; set; }
        public string MimeType { get; set; }
        public string FilePath { get; set; }
        public Int64 FileSizeInBytes { get; set; }
        public string FileTitle { get; set; }
    }


    public class MessageAttachedFilePathModel
    {
        public int PrivateMessageAttachmentId { get; set; }
        public Guid FileGuid { get; set; }
        public string FilePath { get; set; }
        public string FileName { get; set; }

    }

    public class MessageDetailModel
    {
        public Guid GUID { get; set; }
        public int AuthorId { get; set; }
        public string Subject { get; set; }
        public string Message { get; set; }
        public bool IsDeletedByAuthor { get; set; }
        public string MessageState { get; set; }
        //public string InviteesList { get; set; }
        //public object InviteesListJSON { 
        //    get {
        //        return JsonConvert.DeserializeObject(this.InviteesList);
        //    }
        //}

        private object _InviteesList;
        public object InviteesList
        {
            get
            {
                if (_InviteesList == null)
                    return null;
                // if(coachRole)
                try
                {
                    return JsonConvert.DeserializeObject(_InviteesList.ToString());
                }
                catch (Exception)
                {
                    return null;
                }
               
            }
            set
            {
                _InviteesList = value;
            }
        }

        private object _AttachedFile;
        public object AttachedFile
        {
            get
            {
                if (_AttachedFile == null)
                    return null;
                try
                {
                    return JsonConvert.DeserializeObject(_AttachedFile.ToString());
                }
                catch (Exception ex)
                {
                    return null;
                }
               
            }
            set
            {
                _AttachedFile = value;
            }
        }
        public DateTime? CreatedOnUtc { get; set; }
        public DateTime? SentOnUtc { get; set; }
        public DateTime? DeletedDate { get; set; }
        public string AuthorName { get; set; }
    }

    public class PrivateMessageInboxDeleteModel
    {
        public string[] MessageGuid { get; set; }
        [NotMapped]
        public string MessageGuidsXml
        {
            get
            {
                var model = "<Ids>";
                if (MessageGuid != null && MessageGuid.Any())
                {
                    foreach (var item in MessageGuid)
                    {
                        model += string.Format("<Id><GUID>{0}</GUID></Id>", item);
                    }
                }
                model += "</Ids>";
                return model;
            }

        }
    }

    public class PrivateMessageNotificationCountModel
    {
        public int UserId { get; set; }
        public string UserName { get; set; }
        public int UnreadCount { get; set; }

    }


    public class GetUnreadCountOfChatNotifAndMessage
    {
        public string UnReadCntOf { get; set; }
        public int UserId { get; set; }
        public int UnReadCnt { get; set; }
    }

    public class UnreadMessageCountModel
    {
        public int UserId { get; set; }
        public string UnreadCount { get; set; }
        public string Recipients { get; set; }
        [NotMapped]
        public string RecipientsXml
        {
            get
            {
                var model = "<Invitees>";
                if (!String.IsNullOrEmpty(Recipients))
                {
                    //Format "3:I"
                    var split = Recipients.Split(':');
                    model += string.Format("<Invitee><InviteeId>{0}</InviteeId><InviteeType>{1}</InviteeType></Invitee>", split[0], split[1].ToCharArray()[0]);
                }
                model += "</Invitees>";
                return model;
            }
        }
    }

    public class AdhocPlayersPaginationModel
    {
        public List<AdhocPlayerModel> AdhocPlayers { get; set; }
        public Pagination Pagination { get; set; }
    }

    public class AdhocPlayerModel
    {
        public string Id { get; set; }
        public string FullName { get; set; }
        public string Gender { get; set; }
        public string BirthDate { get; set; }
        public string StatusName { get; set; }
        public Int16? GraduationYear { get; set; }
    }

    public class MessageGuidsModel
    {
        public string[] MessageGuid { get; set; }
        [NotMapped]
        public string MessageGuidsXml
        {
            get
            {
                var model = "<Ids>";
                if (MessageGuid != null && MessageGuid.Any())
                {
                    foreach (var item in MessageGuid)
                    {
                        model += string.Format("<Id><GUID>{0}</GUID></Id>", item);
                    }
                }
                model += "</Ids>";
                return model;
            }

        }

        public bool MarkRead { get; set; }
    }

    public class MessageSignatureModel
    {
        public string Signature { get; set; }
        public bool UseSignature { get; set; }
        public int? OrganizationId { get; set; }
    }

    public class TeamAndIndividualInputViewModel
    {
        public int SeasonId { get; set; }
        public int OrgId { get; set; }
        public string AgeGroupIdArray { get; set; }
        public string GraduationYearArray { get; set; }
        public DateTime? BirthDateFrom { get; set; }
        public DateTime? BirthDateTo { get; set; }
        public string Type { get; set; }
        public bool FromCurrentSeasonOnly { get; set; }
        public string SearchText { get; set; }
        public string PositionArray { get; set; }
        public int Page { get; set; }
        public int PageSize { get; set; }
        public bool? ShowAll { get; set; }
    }
    public class TeamAndIndividualInputModel
    {
        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("AgeGroupIdArray")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AgeGroupIdArray { get; set; }

        [StoredProcAttributes.Name("PositionArray")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PositionArray { get; set; }

        [StoredProcAttributes.Name("GraduationYearArray")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string GraduationYearArray { get; set; }


        [StoredProcAttributes.Name("BirthDateFrom")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime2)]
        public DateTime? BirthDateFrom { get; set; }


        [StoredProcAttributes.Name("BirthDateTo")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime2)]
        public DateTime? BirthDateTo { get; set; }

        [StoredProcAttributes.Name("Type")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Type { get; set; }

        [StoredProcAttributes.Name("IncludeAllOrgPlayers")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IncludeAllOrgPlayers { get; set; }


        [StoredProcAttributes.Name("SearchText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchText { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool ShowAll { get; set; }

        [StoredProcAttributes.Name("RootUrl")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RootUrl { get; set; }
    }

    public partial class TeamAndIndividualModel
    {
        public string Id { get; set; }
        public string FullName { get; set; }
        public string UserType { get; set; }
        public string BirthDate { get; set; }
        public Int16? GraduationYear { get; set; }
        public string ProfilePhoto { get; set; }
    }

    public partial class TeamAndIndividualPaginationModel
    {
        public List<TeamAndIndividualModel> TeamAndIndividuals { get; set; }
        public Pagination Pagination { get; set; }

    }



    public class SendUserProfileToEmailInputModel
    {

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("MemberListXML")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string MemberListXML { get; set; }

        [StoredProcAttributes.Name("RootURL")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RootURL { get; set; }

    }

    public class RecruitingPlayersConnectEmailModel
    {
        public List<SendUserProfileToEmailModel> Profile { get; set; }
        public int OrganizationId { get; set; }
        public string OrganizationTypeLookupName { get; set; }
        public int OrgSportsId { get; set; }
        public string MessageText { get; set; }
        public string OrganizationProfilePhoto { get; set; }
        public string OrganizationName { get; set; }
        public string DisplayFields { get; set; }
        public string OrgSportsName { get; set; }
    }
    public class SendUserProfileToEmailModel
    {
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string Birthdate { get; set; }
        public string UserProfileImage { get; set; }
        public string UserEmail { get; set; }
        public Guid UserGUID { get; set; }
        public Int16? GraduationYear { get; set; }
        public int? OrgSportsId { get; set; }
        public int? OrganizationId { get; set; }
        public string UserType { get; set; }
        public int UserId { get; set; }
        public string Position { get; set; }
        public string Notes { get; set; }
        public string Gender { get; set; }
        public string ProfessionalExperience { get; set; }
        public string Phone { get; set; }
        public string CommittedCollegeUniversity { get; set; }
        public string Height { get; set; }
        public string Weight { get; set; }
        public string Rating { get; set; }
        public decimal? GPA { get; set; }
        public decimal? SATScore { get; set; }
        public decimal? ACTScore { get; set; }

    }

    public class MessageSnippet_UpdateSpModel
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("SnippetId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? SnippetId { get; set; }

        [StoredProcAttributes.Name("Title")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Title { get; set; }

        [StoredProcAttributes.Name("Subject")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Subject { get; set; }

        [StoredProcAttributes.Name("Body")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Body { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(20)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }

    }

    public class MessageSnippet_GetSpModel
    {
        public int SnippetId { get; set; }
        public string Title { get; set; }
        public string Subject { get; set; }
        public string Body { get; set; }
        public int OrganizationId { get; set; }
    }

}