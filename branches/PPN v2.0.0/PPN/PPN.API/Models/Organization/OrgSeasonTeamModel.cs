using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace PPN.API.Models.Organization
{
    //public class OrgSeasonTeamModel
    //{
    //    public Int16 SeasonYear { get; set; }
    //    public int SeasonId { get; set; }
    //    public int OrgTeamId { get; set; }
    //    public string TeamCode { get; set; }
    //    public string TeamMail { get; set; }
    //    public string TeamPhone { get; set; }
    //    //  public bool AllowCreateRoster { get; set; }
    //    public DateTime? RosterCreateDate { get; set; }
    //    public string RosterPhoto { get; set; }
    //    public bool IsActive { get; set; }
    //   // public int OrganizationId { get; set; }
    //    public int SeasonTeamId { get; set; }

    //}
    //public class OrgSeasonTeamModel

    public class OrgSeasonTeamsParamModel
    {
        [Display(Name = "Organization")]
        [Required(ErrorMessage = "Invalid Organization")]
        public int? OrganizationId { get; set; }
        [Display(Name = "Season")]
        [Required(ErrorMessage = "Invalid Season")]
        public int? SeasonId { get; set; }
        public string Field { get; set; }
        public string Direction { get; set; }
        public int? Page { get; set; }
        public int? PageSize { get; set; }
    }

    public class OrgLeagueStandingsModel
    {
        public int? OrganizationId { get; set; }
        [Display(Name = "Season")]
        [Required(ErrorMessage = "Invalid Season")]
        public int? SeasonId { get; set; }
        public string Field { get; set; }
        public string Direction { get; set; }
        public int? Page { get; set; }
        public int? PageSize { get; set; }
    }

    public class LeagueSeasonTeamsGameScoresModel
    {
        [Display(Name = "Season")]
        [Required(ErrorMessage = "Invalid Season")]
        [Range(1, Int32.MaxValue, ErrorMessage = "No season selected.")]
        public int SeasonId { get; set; }
        public string UserTimezone { get; set; }
        public DateTime? FromDate { get; set; }
        public DateTime? ToDate { get; set; }
        public int? SeasonTeamId { get; set; }
        public string Field { get; set; }
        //public string Direction { get; set; }
        public int? Page { get; set; }
        public int? PageSize { get; set; }
    }
}