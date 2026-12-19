using ExpressiveAnnotations.Attributes;
using System.ComponentModel.DataAnnotations;

namespace PPN.API.ViewModel.Organization
{
    public class OrgLeaderBoardSettingGetParms
    {
        public int? SeasonTeamId { get; set; }
        [RequiredIf("SeasonTeamId = null || SeasonTeamId==0")]
        public int? OrganizationId { get; set; }
    }
    public class OrgLeaderBoardSettingInputViewModel
    {
        public int? OrgLeaderBoardSettingId { get; set; }
        [Required]
        public int? OrganizationId { get; set; }
        public string IsActivityOrStat { get; set; }
        public int? GameStatisticsId { get; set; }
        //[RequiredIf("GameStatisticsId = null || GameStatisticsId==0")]
        public int? PBActivityId { get; set; }


    }
    public class OrgLeaderBoardGetInputModel
    {
        public int? OrganizationId { get; set; }
        public int? SeasonId { get; set; }
        public int? SeasonTeamId { get; set; }
        public string IsActivityOrStat { get; set; }
        public int? ItemId { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int ShowAll { get; set; }
        public int? OrgLeaderBoardSettingId { get; set; }
    }

    public class OrgLeaderBoardGetByTypeInputModel
    {
        public int? OrganizationId { get; set; }
        public int? SeasonId { get; set; }
        public int? SeasonTeamId { get; set; }
        public string IsActivityOrStat { get; set; }
        public int? PageSize { get; set; }
        public int ShowAll { get; set; }
    }
}