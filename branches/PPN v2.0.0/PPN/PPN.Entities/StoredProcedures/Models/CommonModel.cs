using System;
using System.Collections.Generic;
using System.Data;
using CodeFirstStoredProcs;
using Newtonsoft.Json;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.StoredProcedures.Models
{
    public class UserProfileSummaryCommon
    {
        public string PlayerName { get; set; }
        public int UserId { get; set; }
        public DateTime DateOfBirth { get; set; }
        public int? Age { get; set; }
        public short? GraduationYear { get; set; }
        public string UserEmail { get; set; }
        public decimal? UserWeight { get; set; }
        public string WeightUniteName { get; set; }
        public int? HeightFeet { get; set; }
        public int? HeightInch { get; set; }
        public string PhoneNumber { get; set; }
        public string UserProfileImage { get; set; }
        public DateTime ProfileUpdateOnUtc { get; set; }
        public string OrganizationName { get; set; }
        public string OrganizationLogo { get; set; }
        public string EventTitle { get; set; }
        public DateTime EventDate { get; set; }
    }

    public class PaginationInputModel
    {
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
    public class EventCoachGetListByNotificationCodeInputModel : EventCoachGetListInputModel
    {
        [StoredProcAttributes.Name("NotificationCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string NotificationCode { get; set; }

    } 
    public class EventCoachGetListInputModel
    {
        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64 EventMetaId { get; set; }

        [StoredProcAttributes.Name("IncludeTeamCoach")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IncludeTeamCoach { get; set; }

        [StoredProcAttributes.Name("IncludeGameCoach")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IncludeGameCoach { get; set; }

    }

    public class EventCoachGetListModel
    {
        public int UserId { get; set; }
        public string FullName { get; set; }
        public string UserEmail { get; set; }

    }

    public class NotificationCoachGetListModel
    {
        public int UserId { get; set; }
        public string FullName { get; set; }
        public string UserEmail { get; set; }
        public bool BlockPushNotification { get; set; }
        public bool BlockEmail { get; set; }
    }

    public class OrgAdminUserId
    {
        public int AdminUserId { get; set; }
        public string FullName { get; set; }
        public string Email { get; set; }
        public bool? IsOwner { get; set; }
    }

    public class NotifEmailUsers
    {
        public List<OrgAdminUserId> UserListForNotif { get; set; }
        public List<OrgAdminUserId> UserListForEmail { get; set; }
    }

    public class UserListWithId
    {
        public int UserId { get; set; }
        public string FullName { get; set; }
        public string Email { get; set; }
    }

    public class CommonEmailAndPushNotificationModel
    {
        public int? OrgId { get; set; }
        public bool? AdminNotification { get; set; }
        public int? UserId { get; set; }
        public List<OrgAdminUserId> Admin { get; set; }
        public List<UserListWithId> Users { get; set; }
        // public List<KeyValuePair<string, string>> Parms { get; set; }
        public dynamic Parms { get; set; }
    }

    public class PaymentCommonEmailAndPushNotificationModel
    {
        public int? OrgId { get; set; }
        public bool? AdminNotification { get; set; }
        public List<OrgAdminUserId> Admin { get; set; }
        public int UserId { get; set; }
        public string FullName { get; set; }
        public string Email { get; set; }
        public string MaskedCreditCardNumber { get; set; }
        public string CardType { get; set; }
        public string PaidAmount { get; set; }
        public string PaidDate { get; set; }
        public string ConfirmationCode { get; set; }
        public string TotalAmount { get; set; }
        public string Title { get; set; }
        public dynamic Parms { get; set; }
        public string OrganizationName { get; set; }
    }

    //public class MembershipBillUpdateEmailAndPushNotificationModel
    //{
    //    public int? OrgId { get; set; }
    //    public  string PlayerEmail { get; set; }
    //    public bool? AdminNotification { get; set; }
    //    public List<OrgAdminUserId> Admin { get; set; }
    //    public int UserId { get; set; }
    //    public string FullName { get; set; }
    //    public string Email { get; set; }
    //    public string Title { get; set; }
    //    public dynamic Parms { get; set; }
    //    public string OrganizationName { get; set; }
    //}

    public class OrgAddressDetailModel
    {
        public string OrganizationName { get; set; }
        public string Address1 { get; set; }
        public string City { get; set; }
        public string StateName { get; set; }
        public string ZipCode { get; set; }
        public string Email { get; set; }
        public string PhoneNumber { get; set; }
        public int AddressId { get; set; }
        public string ProfilePhoto { get; set; }
    }

    public class PaymentLog
    {
        public string Module { get; set; } //Name of module (e.g. Reservation, Event, Membership etc)
        public long ModuleId { get; set; } // Primarykey value of module (e.g. value of ReservationId, EventId, MembershipId etc)
        //public string Title { get; set; } // Title for the module (e.g. Reservation Title, Event Title, Membership Title etc.)
        //public DateTime ModuleDate { get; set; } // Date related to module (e.g. Reservation Start-EndDate, Event Start-EndDate, Membership date etc)
        public DateTime LoggedDate { get; set; } // Transaction Date
        public string CardNumber { get; set; } // number of creditcard through which transaction was done.
        //public decimal PayableAmount { get; set; } // Total amount of transaction
        public int UserId { get; set; } // User who did the transaction
        //public string Fullname { get; set; } // full name of the user who did the transaction
        //public string UserEmail { get; set; } // Email of the user who did the transaction
        public bool IsSystemPay { get; set; } // Manual Pay or System Pay
        public string Reason { get; set; } // if transaction is failed, set error message
    }

    public class EventRefundNotificationModel {
        public int? OrgId { get; set; }
        public string OrganizationName { get; set; }

        public bool? AdminNotification { get; set; }
        public int? RefundedByUserId { get; set; }
        public string RefundedByUsername { get; set; }
        public string RefundedByUserEmail { get; set; }

        public List<OrgAdminUserId> Admin { get; set; }

        public decimal RefundAmount { get; set; }
        public string EventTitle { get; set; }
        public DateTime RefundedDate { get; set; }
        public DateTime EventDate { get; set; }

        public int? RefundedToUserId { get; set; }
        public string RefundedToUsername { get; set; }
        public string RefundedToUserEmail { get; set; }
    }

    public class UserListModel
    {
        public int UserId { get; set; }
        public string FullName { get; set; }
    }

    public class OrgLicenseRefundNotificationModel
    {
        public int? OrgId { get; set; }
        public string OrganizationName { get; set; }

        public bool? AdminNotification { get; set; }
        public int? RefundedByUserId { get; set; }
        public string RefundedByUsername { get; set; }
        public string RefundedByUserEmail { get; set; }

        public List<OrgAdminUserId> Admin { get; set; }

        public decimal RefundAmount { get; set; }
        
        public DateTime RefundedDate { get; set; }
      

        public int? RefundedToUserId { get; set; }
        public string RefundedToUsername { get; set; }
        public string RefundedToUserEmail { get; set; }
        public string OrgEmail { get; set; }
        public string RefundRemarks { get; set; }
    }

    public class GeneralSystemPushNotificationForUsers
    {
        public int UserId { get; set; }
        public string Title { get; set; }
        public string TextMobile { get; set; }
        public string SmartphonePlatform { get; set; }
        public string ActionType { get; set; }

    }

    public class GetMobileAppUpdates_Pagination
    {
        public List<MobileAppVersionUpdates> MobileAppUpdates { get; set; }
        public Pagination pagination { get; set; }
    }

    public class MobileAppVersionUpdates
    {
        public string VersionNumber { get; set; }
        public DateTime? PublishedDate { get; set; }
        public string UpdatesDetails { get; set; }
        public string UpdateStatus { get; set; }
    }

    public class GetMobileAppUpdatesModel
    {
        public int? pageNumber { get; set; }
        public int? pageSize { get; set; }
        public int? showAll { get; set; }
    }

    public class GetDetailsToSendPushNotificationModel
    {
        public int NotificationId { get; set; }
        public int UserId { get; set; }
        public string Title { get; set; }
        public string TextMobile { get; set; }
        public string Code { get; set; }
        public string SmartphonePlatform { get; set; }

    }
}
