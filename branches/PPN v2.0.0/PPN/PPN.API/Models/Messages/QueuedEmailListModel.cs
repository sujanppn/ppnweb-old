using System;
using System.ComponentModel;
using System.ComponentModel.DataAnnotations;
using System.Web.Mvc;

namespace PPN.API.Models.Messages
{
    public partial class QueuedEmailListModel
    {
        [DisplayName("Start Date")]
   //     [UIHint("DateNullable")]
        public DateTime? SearchStartDate { get; set; }

        [DisplayName("End Date")]
       // [UIHint("DateNullable")]
        public DateTime? SearchEndDate { get; set; }

        [DisplayName("From Email")]
        [AllowHtml]
        public string SearchFromEmail { get; set; }

        [DisplayName("Subject")]
        [AllowHtml]
        public string SearchSubject { get; set; }

        [DisplayName("Message")]
        [AllowHtml]
        public string SearchBody { get; set; }

        [DisplayName("To Email")]
        [AllowHtml]
        public string SearchToEmail { get; set; }

        [DisplayName("Load Not Sent")]
        public bool SearchLoadNotSent { get; set; }
        [DisplayName("Max Sent Tries")]
        public int SearchMaxSentTries { get; set; }
        [DisplayName("Go Directly To Number")]
        public int GoDirectlyToNumber { get; set; }

        public int? OrganizationId { get; set; }
        public int? CreatedBy { get; set; }
    }

    public class OrgQueuedEmailListModel
    {
        [DisplayName("Start Date")]
        public DateTime? SearchStartDate { get; set; }

        [DisplayName("End Date")]
        public DateTime? SearchEndDate { get; set; }

        [DisplayName("From Email")]
        [AllowHtml]
        public string SearchFromEmail { get; set; }

        [DisplayName("To Email")]
        [AllowHtml]
        public string SearchToEmail { get; set; }
     
        [DisplayName("Go Directly To Number")]
        public int GoDirectlyToNumber { get; set; }

        public int? OrganizationId { get; set; }
        public int? CreatedBy { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
    }

}