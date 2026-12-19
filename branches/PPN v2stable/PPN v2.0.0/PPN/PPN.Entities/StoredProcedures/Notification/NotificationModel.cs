using System;

namespace PPN.Entities.StoredProcedures.Notification
{
    public class UnAvailableNotifEntModel
    {
        public int UserId { get; set; }
        public Int64 EventMetaId { get; set; }
        public string EventTitle { get; set; }
    }

    public class SeasonTeamCoachNotification
    {
        public int UserId { get; set; }
        //public int SeasonTeamId { get; set; }
        //public string SeasonTeamName { get; set; }
    }

    public class PlayerTeamAndAdminCoachNotification
    {
        public int UserId { get; set; }
        //public int OrganizationId { get; set; }
        public string FullName { get; set; }
    }

    public class NotificationTemplateEntModel
    {
        public int NotificationTemplateId { get; set; }
        public string Title { get; set; }
        public string TriggerCondition { get; set; }
        public string Text { get; set; }
        public string SelfText { get; set; }
        public string Sender { get; set; }
        public string SendIN { get; set; }
        public bool ActionRequired { get; set; }
        public string Recipients { get; set; }
        public string TextMobile { get; set; }
    }
}
