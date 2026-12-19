using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Xml.Serialization;
using ExpressiveAnnotations.Attributes;
using PPN.Entities.StoredProcedures.Models;

namespace PPN.API.ViewModel
{

    public class PlayerActivityMeasurementLogInputViewModel
    {
        [Required]
        public int? TryoutId { get; set; }
        [Required]
        public int? PBTemplateActivityId { get; set; }
        // [RequiredIf("(MeasuredValue2==null ||MeasuredValue2 <=0) &&( MeasuredValue3==null||MeasuredValue3<=0) &&( MeasuredValue==null||MeasuredValue<=0", ErrorMessage = "The Measured Value is required")]
        [Display(Name = "Measured Value")]
        public decimal? MeasuredValue { get; set; }
        public decimal? MeasuredValue2 { get; set; }
        public decimal? MeasuredValue3 { get; set; }
        public bool? HasAccuracy { get; set; }
        public decimal? AccuracyValue { get; set; }
        public int? Strikes { get; set; }
        public int? Balls { get; set; }
        public int? Reps { get; set; }
        public int? Duration { get; set; }
        public int? SetOrder { get; set; }
        public bool? Overwrite { get; set; }
        public int? UserId { get; set; }
    }


    public class PlayerActivityMeasurementEvaluationInputViewModel
    {

        [Required]
        public int? TryoutId { get; set; }
        [Required]
        public int? PBTemplateActivityId { get; set; }

        [Display(Name = "Evaluation")]
        public int? EvaluationPoint { get; set; }

    }
    public class ActivityLookupViewModel
    {
        public ActivityLookupViewModel()
        {
            ActivityTypes = new List<MySelectModel>();
            MeasurementTypes = new List<MySelectModel>();
            BodyParts = new List<MySelectModelWithLookup>();
            Intensities = new List<MySelectModel>();
            SkillLevels = new List<MySelectModel>();
            Equipments = new List<MySelectModel>();
            Sports = new List<MySelectModelWithLookup>();
            // this.AgeGroups = new List<MySelectModel>();
            TemplateCategories = new List<MySelectModelWithLookup>();
        }
        public List<MySelectModel> ActivityTypes { get; set; }
        public List<MySelectModel> MeasurementTypes { get; set; }
        public List<MySelectModelWithLookup> BodyParts { get; set; }
        public List<MySelectModel> Intensities { get; set; }
        public List<MySelectModel> SkillLevels { get; set; }
        public List<MySelectModel> Equipments { get; set; }
        public List<MySelectModelWithLookup> Sports { get; set; }
        //  public List<MySelectModel> AgeGroups { get; set; }
        public List<MySelectModelWithLookup> TemplateCategories { get; set; }
    }

    public class SaveMediaUrlModel
    {
        [Required]
        [Display(Name = "ActivityId")]
        public int? ActivityId { get; set; }
        public string FileTitle { get; set; }
        [Required]
        public string FileUrl { get; set; }
        public bool? IsUrl { get; set; }
        public string FileType { get; set; }
    }
    public class ActivityBuilderViewModel
    {
        public int PBActivityId { get; set; }
        [Required]
        [Display(Name = "Activity Name")]
        [StringLength(256, ErrorMessage = "The Activity Name cannot be longer than 256 characters.")]
        public string ActivityName { get; set; }
        // [Required]
        //[StringLength(1024, ErrorMessage = "The Activity Description cannot be longer than 1024 characters.")]
        public string Description { get; set; }
        [Display(Name = "Activity Type")]
        [Required(ErrorMessage = "The Activity Type is required.")]
        [Range(1, 2147483647, ErrorMessage = "The Activity Type is required.")]
        public int PBActivityTypeId { get; set; }
        [Display(Name = "Activity Category")]
        [Required(ErrorMessage = "The Activity Category is required.")]
        [Range(1, int.MaxValue, ErrorMessage = "The Activity Category is required.")]
        public int PBActivityCategoryId { get; set; }
        public int ActivityClassificationId { get; set; }
        public int ActivitySubTypeId { get; set; }
        public int IntensityId { get; set; }
        public int MinimumAge { get; set; }
        public int SuggestedDuration { get; set; }
        public int MeasurementTypeId { get; set; }
        public int MeasurementUnitId { get; set; }

        public int MeasurementTypeId2 { get; set; }
        public int MeasurementUnitId2 { get; set; }

        public int MeasurementTypeId3 { get; set; }
        public int MeasurementUnitId3 { get; set; }
        public bool? UseSet { get; set; }
        public int? TotalSets { get; set; }
        public int? TotalReps { get; set; }
        public string Tempo { get; set; }
        public bool IsAccuracyRequired { get; set; }

        //PR, PU, OR
        [Required]
        [Display(Name = "Security Type")]
        public string SecurityType { get; set; }
        public decimal Price { get; set; }
        public bool CanMakeCopy { get; set; }

        public bool? UseinKPM { get; set; }
        public bool? AllowPlayertoUseinKPM { get; set; }
        public int ActivityGroupId { get; set; }
        //[MinLength(1, ErrorMessage = "The {0} is required.")]
        [Display(Name = " Sports")]
        public int[] ActivitySportIds { get; set; }
        public int[] ActivityBodyPartIds { get; set; }
        public int PBSkillLevelId { get; set; }
        public int[] ActivityAgeGroupIds { get; set; }
        public int[] EquipmentIds { get; set; }
        public int? OrganizationId { get; set; }
        public bool IsPublished { get; set; }
        [Required]
        [Range(1, int.MaxValue, ErrorMessage = "The Category must be selected.")]
        [Display(Name = "Category")]
        public int? PBTemplateCategoryId { get; set; }
        public bool? IsLowestBest1 { get; set; }
        public bool? IsLowestBest2 { get; set; }
        public bool? IsLowestBest3 { get; set; }
        public bool? AllowNegativeMeasurement1 { get; set; }
        public bool? AllowNegativeMeasurement2 { get; set; }
        public bool? AllowNegativeMeasurement3 { get; set; }
        public bool? UseInPlayerActivityLog { get; set; }
        public int? DefaultRankingMeasurement { get; set; }
    }

    public class PbProgramTemplateViewModel
    {
        public int PBTemplateId { get; set; }
        [Required]
        [Display(Name = "Program Name")]
        public string PBTemplateName { get; set; }

        [Display(Name = "Program Description")]
        [StringLength(1024, ErrorMessage = "The Program Description cannot be longer than 1024 characters.")]
        public string Description { get; set; }
        [Required]
        [Range(1, int.MaxValue, ErrorMessage = "The Program Type is required.")]
        [Display(Name = "Program Type")]
        public int? ProgramTypeId { get; set; }
        [Required]
        [Range(1, int.MaxValue, ErrorMessage = "The Category must be selected.")]
        [Display(Name = "Category")]
        public int? PBTemplateCategoryId { get; set; }
        public int? OrganizationId { get; set; }
        public bool IsPublished { get; set; }
        public int PBSkillLevelId { get; set; }
        [Display(Name = "Minimum Age")]
        public int MinimumAge { get; set; }
        [Display(Name = "Security Type")]
        //PR, PU, OR
        public string SecurityType { get; set; }
        public decimal Price { get; set; }
        [Display(Name = "Can Make Copy")]
        public bool CanMakeCopy { get; set; }
        //[MinLength(1, ErrorMessage = "The {0} is required.")]
        [Display(Name = " Sports")]
        public int[] SportsIds { get; set; }
        [MinLength(1, ErrorMessage = "The {0} is required.")]
        [Display(Name = "Age Level")]
        public int[] AgeGroupIds { get; set; }
        //[XmlArrayItem("ActivityGroup")]
        public List<PbActivityGroupViewModel> ActivityGroup { get; set; }
        [MaxLength(3500)]
        public string Notes { get; set; }
        public bool UseScore { get; set; }
        public int ReqUserId { get; set; }
    }

    [XmlType(TypeName = "ActivityGroup")]
    public class PbActivityGroupViewModel
    {
        public int TemplateActivityGroupId { get; set; }
        [Required]
        [Range(1, int.MaxValue, ErrorMessage = "Activity Group is required.")]
        public int ActivityGroupId { get; set; }
        //[Required]
        //[Range(1, int.MaxValue, ErrorMessage = "The Duration field is required.")]
        public int Duration { get; set; }
        public int DisplayOrder { get; set; }
        [Required]
        [Range(0, int.MaxValue, ErrorMessage = "Activity Count is required.")]
        public int ActivityCount { get; set; }
        [Required]
        [Range(0, int.MaxValue, ErrorMessage = "Situation Count is required.")]
        public int SituationCount { get; set; }
        [XmlArray("ArrayOfSituation")]
        [XmlArrayItem("Situation")]
        public List<PbActivityGroupSituationViewModel> Situation { get; set; }

    }
    public class PbActivityGroupSituationViewModel
    {
        public int SituationId { get; set; }
        [Display(Name = "Section Name")]
        [Required]
        public string SituationName { get; set; }
        public int DisplayOrder { get; set; }
        [XmlArray("ArrayOfActivity")]
        [XmlArrayItem("Activity")]
        public List<PbActivityGroupSituationActivityViewModel> Activity { get; set; }

    }

    public class PbActivityGroupSituationActivityViewModel
    {
        public int? PBTemplateActivityId { get; set; }
        public int? ActivityId { get; set; }
        public int ActivityDuration { get; set; }
        [Display(Name = "EvaluationRequired")]
        public bool IsEvaluationRequired { get; set; }
        [Display(Name = "AccuracyRequired")]
        public bool IsAccuracyRequired { get; set; }
        public bool? UseSet { get; set; }
        public bool? AllowMultiRepsMeasurement { get; set; }
        public int? TotalSets { get; set; }
        public int? TotalReps { get; set; }
        public string Tempo { get; set; }
        public int DisplayOrder { get; set; }
    }

    public class PlayerActivityGroupNoteInputModel
    {
        [Required]
        public int? TryoutId { get; set; }
        public string Note { get; set; }
    }

    public class PlayerActivityNoteInputModel
    {
        [Required]
        public int TryoutId { get; set; }
        [Required]
        [Display(Name = "Program Template ActivityId")]
        public int PbTemplateActivityId { get; set; }
        public string Note { get; set; }
    }

    public class PbTemplateSummaryInputModel
    {
        [Required]
        public int TryoutId { get; set; }
        public string Strength { get; set; }
        public string Weakness { get; set; }
        public string ActionPlan { get; set; }
        public string CoachNotes { get; set; }
    }

    public class CopyProgramOrgModel
    {
        public string PBTemplateIds { get; set; }
        public int FromOrganizationId { get; set; }
        public int ToOrganizationId { get; set; }
    }

}