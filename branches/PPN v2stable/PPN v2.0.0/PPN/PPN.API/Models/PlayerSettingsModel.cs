using PPN.Entities.StoredProcedures.Models.Lookup;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace PPN.API.Models
{
    public class PlayerBioSettingsAPIModel_Update
    {
        public int UserId { get; set; }
        public List<PlayerBioSettings> PlayerBioSettings { get; set; }
    }

    public class PlayerBioSettings
    {
        public int PlayerBioSettingId { get; set; }
        public int SportsId { get; set; }
        public int BioCategoryId { get; set; }
        public decimal TargetMeasure { get; set; }
        public int MeasurementUnitId { get; set; }
        public bool IsActive { get; set; }
    }

    public class GeneralGridParamModel
    {
        public int? Page { get; set; }
        public int? PageSize { get; set; }
        public string Field { get; set; }
        public string Direction { get; set; }
        public string SearchText { get; set; }
        public int? UserId { get; set; }
    }

    public class BhagViewModel
    {
        public int BhagId { get; set; }
        [Required(ErrorMessage = "BHAG name is required")]
        public string BhagName { get; set; }
        public int? UserId { get; set; }
        public Int16 CompletionYearTarget { get; set; }
        public string Status { get; set; }
        public string ActionType { get; set; }
        public int? RequestingUserId { get; set; }
        //public Pagination Pagination { get; set; }
    }

    public class BhagPaginationViewModel
    {
        public List<BhagViewModel> Bhag { get; set; }
        public Pagination Pagination { get; set; }
    }

    public class GoalViewModel
    {
        public int PlayerGoalId { get; set; }
        [Required()]
        [MaxLength(2014)]
        public string GoalName { get; set; }
        [Required]
        [Display(Name = "Category")]
        public int PBTemplateCategoryId { get; set; }
        [Required]
        [Display(Name = "Activity")]
        public int PBActivityId { get; set; }
        [Required]
        public decimal? InitialMeasurement { get; set; }
        [Required]
        public decimal? TargetMeasurement { get; set; }
        public int? MeasurementTypeId { get; set; }
        public int? MeasurementUnitId { get; set; }
        public DateTime? StartDate { get; set; }
        public DateTime? TargetDate { get; set; }

        public bool? IsComplete { get; set; }

        public int? UserId { get; set; }
    }
    public class GoalMeasurementViewModel
    {
        public int PlayerGoalMeasurementId { get; set; }

        [Required()]
        public int? PlayerGoalId { get; set; }

        [Required]
        public DateTime? MeasuredDate { get; set; }

        [Required]
        public decimal? MeasuredValue { get; set; }
    }



}