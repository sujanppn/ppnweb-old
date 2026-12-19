using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using PPN.Entities.Models.User;
using PPN.Entities.StoredProcedures.Models.Lookup;
using Repository.Pattern.Ef6;
using CodeFirstStoredProcs;
using System.Data;

namespace PPN.Entities.Models.Notification
{
    public class NoticeReceiver : Entity
    {
        public int NoticeReceiverId { get; set; }
        public int? NotificationId { get; set; }
        public int? UserId { get; set; }
        public DateTime? ReadOn { get; set; }
        public int? DeletedBy { get; set; }
        public DateTime? DeletedDate { get; set; }

        [ForeignKey("NotificationId")]
        public virtual Notification Notification { get; set; }
        [ForeignKey("UserId")]
        public virtual UserInfo UserInfo { get; set; }
        //public virtual UserInfo UserInfo1 { get; set; }
    }
    public class NotificationGetModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("FromDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? FromDate { get; set; }

        [StoredProcAttributes.Name("ToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? ToDate { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ShowAll { get; set; }

    }



    public class NotificationCountModel
    {
        public int UserId { get; set; }
        public string UserName { get; set; }
        public int UnreadCount { get; set; }

    }
    public class NotificationModel
    {
        public int NotificationId { get; set; }
        public int? MessageFrom { get; set; }
        public string FromType { get; set; }
        public string ShortMessage { get; set; }
        public string MessageDetail { get; set; }
        public string MessageCategory { get; set; }
        public string URL { get; set; }
        public int? MessageTo { get; set; }
       // public string ToType { get; set; }
        public DateTime? EmailOn { get; set; }
        public DateTime? CreatedDate { get; set; }
        public string Module { get; set; }
        public string Action { get; set; }
        public bool Seen { get; set; }
    }

    public class NotificationPagination : PaginationModel
    {
        public List<NotificationModel> Notification { get; set; }
    }
    public class ShortNotificationModel
    {
        public int NotificationId { get; set; }
        public string ShortMessage { get; set; }
        public string MessageDetail { get; set; }
        public string MessageCategory { get; set; }
        public string URL { get; set; }
        public bool Seen { get; set; }
        public DateTime CreatedDate { get; set; }
    }

    public class NotificationDetailModel
    {
        public int NotificationId { get; set; }
        public int? MessageFrom { get; set; }
        public string FromType { get; set; }
        public string ShortMessage { get; set; }
        public string MessageDetail { get; set; }
        public string MessageDetailMobile { get; set; }
        public string MessageCategory { get; set; }
        public string URL { get; set; }
        public int? MessageTo { get; set; }
        public string ToType { get; set; }
        public DateTime? EmailOn { get; set; }
        public DateTime? ValidFrom { get; set; }
        public DateTime? ValidTo { get; set; }
        public string Module { get; set; }
        public string Action { get; set; }
        public DateTime? CreatedDate { get; set; }
        public int? OrgId { get; set; }
        public int? SeasonId { get; set; }
        public int? SportsId { get; set; }
    }
}
