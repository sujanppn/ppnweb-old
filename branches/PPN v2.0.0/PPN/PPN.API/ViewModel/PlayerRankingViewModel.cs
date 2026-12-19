using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace PPN.API.ViewModel
{
    public class PlayerEvaluationByActivityIdInputViewModel
    {
        public int TryoutId { get; set; }      
        public int? ActivityId { get; set; }        
        public int? PBTemplateActivityid { get; set; }
    }
    public class PlayerRankingInputViewModel
    {
        [Required]
        public int OrganizationId { get; set; }
        public int SeasonId { get; set; }
        public int SeasonTeamId { get; set; }
        public string UserIds { get; set; }
       
        public string Field { get; set; }
        public string Dir { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int ShowAll { get; set; }
    }

    public class ActivityReportInputViewModel
    {
          [Required]
        public int OrganizationId { get; set; }
        public int ActivityId { get; set; }
        public int SeasonId { get; set; }
        public int SeasonTeamId { get; set; }
        public int? UserId { get; set; }
        public string Field { get; set; }
        public string Dir { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int ShowAll { get; set; }
        [Required]
        public int? MeasurementTypeId { get; set; }
        public bool? LowestValueAtTop { get; set; }

    }

    public class ActivityReportMeasurementInputViewModel
    {
        [Required]
        public int OrganizationId { get; set; }

        [Required]
        public string ActivityId { get; set; }

        [Required]
        public int EventMetaId { get; set; }

        [Required]
        public int NumOfRow { get; set; }

        public int? UserId { get; set; }

      
        public int RequestingUserId { get; set; }
    }

    public class PlayerActivityHistoryReportInputViewModel
    {
        [Required]
        public int OrganizationId { get; set; }

        [Required]
        public int ActivityId { get; set; }

        [Required]
        public int SeasonTeamId { get; set; }

        public string UserId { get; set; }

        public DateTime? StartDate { get; set; }

        public DateTime? EndDate { get; set; }

        public int RequestingUserId { get; set; }
    }

    public class PlayerProgressReportInputViewModel
    {
        [Required]
        public int OrganizationId { get; set; }

        [Required]
        public int ComparedToOrganizationId { get; set; }

        [Required]
        public int ActivityId { get; set; }

        [Required]
        public int SeasonTeamId { get; set; }

        public int ComparedToSeasonTeamId { get; set; }

        public int UserId { get; set; }
        public int ComparedToUserId { get; set; }

        public int RequestingUserId { get; set; }
    }

    public class ActivityReportComparisonInputViewModel
    {
        [Required]
        public int OrganizationId { get; set; }

        [Required]
        public string ActivityId { get; set; }

        [Required]
        public int EventMetaId { get; set; }

        [Required]
        public int EventMetaId2 { get; set; }

        [Required]
        public int NumOfRow { get; set; }

        [Required]
        public int UserId { get; set; }


        public int RequestingUserId { get; set; }
    }
}