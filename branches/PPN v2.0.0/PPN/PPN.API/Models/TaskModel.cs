using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace PPN.API.Models
{
    public class TaskModel
    {
        public int EventMetaId { get; set; }
        //public int TeamID { get; set; }
        public int? OwnerOrganizationId { get; set; }
        public int EventTypeId { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }

        //private DateTime start;
        //public DateTime StartDate
        //{
        //    get
        //    {
        //        return start;
        //    }
        //    set
        //    {
        //        start = value.ToUniversalTime();
        //    }
        //}
        //private DateTime end;
        //public DateTime EndDate
        //{
        //    get
        //    {
        //        return end;
        //    }
        //    set
        //    {
        //        end = value.ToUniversalTime();
        //    }
        //}
        public string StartTimeZone { get; set; }
        public string EndTimeZone { get; set; }
        public string EventTitle { get; set; }
        public int? EventStatusId { get; set; }
        public string Location { get; set; }
        public string Description { get; set; }
        //public string Notes { get; set; }
        public bool AllDayFlag { get; set; }
        public bool CheckAttendance { get; set; }
        public int OwnerUserID { get; set; }
        public string OwnerUserName { get; set; }
        public int? RecurrenceID { get; set; }
        public string RecurrenceRule { get; set; }
        public string RecurrenceException { get; set; }
        public string Remarks { get; set; }
        public bool AllowAddEdit { get; set; }
        public bool IsSignUpRequired { get; set; }
        public DateTime? SignUpDueDate { get; set; }
        public bool IsPublished { get; set; }
        public bool IsFeeRequired { get; set; }
        public decimal? FeeAmount { get; set; }
        public bool? VisibilityFlag { get; set; }
        public int? MaxMemberAllowed { get; set; }
        public bool? WaitingListAllowed { get; set; }
        public bool? ReminderFlag { get; set; }
        public string ReminderTime { get; set; }
        public string[] Attendees { get; set; }
        public int[] EventCoaches { get; set; }
        //public int AttendeesType { get; set; }
    }


}