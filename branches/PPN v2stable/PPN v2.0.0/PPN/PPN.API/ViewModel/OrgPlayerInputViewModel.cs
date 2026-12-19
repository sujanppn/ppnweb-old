using System;
using System.ComponentModel.DataAnnotations;

namespace PPN.API.ViewModel
{
    public class PlayerProfileGetInputModel
    {

        public int? UserId { get; set; }
        public int? PlayerId { get; set; }
        public int? OrgId { get; set; }
        public int? SportsId { get; set; }
        public string UserTimezone { get; set; }

    }

    public class OrgPlayerNoteInputViewModel
    {
        [Required]
        [MaxLength(1500)]
        public string Note { get; set; }
        [Required]
        public int? PlayerId { get; set; }
    }

    public class OrgPlayerInputViewModel
    {
        [Required]
        [Display(Name = "Org Id")]
        public int? OrgId { get; set; }
        public int? PlayerId { get; set; }
        public string PlayerName { get; set; }
        public string UserStatuses { get; set; }
        public int PageNumber { get; set; }
        public int PageSize { get; set; }
        public int ShowAll { get; set; }
        public string Field { get; set; }
        public string Dir { get; set; }
        public bool? NonSeasonPlayerOnly { get; set; }
        public bool? IsOrgMemberOnly { get; set; }
    }

    public class OrgPlayerRankInputViewModel
    {
        [Required]
        [Display(Name = "Player Id")]
        public int? PlayerId { get; set; }
        public int? PlayerRank { get; set; }

    }

    public class OrgPlayerNotesUpdateModel
    {
        [Required]
        public int? PlayerId { get; set; }
        public string Notes { get; set; }
    }

    public class OrgPlayerToSeasonViewModel
    {
        [Required]
        [Display(Name = "Org Id")]
        public int? OrgId { get; set; }

        [Required]
        [Display(Name = "Season Id")]
        public int? SeasonId { get; set; }
        public int[] PlayerIds { get; set; }
    }

    public class OrgPlayerToChildOrgViewModel
    {
        [Required]
        [Display(Name = "From Organization Id")]
        public int FromOrgId { get; set; }

        [Required]
        [Display(Name = "To Organization Id")]
        public int ToOrgId { get; set; }

        public int[] UserIds { get; set; }

    }

    public class OrgPlayerStatusUpdateViewModel
    {

        [Required]
        [Display(Name = "Player")]
        public int? PlayerId { get; set; }
        [Required]
        [Display(Name = "User Status")]
        public int? UserStatusId { get; set; }

        public bool SendNotify { get; set; }
        public string CustomNotificationMessage { get; set; }
        public int OrganizationId { get; set; }

        public string PlayerName { get; set; }
        public string ByName { get; set; }
        public int? ById { get; set; }
    }
    //sp.OrgPlayer.Update
    public class OrgPlayerUpdateViewModel
    {

    }

    public class PlayerActivityLogReportInputViewModel
    {
        public int? UserId { get; set; }
        public int? OrganizationId { get; set; }
        public int? SportsId { get; set; }
        public int? PlayerId { get; set; }
        [Required]
        public DateTime? FromDate { get; set; }
         [Required]
        public DateTime ?ToDate { get; set; }
        public string PBActivityIds { get; set; }


    }




}