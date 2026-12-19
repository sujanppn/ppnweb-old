using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.API.Models.Organization
{
    public class OrgSeasonModel
    {
        public int SeasonId { get; set; }
        [Required]
        public int OrganizationId { get; set; }
        [Required(ErrorMessage = "Season Name is Required")]
        public string SeasonName { get; set; }
        [Required(ErrorMessage = "Season Start Date is Required")]
        public DateTime? SeasonStartDate { get; set; }
        [Required(ErrorMessage = "Season End Date is Required")]
        public DateTime? SeasonEndDate { get; set; }
        public DateTime? RegisterStartDate { get; set; }
        public DateTime? RegisterEndDate { get; set; }
        [Required(ErrorMessage = "Season State is Required")]
        public string SeasonState { get; set; }
        public string SeasonColor { get; set; }
        [Required]
        public bool IsActive { get; set; }
    }

    public class OrgSeasonsParamModel
    {
        [Display(Name ="Organization")]
        [Required(ErrorMessage="Invalid Organization")]
        public int? Id { get; set; }
        public int? Page { get; set; }
        public int? PageSize { get; set; }
        public string Field { get; set; }
        public string Dir { get; set; }
        public bool? ShowAll { get; set; }
        public string Type { get; set; }
        
    }

    public class OrgSeasonPaginationModel 
    {
        public IEnumerable<OrgSeasonModel> Seasons { get; set; }
        public Pagination Pagination { get; set; }
    }
    public class OrgSeasonTeamModelLookUp
    {
        public List<SelectModel> YearList { get; set; }
        public List<SelectModel> SeasonList { get; set; }
        public List<SelectModel> TeamList { get; set; }
    }

    public class OrgSeasonTeamUpdateModel
    {
        [Required]
        public int SeasonTeamId { get; set; }
        //[Required]
        //public Int16 SeasonYear { get; set; }
        [Required]
        public string SeasonTeamName { get; set; }
        [Required]
        public int OrganizationId { get; set; }
        [Required]
        public int SportsId { get; set; }
        [Required]
        public int PlayingCategoryId { get; set; }
        [Required]
        public int TeamTypeId { get; set; }
        //[Required]
        public int DivisionId { get; set; }
        [Required]
        public string Gender { get; set; }
        [Required]
        public int SeasonId { get; set; }
        [Required]
        public string TeamColor { get; set; }
        [Required]
        public bool IsActive { get; set; }
        [Required]
        public int ReplicateNo { get; set; }

        public string League { get; set; }
        public bool AllowToUseStat { get; set; }

        public string DefaultFormation { get; set; }

        public int? CutoffMonth { get; set; }
        public int? CutoffDay { get; set; }

        public DateTime? CutoffDate { get; set; }
    }
}